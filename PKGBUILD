# Maintainer: Kovács Alex
pkgname=ytfzf-ng
pkgver=0.3.0
pkgrel=1
pkgdesc='Search YouTube and play a result from an fzf menu, without Invidious'
arch=('any')
url='https://github.com/kalex3/ytfzf-ng'
license=('GPL-3.0-only')
depends=('curl' 'jq' 'fzf' 'mpv' 'yt-dlp')
optdepends=(
  'dmenu: search prompts and results via dmenu'
  'kitty: thumbnail preview'
  'chafa: character thumbnail preview'
  'catimg: thumbnail preview'
  'ueberzugpp: thumbnail preview'
  'ueberzug: X11 thumbnail preview'
  'imv: thumbnail preview'
  'socat: mpv thumbnail preview'
  'swayimg: thumbnail preview'
)
provides=('ytfzf')
conflicts=('ytfzf')
replaces=('ytfzf')

# Builds the working tree this file is in; copied so make does not touch it.
prepare() {
  cp -r "$startdir"/{ytfzf,Makefile,LICENSE,docs,addons,tests} "$srcdir/"
}

check() {
  cd "$srcdir"
  sh tests/run.sh
}

package() {
  cd "$srcdir"
  make PREFIX=/usr DESTDIR="$pkgdir" LICENSEDIR="/usr/share/licenses/$pkgname" install doc addons
}
