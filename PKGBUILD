pkgname=google-dev
pkgver=0.1.0
pkgrel=1
_commit='fd463446a0bc3225d671c1cab3ab0096c020a9b7'
pkgdesc='Idempotent system setup and verified ADB media backup for the Google Dev suite'
arch=('any')
url='https://github.com/haku-os/aur-google-dev'
license=('MIT')
options=('!debug')
depends=('bash' 'android-tools')
optdepends=(
  'jdk21-openjdk: JVM LTS por defecto para Android y Gradle'
  'jdk17-openjdk: JVM secundaria para proyectos legados'
  'kotlin: compilador Kotlin CLI'
  'gradle: build system para proyectos Android'
  'android-udev: reglas udev para dispositivos USB'
  'android-sdk-cmdline-tools-latest: sdkmanager para /opt/android-sdk'
  'android-studio-canary: IDE Android con soporte BYOA'
  'antigravity: orquestador Google Antigravity'
  'antigravity-ide: IDE Google Antigravity'
  'google-cloud-cli: gcloud CLI'
  'firebase-tools-bin: Firebase CLI'
  'google-chrome: navegador para verificación y debugging'
  'acl: ACLs por defecto en rf-android-backup open-perms'
  'python-pip: instalación del SDK Python google-antigravity'
)
source=(
  "${pkgname}-${_commit}.tar.gz::${url}/archive/${_commit}.tar.gz"
)
sha256sums=(
  'f676bd246280766d5be1587970a1cecaf38daa2ea7dde8573f4bd109d7f08d98'
)

package() {
  local source_dir="${srcdir}/aur-${pkgname}-${_commit}"
  make -C "${source_dir}" DESTDIR="${pkgdir}" PREFIX=/usr install
  install -Dm644 "${source_dir}/LICENSE" "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE"
}
