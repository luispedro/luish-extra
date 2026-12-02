// The Elm compiler, elm (Elm 0.19.1, its last release), and its kinds: the packages of Elm's registry
// (`$ELM_HOME/0.19.1/packages/registry.dat`, which elm keeps up to date) and their versions.
import "../extra-lib/files" as lib_files;
import "../extra-lib/text" as lib_text;

// This plugin's `MODULE:NAME` (a kind or sub_spec) by the module's path, whatever the source is called.
fn own(name) { sh::plugin_dir() + "/" + name }

fn k(name) { own("elm:") + name }

// elm COMMAND [OPTIONS] [ARGS] (the `--help` of each command). Options take their value after `=` or as the next
// word.
fn elm() {
    let help = `
        --help  show help
    `;
    #{
        opts: `
            --help     show help
            --version  show the version
        `,
        commands: `
            repl     open an interactive programming session
            init     start an Elm project (an elm.json file)
            reactor  start a local server that compiles Elm files when they are opened
            make     compile Elm code into JS or HTML
            install  fetch a package from package.elm-lang.org for the project
            bump     bump the package's version number by its API changes
            diff     show the API changes between versions of a package
            publish  publish the package on package.elm-lang.org
        `,
        values: #{"--interpreter": "commands", "--port": "none", "--output": "files", "--report": ["json"],
            "--docs": k("json")},
        subs: #{
            "repl": #{
                opts: `
                    --interpreter=INTERPRETER  path to an alternate JS interpreter, like node or nodejs
                    --no-colors                turn off the colors in the REPL
                    --help                     show help
                `,
                args: ["none"],
            },
            "init": #{opts: help, args: ["none"]},
            "reactor": #{
                opts: `
                    --port=PORT  the port of the server (default: 8000)
                    --help       show help
                `,
                args: ["none"],
            },
            "make": #{
                opts: `
                    --debug               turn on the time-travelling debugger
                    --optimize            turn on optimizations to make code smaller and faster
                    --output=OUTPUT-FILE  the name of the resulting JS or HTML file (/dev/null for none)
                    --report=REPORT-TYPE  the format of error messages (json)
                    --docs=JSON-FILE      generate a JSON file of documentation for a package
                    --help                show help
                `,
                args: [k("sources")],
            },
            "install": #{opts: help, args: [k("packages"), "none"]},
            "bump": #{opts: help, args: ["none"]},
            // elm diff [VERSION [VERSION]] | PACKAGE VERSION VERSION
            "diff": #{opts: help, args: [k("diff_first"), k("diff_second"), k("diff_third"), "none"]},
            "publish": #{opts: help, args: ["none"]},
        },
    }
}

fn spec(cmd) {
    switch cmd {
        "elm" => elm(),
        _ => #{},
    }
}

// Elm's home: `$ELM_HOME`, or ~/.elm.
fn elm_home() {
    let h = sh::getvar("ELM_HOME");
    if h != () && h != "" { h } else { (sh::getvar("HOME") ?? "") + "/.elm" }
}

// The bytes of a file as fs::read_file gives it: the bytes that aren't UTF-8 come as the characters U+10FF80 to
// U+10FFFF (U+10FF00 + the byte), which are four bytes in UTF-8 (F4 8F BE|BF ..). They are few in Elm's
// registry, so only the parts of the file that have one are gone through byte by byte.
fn file_bytes(text) {
    let raw = text.to_blob();
    if !raw.contains(0xF4) {
        return raw;
    }
    let n = raw.len();
    let b = blob();
    let i = 0;
    while i < n {
        let end = if i + 4096 < n { i + 4096 } else { n };
        let chunk = raw.extract(i, end - i);
        if !chunk.contains(0xF4) {
            b.append(chunk);
            i = end;
            continue;
        }
        // An escape may cross `end`: the loop ends after it.
        let p = i;
        while p < end {
            let x = raw[p];
            if x == 0xF4 && p + 3 < n && raw[p + 1] == 0x8F && (raw[p + 2] == 0xBE || raw[p + 2] == 0xBF) {
                b.push(0x80 | ((raw[p + 2] & 1) << 6) | (raw[p + 3] & 0x3F));
                p += 4;
            } else {
                b.push(x);
                p += 1;
            }
        }
        i = p;
    }
    b
}

// Rhai copies a function's arguments, so the functions that go through the registry (`b`, 150 KB) are called once
// for it, not for each package or version.

