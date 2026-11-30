#!/usr/bin/env bash

set -u

# iNiR's own yt-dlp first (setup keeps it current: distro packages fall behind YouTube), then the system one.
# --force-ipv4: this host advertises a global IPv6 address but has no working IPv6 route, so yt-dlp's
# default address selection hangs on "Downloading webpage" while curl falls back to IPv4. Force IPv4
# for every yt-dlp call (playback, search, mpv's ytdl_hook) so none of them stall.
# player_client=visionos: the default client set hands mpv/ffmpeg a TVHTML5 URL that googlevideo
# answers with 403, so playback never starts. The visionos client returns a URL that actually serves
# bytes (verified 206). Applied in the shared runner so mpv's ytdl_hook gets it too.
own="${XDG_DATA_HOME:-$HOME/.local/share}/inir/yt-dlp/yt-dlp"
if [[ -x "$own" ]]; then
    exec "$own" --force-ipv4 --extractor-args "youtube:player_client=visionos" "$@"
fi

if command -v yt-dlp >/dev/null 2>&1; then
    exec yt-dlp --force-ipv4 --extractor-args "youtube:player_client=visionos" "$@"
fi

printf 'iNiR YT Music runtime: yt-dlp is unavailable\n' >&2
exit 127
