# syncthing, which completes itself (kongplete's protocol, that `syncthing install-completions` sets up;
# tests/bin/syncthing stands in for 2.2.0): commands and options, with the descriptions of its help; the values
# of options, by their placeholder (PATH: directories for a directory) or the choices in their description; the
# arguments of commands (a folder ID, a directory, a choice); the tree of `cli config`, with the folders of the
# configuration.
__luish_internal plugin load "$EXTRA/completion/system"
echo "load $?"
c() {
    echo "--- $1"
    __luish_internal complete "$1"
}
mkdir -p dd/sub
touch afile
c 'syncthing '
c 'syncthing de'
c 'syncthing -'
c 'syncthing -H d'
c 'syncthing --home=d'
c 'syncthing serve --log'
c 'syncthing serve --log-level '
c 'syncthing serve --log-level=W'
c 'syncthing serve --log-file a'
c 'syncthing serve --log-file=a'
c 'syncthing serve --gui-address '
c 'syncthing -H dd serve --no-'
c 'syncthing cli '
c 'syncthing cli debug '
c 'syncthing cli debug profile '
c 'syncthing cli debug file '
c 'syncthing cli --gui-address http://127.0.0.1:8384 debug file '
c 'syncthing decrypt '
c 'syncthing decrypt --to d'
c 'syncthing cli config '
c 'syncthing cli config fo'
c 'syncthing cli config folders '
c 'syncthing cli config folders photos label '
c 'syncthing cli config folders photos label set '
c 'syncthing cli config folders -'
