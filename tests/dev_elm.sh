# elm: its commands and options, .elm files for make, and the packages of Elm's registry ($ELM_HOME/0.19.1/packages/
# registry.dat, made here: 5 packages, with bytes that aren't UTF-8 and a version over 255) and their versions for
# install and diff; without a registry, the packages that elm has downloaded.
__luish_internal plugin load "$EXTRA/completion/dev"
echo "load $?"
c() {
    echo "--- $1"
    __luish_internal complete "$1"
}
mkdir -p src/Page elm-stuff docs elmhome/0.19.1/packages pkg/src
touch src/Main.elm src/Page/Home.elm src/notes.md docs.json
printf '\000\000\000\000\000\000\200\303\000\000\000\000\000\000\000\005\003elm\004core\001\000\005\000\000\000\000\000\000\000\002\001\000\004\001\000\000\003elm\004html\001\000\000\000\000\000\000\000\000\000\000\003elm\004http\002\000\000\000\000\000\000\000\000\000\001\001\000\000\015elm-community\012list-extra\010\007\000\000\000\000\000\000\000\000\001\010\006\000\007someone\003big\377\001,\000\000\000\310\000\000\000\000\000\000\000\001\001\310\000' >elmhome/0.19.1/packages/registry.dat
printf '{"type": "package", "name": "elm/http", "version": "2.0.0"}\n' >pkg/elm.json
ELM_HOME=$PWD/elmhome
c 'elm '
c 'elm m'
c 'elm --'
c 'elm make --'
c 'elm make '
c 'elm make src/'
c 'elm make --report='
c 'elm make --docs='
c 'elm make --output '
c 'elm reactor --'
c 'elm repl --'
c 'elm install '
c 'elm install elm/h'
c 'elm install elm-'
c 'elm install elm/core '
c 'elm diff '
c 'elm diff elm/core '
c 'elm diff elm/core 1.0.4 '
c 'elm diff elm/core 1.0.4 1.0.5 '
c 'elm diff someone/big '
c 'elm diff 1.0.0 '
echo "=== a package's project (elm/http)"
cd pkg
c 'elm diff '
c 'elm diff 1.0.0 '
c 'elm diff 1.0.0 2.0.0 '
cd ..
echo "=== no registry: the packages downloaded"
mkdir -p dl/0.19.1/packages/elm/core/1.0.4 dl/0.19.1/packages/elm/core/1.0.5 dl/0.19.1/packages/elm/json/1.1.3
ELM_HOME=$PWD/dl
c 'elm install '
c 'elm diff elm/core '
