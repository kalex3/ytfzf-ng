#!/bin/sh
# Runs ytfzf offline: tests/bin/curl answers every request from tests/fixtures
set -eu
cd "$(dirname "$0")/.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

PATH="$PWD/tests/bin:$PATH"
FIXTURES="$PWD/tests/fixtures"
CURL_LOG="$tmp/curl.log"
XDG_CONFIG_HOME="$tmp/config"
XDG_CACHE_HOME="$tmp/cache"
XDG_DATA_HOME="$tmp/data"
export PATH FIXTURES CURL_LOG XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME
mkdir -p "$XDG_CONFIG_HOME/ytfzf"

fail=0
check() {
	name=$1
	got=$2
	want=$3
	if [ "$got" = "$want" ]; then
		printf 'ok  %s\n' "$name"
	else
		printf 'FAIL %s\n  got  %s\n  want %s\n' "$name" "$got" "$want" >&2
		fail=1
	fi
}

# prints everything ytfzf scraped as one json array, the requests it made go to $CURL_LOG
scrape() {
	: >"$CURL_LOG"
	./ytfzf -A -IJ "$@" 2>"$tmp/stderr" | jq -s 'add // []'
}

field() {
	printf '%s' "$results" | jq -c -r "$1"
}

request() {
	sed -n "${1}p" "$CURL_LOG"
}

sp() {
	scrape "$@" query >/dev/null
	sed -n 's/.* sp=\([^ ]*\).*/\1/p' "$CURL_LOG"
}

results=$(scrape 'rust lang')
check search-request "$(request 1)" "GET results hl=en search_query=rust lang sp=EgIQAVAU gl=US"
check search-ids "$(field 'map(.ID) | join(" ")')" "aaaaaaaaaaa bbbbbbbbbbb PLtest UCtesttesttesttesttest01"
check search-escapes "$(field '.[0].title')" 'Café & "quotes" / slash'
check search-video "$(field '.[0] | [.scraper, .channel, .duration, .views, .date, .url, .thumbs]')" \
	'["youtube_search","Chan A","3:34","1.2K views","2 days ago","https://youtube.com/watch?v=aaaaaaaaaaa","https://i.ytimg.com/vi/aaaaaaaaaaa/hqdefault.jpg"]'
check search-live "$(field '.[1].title')" "[live] Stream"
check search-playlist "$(field '.[2] | [.title, .channel, .duration, .thumbs, .action]')" \
	'["[playlist] A list","Chan C","12 videos","https://i.ytimg.com/vi/x/hq.jpg","scrape type=youtube-playlist search=https://youtube.com/playlist?list=PLtest"]'
check search-channel "$(field '.[3] | [.title, .duration, .thumbs, .action]')" \
	'["[channel] Chan D","5 videos","https://yt3.ggpht.com/d","scrape type=youtube-channel search=https://www.youtube.com/channel/UCtesttesttesttesttest01"]'

check sp-upload-date "$(sp --sort-by=upload_date)" "CAISAhABUBQ"
check sp-short "$(sp --video-duration=short)" "EgQQARgEUBQ"
check sp-hd "$(sp --features=hd)" "EgQQASABUBQ"
check sp-all-types "$(sp --type=all)" "UBQ"
check sp-page-start "$(sp --pages-start=2)" "EgIQAUgUUBQ"

scrape --region=DE query >/dev/null
check region "$(request 1 | sed 's/.* //')" "gl=DE"

results=$(scrape --pages=2 query)
check pages-request "$(request 2)" "POST youtubei/v1/search PAGE2"
check pages-ids "$(field 'map(.ID) | join(" ")')" "aaaaaaaaaaa bbbbbbbbbbb PLtest UCtesttesttesttesttest01 ddddddddddd"

results=$(scrape -c youtube-playlist 'https://www.youtube.com/playlist?list=PLcore&index=2')
check playlist-requests "$(tr '\n' ';' <"$CURL_LOG")" "GET playlist hl=en list=PLcore;POST youtubei/v1/browse PL2;POST youtubei/v1/browse PL3;"
check playlist-ids "$(field 'map(.ID) | join(" ")')" "video000001 video000002 video000003"

