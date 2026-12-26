# aur-google-dev-arch

Empaquetado Arch Linux (`PKGBUILD` + `.SRCINFO`) para [`haku-os/aur-google-dev`](https://github.com/haku-os/aur-google-dev).

Instala `/usr/bin/google-dev-setup` y `/usr/bin/rf-android-backup`. Los paquetes de terceros de la suite se declaran en el catálogo global (`optdepends` informativos).

## Pruebas

```bash
makepkg --printsrcinfo > .SRCINFO
bash tests/test-package-install.sh
```