// The packages of Elm's registry, the bytes `b` (Haskell's Data.Binary encoding of the compiler's
// `Deps.Registry.Registry`): the number of versions (8 bytes) and a map, its size (8 bytes) and its pairs in order.
// A pair is a package, its author and project (each a byte for the length, then the name), and its versions, the
// newest one, then the number (8 bytes) and the list of the others, newest first (each three bytes, MAJOR, MINOR
// and PATCH, or, if one is over 255, the byte 255 and three 16-bit numbers, big-endian: Rhai's `parse_be_int(p, 2)`
// puts the bytes on top of its number). The result: `at`, where the versions of each `AUTHOR/PROJECT` start in `b`,
// and `packages`, the candidates, with the newest version as the description.
fn parse_registry(b) {
    let at = #{};
    let packages = [];
    try {
        let n = b.parse_be_int(8, 8);
        let p = 16;
        for j in 0..n {
            let la = b[p];
            let lp = b[p + 1 + la];
            let name = b.extract(p + 1, la).as_string() + "/" + b.extract(p + 2 + la, lp).as_string();
            p += 2 + la + lp;
            at[name] = p;
            let newest = if b[p] == 255 {
                p += 7;
                `${b[p - 6] * 256 + b[p - 5]}.${b[p - 4] * 256 + b[p - 3]}.${b[p - 2] * 256 + b[p - 1]}`
            } else {
                p += 3;
                `${b[p - 3]}.${b[p - 2]}.${b[p - 1]}`
            };
            packages.push(#{value: name, desc: newest});
            let m = b.parse_be_int(p, 8);
            p += 8;
            for v in 0..m {
                p += if b[p] == 255 { 7 } else { 3 };
            }
        }
    } catch {
        // A registry that isn't in this format (another version of elm's): the packages read so far.
    }
    #{at: at, packages: packages}
}

// The versions that start at `p` in the registry `b`, newest first.
fn registry_versions(b, p) {
    let vs = [];
    let left = -1;
    try {
        while left != 0 {
            if b[p] == 255 {
                vs.push(`${b[p + 1] * 256 + b[p + 2]}.${b[p + 3] * 256 + b[p + 4]}.${b[p + 5] * 256 + b[p + 6]}`);
                p += 7;
            } else {
                vs.push(`${b[p]}.${b[p + 1]}.${b[p + 2]}`);
                p += 3;
            }
            if left < 0 {
                left = b.parse_be_int(p, 8);
                p += 8;
            } else {
                left -= 1;
            }
        }
    } catch {
    }
    vs
}

// The packages that elm knows of: `#{bytes, at, packages}`, the registry, where each package's versions are in it
// and the packages as candidates, or, with no registry, `#{dirs}`, the directory of the packages that elm has
// downloaded (`AUTHOR/PROJECT/VERSION`).
fn registry() {
    let dir = elm_home() + "/0.19.1/packages";
    let f = dir + "/registry.dat";
    if !fs::is_file(f) {
        return #{dirs: dir};
    }
    let key = "elm_registry:" + f;
    sh::cache_get(key, [f]) ?? sh::cache_put(key, 3600, [f], {
        let b = file_bytes(fs::read_file(f) ?? "");
        let r = parse_registry(b);
        r.bytes = b;
        r.packages.sort(|x, y| if x.value < y.value { -1 } else if x.value > y.value { 1 } else { 0 });
        r
    })
}

// The versions of the package `name`, newest first.
fn package_versions(reg, name) {
    if reg.dirs == () {
        let p = reg.at[name];
        return if p == () { [] } else { registry_versions(reg.bytes, p) };
    }
    if !name.contains("/") || name.contains("..") {
        return [];
    }
    let d = reg.dirs + "/" + name;
    let vs = (fs::list_dir(d) ?? []).filter(|v| fs::is_dir(d + "/" + v));
    vs.reverse();
    vs
}

// The packages (`AUTHOR/PROJECT`) that start with `cur`, with their newest version as the description.
fn packages(cur) {
    let reg = registry();
    if reg.dirs == () {
        return reg.packages.filter(|c| c.value.starts_with(cur));
    }
    let out = [];
    for a in fs::list_dir(reg.dirs) ?? [] {
        for p in fs::list_dir(reg.dirs + "/" + a) ?? [] {
            let n = a + "/" + p;
            if n.starts_with(cur) && fs::is_dir(reg.dirs + "/" + n) {
                let vs = package_versions(reg, n);
                out.push(#{value: n, desc: if vs.is_empty() { "" } else { vs[0] }});
            }
        }
    }
    out
}

// The name of the package of the project (elm.json's `name`, if its `type` is `package`), or ().
fn own_package() {
    let f = fs::find_up("elm.json");
    if f == () {
        return ();
    }
    let text = fs::read_file(f) ?? "";
    if !lib_text::is_json_object(text) {
        return ();
    }
    let j = parse_json(text);
    if j["type"] == "package" && type_of(j.name) == "string" { j.name } else { () }
}

// The versions of the project's package.
fn own_versions() {
    let name = own_package();
    if name == () { [] } else { package_versions(registry(), name) }
}

// The first argument of `elm diff` on the line `words` (the first word after `diff` that isn't an option), or "".
fn diff_first(words) {
    let k = words.index_of("diff");
    if k >= 0 {
        for w in words.extract(k + 1) {
            if !w.starts_with("-") {
                return w;
            }
        }
    }
    ""
}

fn kind(name, cur, words) {
    switch name {
        "sources" => lib_files::with_suffix(cur, [".elm"], ["elm-stuff", "node_modules"]),
        "json" => lib_files::with_suffix(cur, [".json"], ["elm-stuff", "node_modules"]),
        "packages" => packages(cur),
        // A package, or a version of the project's package.
        "diff_first" => if cur.contains("/") { packages(cur) } else { own_versions() + packages(cur) },
        // The versions of the package before, or of the project's package.
        "diff_second" => {
            let first = diff_first(words);
            if first.contains("/") { package_versions(registry(), first) } else { own_versions() }
        }
        "diff_third" => {
            let first = diff_first(words);
            if first.contains("/") { package_versions(registry(), first) } else { [] }
        }
        _ => throw `unknown kind: ${name}`,
    }
}