results=$(scrape -c youtube-channel https://www.youtube.com/@test)
check channel-request "$(request 1)" "GET @test/videos hl=en"
check channel-video "$(field '.[0] | [.ID, .title, .channel, .duration]')" '["eeeeeeeeeee","On {the} channel","Test Channel","10:00"]'

for link in \
	"https://www.youtube.com/c/legacy c/legacy" \
	"https://www.youtube.com/user/old/featured user/old" \
	"UCtesttesttesttesttest01 channel/UCtesttesttesttesttest01" \
	"https://yewtu.be/channel/UCtesttesttesttesttest01?a=b channel/UCtesttesttesttesttest01"; do
	scrape -c youtube-channel "${link% *}" >/dev/null
	check "channel-path ${link% *}" "$(request 1)" "GET ${link#* }/videos hl=en"
done

check channel-link "$(./ytfzf --channel-link=https://www.youtube.com/@test 2>/dev/null)" "https://www.youtube.com/channel/UCtesttesttesttesttest01"

printf '%s\n' "https://www.youtube.com/@test" "" "# a comment" "https://yewtu.be/channel/UCtesttesttesttesttest01 # an invidious link" >"$XDG_CONFIG_HOME/ytfzf/subscriptions"
results=$(scrape -c S)
check subscriptions-requests "$(LC_ALL=C sort "$CURL_LOG" | tr '\n' ';')" "GET @test/videos hl=en;GET channel/UCtesttesttesttesttest01/videos hl=en;"
check subscriptions-ids "$(field 'map(.ID) | join(" ")')" "eeeeeeeeeee"

results=$(scrape -c R 'https://www.youtube.com/watch?v=aaaaaaaaaaa')
check recommended-request "$(request 1)" "POST youtubei/v1/next aaaaaaaaaaa"
check recommended "$(field '.[0] | [.ID, .title, .channel, .duration]')" '["fffffffffff","Related","Chan F","1:00"]'

results=$(scrape --pages=2 -c comments 'https://www.youtube.com/watch?v=aaaaaaaaaaa')
check comments-requests "$(cut -d ' ' -f 3 "$CURL_LOG" | tr '\n' ' ')" "aaaaaaaaaaa COMMENTS1 COMMENTS2 "
check comments-ids "$(field 'map(.ID) | join(" ")')" "comment1 comment2 comment3"
check comment "$(field '.[0] | [.title, .description, .date, .thumbs, .url]')" \
	'["@one","Hi there","1 day ago","https://yt3.ggpht.com/big","https://youtube.com/watch?v=aaaaaaaaaaa&lc=comment1"]'

status=0
./ytfzf -A -IJ -c T >/dev/null 2>&1 || status=$?
check trending-removed "$status" "4"

check ascii-escape "$(printf '%s\n' 'a\x41 \\\x22q\\\x22 \\n \/ \u00e9' | addons/scrapers/yt-music-utils/convert-ascii-escape)" 'aA \"q\" \n / é'

mkdir -p "$XDG_CONFIG_HOME/ytfzf/scrapers"
cp -R addons/scrapers/yt-music addons/scrapers/yt-music-playlist addons/scrapers/yt-music-utils "$XDG_CONFIG_HOME/ytfzf/scrapers/"

results=$(scrape -c yt-music 'daft punk')
check yt-music-request "$(request 1)" "GET search q=daft punk"
check yt-music-ids "$(field 'map(.ID) | join(" ")')" "OLAKalbum cardsong001 song0000001"
check yt-music-album "$(field '.[0] | [.title, .channel, .duration, .thumbs, .action]')" \
	'["An album","Artist A","2001","https://music.test/album","scrape type=yt-music-playlist search=https://music.youtube.com/playlist?list=OLAKalbum"]'
check yt-music-card-song "$(field '.[1] | [.title, .channel, .views, .duration, .url]')" \
	'["Card song","Card Artist","3.4M plays","4:05","https://music.youtube.com/watch?v=cardsong001"]'
check yt-music-song "$(field '.[2] | [.title, .channel, .views, .duration, .thumbs]')" '["Say \"hi\"","Artist A","77M plays","","https://music.test/song"]'

results=$(scrape -c yt-music-playlist 'https://music.youtube.com/playlist?list=OLAKalbum')
check yt-music-playlist-requests "$(tr '\n' ';' <"$CURL_LOG")" "GET playlist;POST youtubei/v1/browse MUSIC2;POST youtubei/v1/browse MUSIC3;"
check yt-music-playlist-ids "$(field 'map(.ID) | join(" ")')" "track000001 track000002 track000003"
check yt-music-album-track "$(field '.[0] | [.title, .channel, .duration, .thumbs]')" '["Track one","Album Artist","5:21","https://music.test/cover"]'
check yt-music-playlist-track "$(field '.[1] | [.channel, .thumbs]')" '["Guest","https://music.test/two"]'
check yt-music-playlist-page-2 "$(field '.[2] | [.title, .channel, .duration, .thumbs]')" '["Track three","Album Artist","2:00","https://music.test/cover"]'

mkdir -p "$XDG_CACHE_HOME/ytfzf"
printf 'a search\n' >"$XDG_CACHE_HOME/ytfzf/search_hist"
printf 'a video\n' >"$XDG_CACHE_HOME/ytfzf/watch_hist"
./ytfzf --history-clear=search >/dev/null 2>&1 || :
check history-clear-search "$(cat "$XDG_CACHE_HOME/ytfzf/search_hist")|$(cat "$XDG_CACHE_HOME/ytfzf/watch_hist")" "|a video"

status=0
./ytfzf --completion=tcsh >/dev/null 2>&1 || status=$?
check completion-unknown-shell "$status" "2"
if command -v bash >/dev/null; then
	# shellcheck disable=SC2016 # bash code
	check completion-bash "$(./ytfzf --completion=bash | bash -c '
		. /dev/stdin
		comp() { COMP_WORDS=("$@"); COMP_CWORD=$(($# - 1)); COMPREPLY=(); _ytfzf 2>/dev/null; printf "%s;" "${COMPREPLY[*]}"; }
		comp ytfzf --sort-by = up; comp ytfzf -T chafa-s; comp ytfzf --thumb-viewer ue; comp ytfzf --pages-s; comp ytfzf --pages =')" \
		"upload_date;chafa-sixel;;--pages-start=;;"
fi
if command -v fish >/dev/null; then
	check completion-fish "$(./ytfzf --completion=fish | fish -c 'source; complete -C "ytfzf --upload-date=we"' | cut -f 1)" "--upload-date=week"
fi
if command -v zsh >/dev/null; then
	check completion-zsh "$(./ytfzf --completion=zsh | zsh -n && echo ok)" "ok"
fi

if [ "$fail" -ne 0 ]; then
	exit 1
fi
printf 'all checks passed\n'
