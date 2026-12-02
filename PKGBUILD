# Maintainer: Kovács Alex
pkgname=ytfzf-ng
pkgver=0.2.0
pkgrel=1
pkgdesc='Search YouTube and play a result from an fzf menu'
arch=('any')
url='https://github.com/kalexpw/ytfzf-ng'
license=('MIT')
depends=('curl' 'jq' 'fzf' 'mpv' 'yt-dlp')
optdepends=(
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
source=('ytfzf' 'LICENSE')
sha256sums=(
  'e3e507995b5bd464a4e63ef70c2df576cefd999f8049141c731eb061b6feb8f4'
  '1126322e2cc8d165adc4c792eeb195717de2bcc7b39be1ce77959d78e87ef685'
)

package() {
  install -Dm755 ytfzf "$pkgdir/usr/bin/ytfzf"
  install -Dm644 LICENSE "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}
