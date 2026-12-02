#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
. ./ytfzf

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

check default-sp "$(search_params relevance anytime any video '' 1)" "EgIQAVAU"
check upload-sp "$(search_params upload_date anytime any video '' 1)" "CAISAhABUBQ"
check short-sp "$(search_params relevance anytime short video '' 1)" "EgQQARgEUBQ"
check page2-sp "$(search_params relevance anytime any video '' 2)" "EgIQAUgUUBQ"
check hd-sp "$(search_params relevance anytime any video hd 1)" "EgQQASABUBQ"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
printf '%s\n' "var ytInitialData = '\\x7b\\x22contents\\x22:\\x7b\\x22ok\\x22:true\\x7d\\x7d';" >"$tmp/page.html"
extract_initial "$tmp/page.html" >"$tmp/data.json"
check extract-ok "$(jq -r '.contents.ok' "$tmp/data.json")" "true"

cat >"$tmp/videos.json" <<'EOF'
{"contents":{"section":[
  {"videoWithContextRenderer":{
    "videoId":"dQw4w9WgXcQ",
    "headline":{"runs":[{"text":"Never"}]},
    "shortBylineText":{"runs":[{"text":"Rick"}]},
    "lengthText":{"runs":[{"text":"3:34"}]},
    "shortViewCountText":{"runs":[{"text":"1 view"}]},
    "publishedTimeText":{"runs":[{"text":"17 years ago"}]}
  }},
  {"videoWithContextRenderer":{"videoId":"dQw4w9WgXcQ","headline":{"runs":[{"text":"Second"}]}}},
  {"videoWithContextRenderer":{"videoId":"abcdefghijk","isPlayable":false,"headline":{"runs":[{"text":"Hidden"}]}}},
  {"lockupViewModel":{
    "contentType":"LOCKUP_CONTENT_TYPE_PLAYLIST",
    "contentId":"PLzzzzzzzzz",
    "metadata":{"lockupMetadataViewModel":{"title":{"content":"A list"}}}
  }},
  {"shortsLockupViewModel":{
    "entityId":"shorts-shelf-item-Ay8lynMZ4mE",
    "onTap":{"innertubeCommand":{"reelWatchEndpoint":{"videoId":"Ay8lynMZ4mE"}}},
    "overlayMetadata":{"primaryText":{"content":"A short"},"secondaryText":{"content":"10 views"}}
  }}
]}}
EOF
videos_tsv "$tmp/videos.json" >"$tmp/rows"
check row-count "$(awk 'END{print NR}' "$tmp/rows")" "2"
check first-id "$(awk -F '\t' 'NR==1{print $1}' "$tmp/rows")" "dQw4w9WgXcQ"
check short-id "$(awk -F '\t' 'NR==2{print $1}' "$tmp/rows")" "Ay8lynMZ4mE"
check short-title "$(awk -F '\t' 'NR==2{print $3}' "$tmp/rows")" "A short"

id_from_url 'https://www.youtube.com/watch?v=dQw4w9WgXcQ' >"$tmp/id"
check video-id "$(cat "$tmp/id")" "dQw4w9WgXcQ"

printf '%s\n' 'alpha	https://example.com/a	Alpha	Chan	1:00	10	1 year ago' >"$tmp/menu-src"
menu_lines "$tmp/menu-src" >"$tmp/menu"
check menu-url "$(awk -F '\t' '{print $2}' "$tmp/menu")" "https://example.com/a"

thumbs=0
toggle_thumbs
check thumbs-on "$thumbs" "1"
toggle_thumbs
check thumbs-off "$thumbs" "0"

had_data=0
if [ "${XDG_DATA_HOME+x}" = x ]; then
  had_data=1
  old_data=$XDG_DATA_HOME
fi
XDG_DATA_HOME=$tmp/data
query='never'
append_history
append_history
check hist-once "$(awk 'END { print NR }' "$XDG_DATA_HOME/ytfzf/search-history")" "1"
query='again'
append_history
check hist-last "$(awk 'END { print }' "$XDG_DATA_HOME/ytfzf/search-history")" "again"

check key-prefix "$(youtube_key | awk '{ print substr($0, 1, 10) }')" "AIzaSyAO_F"

cat >"$tmp/desc.json" <<'EOF'
{"expandableVideoDescriptionBodyRenderer":{"attributedDescriptionBodyText":{"content":"Hello there"}}}
EOF
check description "$(description_text "$tmp/desc.json")" "Hello there"

cat >"$tmp/panel.json" <<'EOF'
{"engagementPanelSectionListRenderer":{"panelIdentifier":"engagement-panel-comments-section","content":{"sectionListRenderer":{"contents":[{"itemSectionRenderer":{"contents":[{"continuationItemRenderer":{"continuationEndpoint":{"continuationCommand":{"token":"TOK"}}}}]}}]}}}}
EOF
check comment-token "$(comment_token "$tmp/panel.json")" "TOK"

cat >"$tmp/comment.json" <<'EOF'
{"commentThreadRenderer":{"comment":{"commentRenderer":{"authorText":{"runs":[{"text":"@me"}]},"voteCount":{"runs":[{"text":"3"}]},"publishedTimeText":{"runs":[{"text":"1 day ago"}]},"contentText":{"runs":[{"text":"Hi"},{"text":" there"}]}}}}}
EOF
comments_text "$tmp/comment.json" >"$tmp/comments.txt"
check comment-author "$(awk 'NR==1' "$tmp/comments.txt")" "@me  3  1 day ago"
check comment-body "$(awk 'NR==2' "$tmp/comments.txt")" "Hi there"

if valid_viewer chafa; then got=yes; else got=no; fi
check viewer-chafa "$got" "yes"
if valid_viewer nope; then got=yes; else got=no; fi
check viewer-nope "$got" "no"
ueberzug_lines '/tmp/a.jpg' 2 3 40 20 >"$tmp/uz.json"
check uz-path "$(jq -r 'select(.action=="add") | .path' "$tmp/uz.json")" "/tmp/a.jpg"
check uz-box "$(jq -r 'select(.action=="add") | "\(.x) \(.y) \(.width) \(.height)"' "$tmp/uz.json")" "2 3 40 20"

has() {
  if printf '%s\n' "$2" | grep -q "$3"; then
    printf 'yes'
  else
    printf 'no'
  fi
}
bash_comp=$(print_completion bash)
zsh_comp=$(print_completion zsh)
fish_comp=$(print_completion fish)
check completion-bash "$(has bash "$bash_comp" 'complete -F _ytfzf ytfzf')" "yes"
check completion-zsh "$(has zsh "$zsh_comp" '#compdef ytfzf')" "yes"
check completion-fish "$(has fish "$fish_comp" 'complete -c ytfzf')" "yes"
check completion-viewers "$(has viewers "$bash_comp" 'swayimg-hyprland')" "yes"
if print_completion nope >/dev/null 2>&1; then got=yes; else got=no; fi
check completion-bad "$got" "no"
if [ "$had_data" -eq 1 ]; then
  XDG_DATA_HOME=$old_data
else
  unset XDG_DATA_HOME
fi

if [ "$fail" -ne 0 ]; then
  exit 1
fi
printf 'all checks passed\n'
