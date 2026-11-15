# mencoder: its options (MEncoder 1.5's: those it shares with mplayer, and its own), the encoders, formats and video
# filters of `mencoder -NAME help`, of tests/bin/mencoder, a stand-in (cut short), and the codecs and demuxers of
# tests/bin/mplayer's, as mencoder lists them only as it opens a file; the profiles from ~/.mplayer/mencoder.conf.
__luish_internal plugin load "$EXTRA/completion/gui"
echo "load $?"
c() {
    echo "--- $1"
    __luish_internal complete "$1"
}
mkdir -p .mplayer
touch movie.mkv movie.srt
cat > .mplayer/mencoder.conf <<'CONF'
[xvid]
profile-desc="MPEG-4 ASP"
ovc=xvid
[h264]
ovc=x264
CONF
echo "load" > .mplayer/config
echo "=== options"
c 'mencoder -o'
c 'mencoder -no'
c 'mencoder -vo'
c 'mencoder -vf'
echo "=== values"
c 'mencoder -ovc '
c 'mencoder -oac mp'
c 'mencoder -of '
c 'mencoder -vf h'
c 'mencoder -vf-add scale=640:-2,h'
c 'mencoder -vc ffh'
c 'mencoder -demuxer m'
c 'mencoder -profile '
c 'mencoder -o m'
c 'mencoder -passlogfile m'
echo "=== arguments"
c 'mencoder movie.mkv -ovc copy -oac copy -o out.avi m'
echo "=== without mencoder"
PATH=/nonexistent
c 'mencoder -ovc '
c 'mencoder m'
