// syncthing completes itself: it is built with kong, and kongplete, which `syncthing install-completions` sets up
// for bash (`complete -C syncthing syncthing`), prints the commands and options for the word at the end of
// `COMP_LINE`, one per line, without descriptions. Its help (`syncthing CMD... -h`) gives what the protocol
// doesn't: the descriptions, which options take a value (`--home=PATH`, `--log-level=INFO`) and the arguments of a
// command (`<folder-id>`). The protocol is used only if the root help lists `install-completions` (an older
// syncthing would start running instead of answering).
//
// `syncthing cli config` is a tree of urfave/cli commands that syncthing doesn't complete: each level's help lists
// its actions, properties and items (the folders, devices, ... of the running instance's configuration), asked for
// with the kong options of the line (`--home`, `--gui-address`) under `timeout 3`, since it goes to the GUI's API.

import "@std/completion/kinds" as kinds;

// The help of `prog` and the command words of `path`, parsed: `opts` maps each option to #{desc, value} (`value`:
// the placeholder, () for a flag), `cmds` maps each subcommand to its description, and `args` lists the
// arguments as #{name, desc}. `--[no-]NAME` gives both names.
fn info(prog, path) {
    let text = sh::capture_cached(300, [prog] + path + ["-h"]).out;
    let out = #{opts: #{}, cmds: #{}, args: [], completes: false};
    let section = "";
    let last = ();   // what continuation lines add to: ["opts", [names]] or ["cmds", name] or ["args", index]
    for line in text.split("\n") {
        if line == "" {
            continue;
        }
        if !line.starts_with(" ") {
            section = line;
            last = ();
            continue;
        }
        let t = line;
        t.trim();
        let gap = t.index_of("  ");
        let head = if gap < 0 { t } else { t.sub_string(0, gap) };
        let desc = if gap < 0 { "" } else { t.sub_string(gap) };
        desc.trim();
        // A continuation of the description above: further indented than the names.
        let indent = line.index_of(t);
        if indent > 6 || section == "Flags:" && !t.starts_with("-") {
            if last != () {
                out = add_desc(out, last, t);
            }
            continue;
        }
        if section == "Flags:" {
            let names = [];
            let value = ();
            for w in head.split(", ") {
                let n = w;
                let eq = w.index_of("=");
                if eq > 0 {
                    value = w.sub_string(eq + 1);
                    n = w.sub_string(0, eq);
                }
                if n.starts_with("--[no-]") {
                    names += ["--" + n.sub_string(7), "--no-" + n.sub_string(7)];
                } else {
                    names.push(n);
                }
            }
            for n in names {
                out.opts[n] = #{desc: desc, value: value};
            }
            last = ["opts", names];
        } else if section == "Commands:" {
            // `cli show version`: the words of `path`, then the subcommand's name (deeper ones are left out).
            let words = head.split(" ");
            if words.len() == path.len() + 1 {
                let name = words[path.len()];
                if name == "install-completions" {
                    out.completes = true;
                }
                out.cmds[name] = desc;
                last = ["cmds", name];
            }
        } else if section == "Arguments:" && head.starts_with("<") && head.ends_with(">") {
            out.args.push(#{name: head.sub_string(1, head.len() - 2), desc: desc});
            last = ["args", out.args.len() - 1];
        }
    }
    for o in out.opts.keys() {
        out.opts[o].desc = shorten(out.opts[o].desc);
    }
    out
}

fn add_desc(out, last, t) {
    switch last[0] {
        "opts" => {
            for n in last[1] {
                let d = out.opts[n].desc;
                out.opts[n].desc = if d == "" { t } else { d + " " + t };
            }
        }
        "cmds" => {
            let d = out.cmds[last[1]];
            out.cmds[last[1]] = if d == "" { t } else { d + " " + t };
        }
        "args" => {
            let d = out.args[last[1]].desc;
            out.args[last[1]].desc = if d == "" { t } else { d + " " + t };
        }
    }
    out
}

// A description without the environment variable that kong puts at its end (`($STHOMEDIR)`).
fn shorten(desc) {
    let p = desc.index_of(" ($");
    if p < 0 && desc.starts_with("($") {
        p = 0;
    }
    if p >= 0 && desc.ends_with(")") {
        desc = desc.sub_string(0, p);
    }
    desc
}

// The choices that a description lists in parentheses, `(DEBUG,INFO,WARN,ERROR)`, or as `cpu | heap`; [] if none.
fn choices(desc) {
    if desc.contains(" | ") {
        let out = [];
        for c in desc.split(" | ") {
            c.trim();
            if c == "" || c.contains(" ") {
                return [];
            }
            out.push(c);
        }
        return out;
    }
    let a = desc.index_of("(");
    let b = desc.index_of(")");
    if a < 0 || b < a + 2 {
        return [];
    }
    let inner = desc.sub_string(a + 1, b - a - 1);
    if !inner.contains(",") || inner.contains(" ") {
        return [];
    }
    inner.split(",")
}

// Whether a path is a directory, by its description.
fn is_dir(desc) {
    let d = desc.to_lower();
    d.contains("directory") || d.contains(" dir") || d.contains("folder")
}

// The value `cur` of an option `o` (#{desc, value}), after `prefix` (`--home=`).
fn value(o, cur, prefix) {
    if o.value == "PATH" {
        if is_dir(o.desc) {
            return if prefix == "" { kinds::dirs(cur) } else { kinds::listing(cur, prefix, true) };
        }
        return if prefix == "" { () } else { kinds::files(cur, prefix) };
    }
    let cs = choices(o.desc);
    if prefix == "" { cs } else { #{prefix: prefix, candidates: cs} }
}

// The lines `NAME  DESCRIPTION` under the headings of the COMMANDS of urfave/cli's help (ACTIONS, PROPERTIES,
// ITEMS), as candidates.
fn urfave_commands(text) {
    let out = [];
    let on = false;
    for line in text.split("\n") {
        if line == "" {
            continue;
        }
        if !line.starts_with(" ") {
            on = line == "COMMANDS:";
            continue;
        }
        if !on || !line.starts_with("     ") || line.starts_with("      ") {
            continue;
        }
        let t = line;
        t.trim();
        let gap = t.index_of("  ");
        if gap < 0 {
            out.push(t);
        } else {
            let d = t.sub_string(gap);
            d.trim();
            out.push(if d == "" { t.sub_string(0, gap) } else { #{value: t.sub_string(0, gap), desc: d} });
        }
    }
    out
}

// The help of `syncthing cli config WORDS...`, `argv` being the line up to `config` (with its kong options).
fn config_help(argv, words) {
    sh::capture_cached(30, ["timeout", "3"] + argv + words + ["-h"]).out
}

// The folders of the configuration, for `<folder-id>` (`flags`: the kong options of the line).
fn folders(prog, flags) {
    urfave_commands(config_help([prog, "cli"] + flags + ["config"], ["folders"]))
        .filter(|c| type_of(c) == "string")
}

fn complete(words, i) {
    let prog = words[0];
    let cur = words[i];
    let path = [];
    let h = info(prog, path);
    if !h.completes {
        return ();
    }
    let flags = [];   // the options of the line, with their values
    let npos = 0;     // the arguments after the last command
    let j = 1;
    while j < i {
        let w = words[j];
        if w.starts_with("-") && w.len() > 1 {
            flags.push(w);
            let o = h.opts[w];
            if o != () && o.value != () {
                if j + 1 == i {
                    return value(o, cur, "");
                }
                j += 1;
                flags.push(words[j]);
            }
        } else if npos == 0 && h.cmds.contains(w) {
            path.push(w);
            if path == ["cli", "config"] {
                return config(words.extract(0, j + 1), words.extract(j + 1, i - j - 1), cur);
            }
            h = info(prog, path);
        } else {
            npos += 1;
        }
        j += 1;
    }
    let eq = cur.index_of("=");
    if cur.starts_with("--") && eq > 0 {
        let o = h.opts[cur.sub_string(0, eq)];
        return if o == () || o.value == () { [] } else { value(o, cur.sub_string(eq + 1), cur.sub_string(0, eq + 1)) };
    }
    if !cur.starts_with("-") && h.cmds.is_empty() {
        if npos >= h.args.len() {
            return [];
        }
        let a = h.args[npos];
        if a.name == "folder-id" || a.name == "folder" {
            return folders(prog, flags);
        }
        if a.name == "path" || a.name == "file" {
            return if is_dir(a.desc) { kinds::dirs(cur) } else { () };
        }
        return choices(a.desc);
    }
    let line = words.extract(0, i + 1);
    if line.some(|w| w.contains(" ") || w.contains("\"") || w.contains("'")) {
        return ();
    }
    let l = words[0];
    for w in words.extract(1, i) {
        l += " " + w;
    }
    let r = sh::capture(["env", "COMP_LINE=" + l, "COMP_POINT=" + l.len(), prog]);
    if r.status != 0 {
        return ();
    }
    let out = [];
    for c in r.out.split("\n") {
        if c == "" {
            continue;
        }
        let d = if h.cmds.contains(c) { h.cmds[c] } else { h.opts[c]?.desc };
        out.push(if d == () || d == "" { c } else { #{value: c, desc: d} });
    }
    out
}

// `syncthing cli config WORDS... CUR`: `argv` is the line up to `config`.
fn config(argv, words, cur) {
    if cur.starts_with("-") {
        return [];
    }
    let names = words.filter(|w| !w.starts_with("-"));
    if !names.is_empty() && names[-1] == "set" {
        return [];
    }
    urfave_commands(config_help(argv, names))
}
