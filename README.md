# ytfzf

Search YouTube and play a result from an fzf menu. It is a POSIX shell script. The original ytfzf defaults to a random Invidious instance. This reads `https://m.youtube.com/results` and its `ytInitialData` directly, the same page [pipe-viewer](https://github.com/trizen/pipe-viewer) scrapes, without Perl.

## Dependencies

- `sh`, `awk`, `curl`, `jq`
- [fzf](https://github.com/junegunn/fzf)
- [mpv](https://mpv.io/) to play
- [yt-dlp](https://github.com/yt-dlp/yt-dlp) to download, and for mpv's YouTube hook
- `kitten` from [kitty](https://sw.kovidgoyal.net/kitty/) for the kitty thumbnail preview
- optional thumbnail viewers, the same set as the original ytfzf: `chafa`, `catimg`, `ueberzug` or `ueberzugpp`, `imv`, `mpv` with `socat`, `swayimg`

## Install

The Arch package `ytfzf-ng` conflicts with, provides, and replaces `ytfzf`, and installs the `ytfzf` command:

```sh
makepkg -si
```

Or copy the script yourself:

```sh
install -m 755 ytfzf ~/.local/bin/ytfzf
install -Dm644 docs/man/ytfzf.1 ~/.local/share/man/man1/ytfzf.1
```

The manual is `man ytfzf`.

Shell completion:

```sh
eval "$(ytfzf --completion bash)"
eval "$(ytfzf --completion zsh)"
ytfzf --completion fish | source
```

## Usage

```sh
ytfzf 'lofi hip hop'
ytfzf -m 'talk'                  # audio only
ytfzf -a -n 1 -L 'never gonna'   # print the first watch URL
ytfzf -d --detach 'query'        # download in the background
ytfzf --sort-by upload_date --upload-date week --video-duration short 'news'
ytfzf --pages 2 --features hd,4k 'concert'
```

With no search words, the prompt is `ytfzf>`. Left and right move in the line, alt-backspace deletes the previous word, and up and down recall search history. The menu is multi-select. Enter plays. Keys:

| Key | Action |
| --- | --- |
| alt-m | audio only |
| alt-v | video |
| alt-d | download with yt-dlp |
| alt-e | detach from the terminal |
| alt-l | print the watch URL |
| alt-f | pick a format, then play or download |
| alt-i | show the description, then return to the menu |
| alt-c | show the first page of comments, then return to the menu |
| alt-s | search again |
| alt-t | toggle the thumbnail preview and reopen the menu |
| ctrl-p | append the next page of results |

Inside kitty, thumbnails are on. That preview uses `kitten icat --unicode-placeholder`, placed at the origin of the fzf preview. `-T` selects a thumbnail viewer: `chafa`, `chafa-16`, `chafa-tty`, `chafa-sixel`, `catimg`, `catimg-256`, `ueberzug`, `sixel`, `iterm2`, `sway`, `wayland`, `imv`, `mpv`, `swayimg`, or `swayimg-hyprland`.

`-l` reopens the menu after the player exits. `-L` prints links. `-m` is audio-only. `-n` is how many results `-a` and `-r` take.

Search history is kept in `$XDG_DATA_HOME/ytfzf/search-history`. `-q` picks from it. `-x` deletes it.

Invidious, other sites, extensions, and the external-menu interface are not part of this program. `ytfzf -h` lists the options that are.

## Tests

```sh
sh tests/run.sh
```
