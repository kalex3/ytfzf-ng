# Maintainer: Kovács Alex
pkgname=ytfzf-ng
pkgver=0.2.0
pkgrel=3
pkgdesc='Search YouTube and play a result from an fzf menu'
arch=('any')
url='https://github.com/kalex3/ytfzf-ng'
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
# makepkg looks up a local source by its basename, next to this file.
source=('ytfzf' 'LICENSE' 'ytfzf.1')
sha256sums=(
  'e377be591774ac952291d9fdd2ff1f9aa96487f85e5a113a092752a6aaa34852'
  '1126322e2cc8d165adc4c792eeb195717de2bcc7b39be1ce77959d78e87ef685'
  '8818ed72444d360d58f2cc13f6386bd4b1a47b08718f93e1b5b6d35d90382444'
)

package() {
  install -Dm755 ytfzf "$pkgdir/usr/bin/ytfzf"
  install -Dm644 ytfzf.1 "$pkgdir/usr/share/man/man1/ytfzf.1"
  install -Dm644 LICENSE "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}
