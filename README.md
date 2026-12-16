# luish-extra

Tab completion for [luish](https://github.com/luispedro/luish), for the programs that its standard library leaves out:
bioinformatics tools (`bio`), scientific computing (`science`), desktop programs (`gui`), development (`dev`), system
administration (`system`), audio, video, images and PDFs (`media`) and HPC clusters (`hpc`). Each plugin can be enabled on its own. And
[colour schemes](#colour-schemes) for luish's highlighting, for dark and light backgrounds (`themes`), and cached set-ups
of [conda](#conda) (`conda`) and [nvm](#nvm) (`nvm`), zsh's [zmv](#zmv) (`zmv`), and [pathed](#pathed) (`pathed`), to see and
edit `PATH`.

Completion knows each program's options and subcommands, and the kind of value each one takes: `samtools sort -O`
offers `BAM`, `CRAM` and `SAM`, `samtools view -T` offers FASTA files and `samtools view in.bam` the reference names
in its header, `pytest tests/test_x.py::` the tests in that file, and `ruff check --select F4` the rule codes
`F401`, `F403`, ... Option tables are written from each tool's own `--help`, and
[`completion-todo.md`](completion-todo.md) records the version each one was checked against.

## What is supported

<!-- docs/supported.md includes the parts between the comments "supported N" and "/supported N", so links there
must work from docs/ too. scripts/counts.py prints the table, and CI checks it. -->
<!-- supported 1 -->
325 commands are completed so far, by 286 tools (a tool can bring several commands: BLAST+ is `blastn`, `blastp`,
`makeblastdb` and 16 others):

| Plugin    | Commands | Tools done / listed |
|-----------|---------:|--------------------:|
| `bio`     |      183 |           174 / 771 |
| `science` |       43 |             26 / 68 |
| `gui`     |       51 |             42 / 42 |
| `dev`     |       22 |             19 / 89 |
| `system`  |        5 |               4 / 5 |
| `media`   |       14 |             14 / 22 |
| `hpc`     |        7 |              7 / 14 |
| **Total** |  **325** |      **286 / 1011** |

Commands are completed by the name you type, not the name of their Bioconda package (`STAR`, not `star`;
`featureCounts`, not `subread`). Commands that std's `completion` plugin already covers (`rg`, `fd`, `jq`, `uv`, `pixi`,
`conda`, `docker`, ...) are left to it.
<!-- /supported 1 -->

The tools to support are listed in [`docs/completion.md`](docs/completion.md) and, with a box per tool, in
[`completion-todo.md`](completion-todo.md), which gives the version each ticked tool was checked against. The
sections below list what each plugin completes, and [what to check](#when-tab-doesnt-offer-what-you-expect) when Tab
doesn't offer what you expect.

## Enabling

Requires luish 0.8.0 or later (the plugins say so in their `plugin.toml`, and an older luish doesn't load them), and
its `std.completion` plugin. The plugins depend on it and on `extra-lib`, this
collection's library of shared helpers, so luish loads them first; `extra-lib` is not listed by `plugin
list-available`.

The simplest way is `plugin add`, in luish:

```console
$ plugin add luispedro/luish-extra extra
$ plugin add extra/completion/all
```

The first command adds the repository to `[plugins.available]` in `config.toml`, under the name `extra` (any name
works), and fetches it. Its completion plugins are then `extra/completion/bio`, `extra/completion/science`, ...
(`plugin list-available` lists them). The second enables `all`, which loads `bio`, `science`, `gui`, `dev`,
`system`, `media` and `hpc`. To have only some of them, enable them one by one instead (`plugin add extra/completion/bio`, ...).

Or, by hand, in `config.toml` (then run `plugin sync`):

```toml
[plugins.available]
extra = { gh = "luispedro/luish-extra", release = "luish" }

[plugins.enabled]
extra.completion.all = "*"        # or "extra/completion/all" = "*"
```

To have only some of them, enable them one by one instead:

```toml
[plugins.enabled]
extra.completion.bio = "*"
extra.completion.science = "*"
```

`release = "luish"` keeps you on the newest release made for your version of luish, so that the plugins never need a
newer luish than yours. `plugin add` writes the source without it, and so follows `main`, which may need a newer luish
than yours: add `release = "luish"` to the line by hand.
The releases are tags `vX.Y.N`, the `N`th for luish `X.Y`: `v0.8.0` is the first for luish 0.8, and `v0.8.1`, ... come
as commands are added. `main` moves on with luish's own `main`, and starts the tags for luish `X.Y` once it is
released. `plugin update` moves to a newer release, and `plugin sync`, after luish is upgraded, to the releases for the
new version.

A plugin costs little until it is used: each module is compiled the first time Tab is pressed for one of its commands.

<!-- supported 2 -->
## Programs that complete themselves

Some programs know their own completions, and are asked rather than described here:

- Python programs built with [Click](https://click.palletsprojects.com/) (`multiqc`, `cooler`, `nf-core`, `proksee`,
  ...) go through std's Click bridge. Each Tab runs the program, so only those that answer in under a second are
  registered; a slower one (`cooltools`, `genomad`, `iphop`, `planemo`, ...: 1.4 to 5 s) can be added with
  `complete-click PROG` if you accept the wait.
- Go programs built with Cobra (`seqkit`, `csvtk`, `taxonkit`, `apptainer`) go through std's Cobra bridge.
- `aws` is asked through its own `aws_completer`.
- `git-annex` and `syncthing` complete themselves with their own protocols (what their bash completion uses).

If such a program isn't installed, or doesn't answer, Tab offers filenames.

A few programs have their options read from the installed version when Tab is pressed, so that they follow it: `mmseqs`,
`xsv`, `qsv`, `ruff`, `codex` and `claude` (from their `-h`), `mpv` (`--list-options`), `inkscape`'s actions, and the
private options of the codecs, formats and filters of `ffmpeg` (`-h encoder=libx264`).

## `bio`

Options, subcommands, and values by kind: FASTA, FASTQ, BAM, BED, ... files by extension; reference names for regions,
from a `.fai` or a BAM header; presets and output formats.

Done: `ngless`, `SemiBin2` / `SemiBin`, `macrel`, `argnorm`; `samtools`, `bcftools`, `bedtools`, `tabix`, `bgzip`,
`htsfile`, `sambamba`, `bamtools`, `samblaster`, `mosdepth`, `cramino`, `vcftools`; `bwa`, `bwa-mem2`, `bowtie2`,
`hisat2`, `minimap2`, `strobealign`, `STAR`, `kallisto`, `featureCounts`; BLAST+ (`blastn` and the rest), `diamond`,
`mmseqs`, HMMER; `vsearch`, `cd-hit` (and `cd-hit-est`, ...); `fastp`, `fastqc`, `falco`, `cutadapt`, `trimmomatic` (its
steps, and the adapter files that come with it), `trim_galore`, `fastq_screen`, `seqtk`, `filtlong`, `chopper`, `nanoq`,
`rasusa`, `porechop`, `NanoPlot`, `NanoFilt`, `NanoStat`; assembly and annotation (`spades.py`, `megahit`, `flye`,
`quast`, `busco`, `prodigal`, `pyrodigal`, `prokka`, `bakta`, `barrnap`, eggnog-mapper's `emapper.py` and its scripts);
profiling of metagenomes (`kraken2`, `bracken`, `krakenuniq`, `centrifuge`, `kaiju`, `metaphlan`, `humann`, `motus`);
binning and MAGs (`metabat2`, `concoct`, `run_MaxBin.pl`, `vamb`, `DAS_Tool`, `checkm`, `checkm2`, `gunc`, `gtdbtk`, `dRep`,
`coverm`); `rgi`, `amrfinder` (the taxonomy groups of its database, for `--organism`); `seqkit`, `csvtk` and `taxonkit`
(which complete themselves, as Cobra programs); and, through the Click bridge, `multiqc`, `peddy`, `genmod`,
`plassembler`, `cooler`, `pairtools`, `checkv`, `virsorter`, `metacoag`, `harpy`, `defense-finder`, `dnaapler`,
`genomepy`, `freyja`, `fastq-dl` and `biom`.
`completion-todo.md` has the tool versions they were checked against.

## `science`

Workflows, writing, Python and R, tabular data and a few command-line utilities. Some of it reads the project you are
in: the rules and included files of a `Snakefile` (targets, `-R`, `--until`), the profiles of a `nextflow.config`, the
runs of `.nextflow/history`, the downloaded Nextflow projects, the parameters of an nf-core pipeline's
`nextflow_schema.json`; and the installed program: pandoc's formats and extensions, Miller's separator names, the
commands of `xsv` and `qsv` and their options (read from their `-h`), the `jupyter-*` programs in `PATH`.

Done: `jug`, `snakemake`, `nextflow`, `nf-core`, `nf-test`, `cwltool`; `quarto`, `pandoc`, `latexmk`, `pdflatex`,
`xelatex`, `lualatex`, `bibtex`; `ipython`, `jupyter`, `Rscript` and `R`; `gnuplot`, `datamash`; `mlr`, `xsv`, `qsv`,
`duckdb`; `parallel`, `aria2c`, `pigz` and `unpigz`, `apptainer` (Cobra; `singularity` is registered the same way, but was not run),
`aws`.

## `gui`

Desktop programs. It reads the installed LibreOffice's filter registry (found from the `soffice` in `PATH`): the
formats of `--convert-to` (`pdf`, `docx`, ...) and, after `EXT:`, the filters that write them (`pdf:writer_pdf_Export`),
and the input filters of `--infilter=`; and CUPS's printers (`lpstat -e`) for `--pt` and `--printer-name`. mpv's
options are read from the installed mpv (`--list-options`), with the values of its choices and the video outputs,
filters, profiles and audio devices it lists; mplayer's video and audio outputs, filters, codecs and demuxers from
`mplayer -vo help` and the like, and its profiles from its configuration files (and mencoder's encoders and formats, from `mencoder -ovc help` and the
like); and Inkscape's actions (`--actions`) from `inkscape --action-list`, and
the object IDs of `--export-id`, `--query-id` and `--select` from the SVG files on the command line. It also reads
kate's sessions, GIMP's session files, and OBS's profiles, scene collections and scenes (of the collection given or the
current one); Firefox's and Thunderbird's profiles (`-P`) and Chrome's (`--profile-directory`); VS Code's installed
extensions and profiles, and the subcommands of `code tunnel`, `code serve-web` and `code agent` from their help;
Krita's workspaces, window layouts and sessions; xrandr's outputs and modes, gsettings's schemas, keys and the values of
enum and boolean keys, dconf's keys and directories, and wmctrl's windows. xdotool's commands are completed as they are
chained (`xdotool search --name x windowactivate`).

Done: `firefox`, `thunderbird`, `chromium`, `google-chrome`; `libreoffice` and `soffice`, `evince`, `okular`,
`zathura`, `xdg-open`; `code`, `meld`, `gedit`, `kate`; `vlc` (and `cvlc`), `mpv`, `mplayer`, `mencoder`, `gimp`,
`inkscape`, `krita`, `blender`, `obs`, `audacity`, `eog`; `cytoscape` (and `Cytoscape`, `cytoscape.sh`), `jalview`, Artemis (`art`, `act`,
`bamview`, `dnaplotter`), `tablet`, `BandageNG`, `proksee` (Click), `pymol`, `chimerax`, `vmd`; `xrandr`, `gsettings`,
`dconf`, `notify-send`, `wmctrl`, `xdotool`, `swaymsg`, `hyprctl`.

## `dev`

Python tooling, coding agents and command-line utilities, beyond what std's `completion` plugin covers. It reads the
project: the tests of a test file for pytest (`test_x.py::TestY::test_z`), the markers its configuration files register
(`-m`), the groups, extras, dependencies, scripts and sources of `pyproject.toml` and the packages of `poetry.lock` for
poetry, the repositories of `~/.pypirc` for twine; and the installed program: ruff's options, linters and rule codes
(`--select F4` offers `F401`, ...), bat's languages and themes, the options and commands of `claude` and `codex` (with
the agents of `.claude/agents` for `claude --agent`, and the profiles of `$CODEX_HOME` for `codex --profile`). tox's
environments (`-e`, generative names such as `py3{11-13}` expanded) and labels come from `tox.ini`, `setup.cfg`,
`pyproject.toml` or `tox.toml`, and pipx's environments, their apps and injected packages from its home.

Done: `pytest` (with the options of pytest-xdist and pytest-cov), `ruff`, `mypy` (its error codes, and the inverses of
its flags), `poetry`, `twine`, `virtualenv`, `tox`, `pipx`, `coverage`, `pylint` (its messages, by symbol or ID, and
extensions), `flake8` (the codes of pycodestyle, pyflakes and mccabe), `autopep8` (its fixes), `cython` and `cythonize`
(compiler directives for `-X`); `elm` (the packages of Elm's registry for `elm install`, and their versions for `elm
diff`); `claude`, `codex`, `opencode`; `fzf`, `bat` (and `batcat`).

## `system`

Done: `borg` (repositories, and `::ARCHIVE` with `BORG_REPO`; compression specs), `fusermount` and `fusermount3` (the
FUSE mount points, for `-u`), `git-annex` and `git annex` (which completes itself: its commands, options, remotes and
backends), `syncthing` (which completes itself too: its commands and options, with their values, and the folders,
devices and settings of the running syncthing for `syncthing cli config`).

## `media`

`ffmpeg`, whose options depend on where they are: those of an input before the first `-i`, those of an output after
it, and the private options of the codecs and the format chosen for the same input or output (`-c:v libx264 -preset`,
`-f mp4 -movflags`). An option takes a stream specifier (`-c:` offers `-c:v`, `-c:a`, ...; `-metadata:s:a`), and
`-c:v` offers video encoders (or decoders, for an input). The codecs, formats, filters, pixel formats, sample formats,
channel layouts, bitstream filters and hardware accelerations are read from the installed ffmpeg. The values of `-vf`,
`-af` and `-filter_complex` are filtergraphs (filters, their options, and the constants of these:
`scale=w=1280:in_range=full`); flags combine (`-movflags +faststart+frag_keyframe`); and `-map` offers the streams of
the inputs, read with `ffprobe`, and the outputs of `-filter_complex`.

Poppler's tools (`pdftotext`, `pdfinfo`, `pdftoppm`, `pdftocairo`, `pdftops`, `pdftohtml`, ...) complete PDF files and
the values of their options: the encodings of `-enc`, read from `pdftotext -listenc`, the options of `-jpegopt`, ICC
profiles, and for `pdfdetach -savefile` and `-save`, the files embedded in the PDF on the line.

Done: `ffmpeg`, `pdftotext`, `pdfinfo`, `pdftoppm`, `pdfimages`, `pdfunite`, `pdfseparate`, `pdffonts`, `pdftocairo`,
`pdftohtml`, `pdftops`, `pdfdetach`, `pdfattach`, `pdfsig`.

## `hpc`

Slurm's commands, with all their options (also those that `--help` leaves out, such as `sbatch --test-only`), and the
values that the cluster knows, asked of it when Tab is pressed: partitions (`sbatch -p` offers them with their time
limits), accounts, QOS, clusters, nodes, node features (for `-C`, after `&` or `|`), GRES (`--gres=gpu:a100`),
licenses, reservations and the user's jobs (for `scancel`, `--jobid`, `squeue -j` and `--dependency=afterok:`). Lists
are completed after a comma (`--mail-type=BEGIN,END`, `squeue --states=PENDING,RUNNING`, `sacct --format=JobID,MaxRSS`).
The command that `srun` and `salloc` run is completed by its own completer (`srun -n 4 python3 -`). The cluster's
commands run under `timeout`, so a controller that doesn't answer makes Tab offer nothing after 3 seconds rather than
hang.

Done: `sbatch`, `salloc`, `srun`, `squeue`, `scancel`, `sinfo`, `sacct`.

## When Tab doesn't offer what you expect

- `plugin list-loaded` lists the plugins that are loaded. With `all`, it shows `extra/completion/bio`,
  `extra/completion/science`, ... (with the name you gave the source), `extra/completion/extra-lib` and
  `std/completion`.
- `__luish_internal list-completions` lists the commands that have a completer, each with the plugin that registered
  it (`__luish_internal list-completions | grep samtools` shows that `bio` completes `samtools`). A command that
  isn't listed gets luish's default completion, which is filenames.
- `__luish_internal complete LINE` prints what Tab offers at the end of LINE, one match per line (the text that
  replaces the word, a tab, then the description): `__luish_internal complete 'samtools sort -O '` prints `BAM`,
  `CRAM` and `SAM`.
- A program that completes itself (Click, Cobra, `aws`, `git-annex`), or whose options are read from it when Tab is
  pressed (`mmseqs`, `ruff`, `mpv`, ffmpeg's codecs, ...), has to be installed. Tab offers only filenames, or only
  what doesn't come from the program, when the program isn't in `PATH`, fails, or doesn't answer in time. A Click
  program that takes more than a second to answer isn't registered at all: `complete-click PROG` adds it, if you
  accept the wait.
- What is read from a program is kept for up to five minutes, or until a command line names that program. Slurm's
  jobs are kept for 5 seconds, and its nodes and licenses for 30. After you upgrade a program, run it once
  (`ffmpeg -version`) to have Tab read it again.
- What is read from the project is read line by line, not parsed:
  - a Snakefile's rules are the `rule` and `checkpoint` lines at the start of a line, in the Snakefile and in the
    files it `include:`s, so rules made by `use rule ... from MODULE as ...` aren't offered;
  - pytest's tests are the `test*` functions and `Test*` classes that pytest collects by default, so those that a
    configuration selects with other `python_files`, `python_classes` or `python_functions`, and the IDs of
    parametrized tests (`test_x[case1]`), aren't offered;
  - Nextflow's profiles are the blocks directly inside the `profiles { ... }` of `nextflow.config` (and of the files
    given with `-c`), found by counting braces, so profiles in files that it reads with `includeConfig` aren't
    offered.
<!-- /supported 2 -->

## Colour schemes

The plugin `themes` (`extra/themes`) has colour schemes for luish's syntax highlighting, completion menu and
suggestions, each in a pair for dark and light backgrounds:

| Dark               | Light              | Colours                                                          |
|--------------------|--------------------|------------------------------------------------------------------|
| `ansi-dark`        | `ansi-light`       | the terminal's own 16, so they follow its palette                |
| `solarized-dark`   | `solarized-light`  | [Solarized](https://ethanschoonover.com/solarized/)              |
| `gruvbox-dark`     | `gruvbox-light`    | [gruvbox](https://github.com/morhetz/gruvbox)                    |
| `catppuccin-mocha` | `catppuccin-latte` | [Catppuccin](https://catppuccin.com/palette)                     |
| `tokyonight-night` | `tokyonight-day`   | [Tokyo Night](https://github.com/folke/tokyonight.nvim)          |

Enable the plugin, which only makes them available, and choose a pair in `config.toml`; luish takes the one that
fits the terminal's background:

```toml
[plugins.enabled]
extra.themes = "*"

[style]
colorscheme = { dark = "gruvbox-dark", light = "gruvbox-light" }
```

or try one with `style -c catppuccin-mocha` (`style -c` lists them). All of them give each kind of word the same
role: one colour for commands (functions bold, aliases italic, unknown commands bold red), one for keywords, options,
strings, variables (also in `NAME=`; exported ones bold, unset ones italic red); comments italic. Except the `ansi`
pair, they write colours as `#rrggbb`, which needs a terminal with 24-bit colour, and also set the terminal's own
background, text and cursor colours and its 16 colours while they are in use, putting them back afterwards
(`terminal-colors = false` in `[style]` keeps the terminal's own).

The palettes are other people's, used under their licenses (MIT for Solarized, gruvbox, Catppuccin and the original
Tokyo Night; Apache-2.0 for tokyonight.nvim, whose night and day styles these are). [`themes/README.md`](themes/README.md)
says where each comes from, and [`themes/LICENSES`](themes/LICENSES) has the license texts.

## conda

The plugin `conda` (`extra/conda`) does what `conda init` does for bash (conda's shell hook, then `conda activate
ENV`) in a `__luish_cache` block, so that only the first shell runs conda, and the next ones restore what it did until
the environment's packages, conda's configuration or the variables it reads change. Enable it in `config.toml`, with
the environment to activate:

```toml
[plugins.enabled]
extra.conda = { options = { env = "py3.12" } }
```

(or `plugin load extra/conda env=py3.12`). The option `root` gives the installation, if it isn't the `conda` in `PATH`
or in one of the usual places (`~/miniforge3`, `~/miniconda3`, ...). See [`docs/conda.md`](docs/conda.md) for what
the cache depends on.

## nvm

The plugin `nvm` (`extra/nvm`) does what nvm's installer puts in `~/.bashrc` (`. $NVM_DIR/nvm.sh`), then `nvm use
VERSION`, in a `__luish_cache` block, so that only the first shell reads nvm.sh and runs `nvm use`, and the next ones
restore what they did until a version is installed or removed, an alias changes, or the variables it reads change.
Enable it in `config.toml`, with the version to use:

```toml
[plugins.enabled]
extra.nvm = { options = { version = "node" } }
```

(or `plugin load extra/nvm version=node`). Without `version`, it uses the alias `default`, as nvm.sh does; `none`
only loads nvm. The option `dir` gives nvm's directory, if it isn't `$NVM_DIR` or `~/.nvm`. See
[`docs/nvm.md`](docs/nvm.md) for what the cache depends on.

## zmv

The plugin `zmv` (`extra/zmv`) has zsh's `zmv`, `zcp` and `zln`, which rename, copy or link the files that a pattern
matches, to names made of the parts that its groups matched, and `mmv`, which is `zmv -W`:

```sh
zmv '(*).txt' '$1.md'           # a.txt -> a.md, ...
zmv '(**/)(*).jpeg' '$1$2.jpg'  # also in subdirectories
mmv '*.txt' '*.md'              # the same as the first, with wildcards in both
zmv -n '(*)' '${1:l}'           # -n shows what would be done
```

Enable it with `extra.zmv = { }` (or `plugin load extra/zmv`). With a luish that has `noglob` (after 0.8.0), `mmv`
is `noglob zmv -W`, as zsh users have it, so its patterns need no quotes. See [`docs/zmv.md`](docs/zmv.md).

## pathed

The plugin `pathed` (`extra/pathed`) shows `PATH`, numbered, with what is wrong with it (directories that are
missing, duplicated, relative or empty, and the commands that each shadows), and its normalised form if that
differs, and edits it:

```sh
pathed add ~/bin           # at the front (-a: at the end; --before/--after ENTRY)
pathed rm '*conda*'        # by number, directory or pattern
pathed mv 3 first
pathed clean               # absolute, without duplicates or empty entries
pathed edit                # (or vipath) in $EDITOR, one directory per line
pathed undo                # the last change (-l: the list)
pathed which python3       # every python3 in PATH, and which one runs
```

Enable it with `extra.pathed = { }` (or `plugin load extra/pathed`). Changes are to the shell's `PATH`, not to a
file. See [`docs/pathed.md`](docs/pathed.md).

## Developing

[`docs/developing.md`](docs/developing.md) says how to add a tool, step by step, and [`CLAUDE.md`](CLAUDE.md)
how specs are written and generated. The tests:

```sh
tests/run.sh                 # all the cases
tests/run.sh bio_hts         # one
UPDATE=1 tests/run.sh bio_hts   # write the .expected file (and read it before committing it)
```

They need luish (`LUISH`, default the one in `PATH`) and a checkout of its `luish-std-plugins` (`STD_PLUGINS`, default
`../luish/luish-std-plugins`). Programs that completion runs (`samtools view -H`, `tabix -l`, `bcftools query -l`,
`mmseqs -h`, `pandoc --list-output-formats`, `xsv -h`, `qsv --list`, `mlr help list-separator-aliases`, `ruff -h`, `mpv
--list-options`, `inkscape --action-list`, `bat --list-languages`, `lpstat -e`, `code tunnel -h`, `xrandr --query`,
`gsettings`, `dconf list`, `wmctrl -l`) are stood in for by the scripts in
`tests/bin`. A test that lists a directory of `PATH` (`jupyter-*`) or the commands in it sets `PATH` itself, as does one
that finds a program's files from it (LibreOffice's registry).

## License

luish-extra is licensed under the [MIT License](COPYING.MIT), as luish is. The colour palettes that the schemes in
`themes` use are their authors', under their own licenses: see [`themes/README.md`](themes/README.md).
