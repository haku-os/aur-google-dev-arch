#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PKGBUILD_PATH="$PACKAGE_DIR/PKGBUILD"

fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }
pass() { printf 'PASS: %s\n' "$1"; }

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

build_package() {
  [[ -f "$PKGBUILD_PATH" ]] || fail "falta PKGBUILD en $PACKAGE_DIR"
  cp -a "$PACKAGE_DIR/." "$tmp_dir/build"
  (
    cd "$tmp_dir/build"
    rm -rf src pkg ./*.pkg.tar.*
    makepkg --nodeps --noconfirm >/dev/null
  )
  local pkgs=()
  shopt -s nullglob
  pkgs=("$tmp_dir/build"/google-dev-*.pkg.tar.*)
  shopt -u nullglob
  [[ ${#pkgs[@]} -ge 1 ]] || fail "makepkg no produjo ningún paquete google-dev-*.pkg.tar.*"
  printf '%s\n' "${pkgs[0]}"
}

assert_tar_entry() {
  local tar_listing="$1" expected_perm="$2" expected_owner="$3" expected_path="$4"
  local line perm owner
  line="$(awk -v p="$expected_path" '$NF == p {print; exit}' "$tar_listing")"
  [[ -n "$line" ]] || fail "falta en el paquete: $expected_path"
  perm="$(awk '{print $1}' <<<"$line")"
  owner="$(awk '{print $3 "/" $4}' <<<"$line")"
  [[ "$perm" == "$expected_perm" ]] || fail "$expected_path: modo esperado $expected_perm, actual $perm"
  [[ "$owner" == "$expected_owner" ]] || fail "$expected_path: dueño esperado $expected_owner, actual $owner"
}

main() {
  local pkg_file tar_listing pkg_root
  pkg_file="$(build_package)"
  tar_listing="$tmp_dir/tar.list"
  pkg_root="$tmp_dir/root"
  mkdir -p "$pkg_root"

  bsdtar -tvf "$pkg_file" >"$tar_listing"
  bsdtar -xf "$pkg_file" -C "$pkg_root"

  assert_tar_entry "$tar_listing" "-rwxr-xr-x" "root/root" "usr/bin/google-dev-setup"
  assert_tar_entry "$tar_listing" "-rwxr-xr-x" "root/root" "usr/bin/rf-android-backup"
  assert_tar_entry "$tar_listing" "-rw-r--r--" "root/root" "usr/share/licenses/google-dev/LICENSE"

  bash -n "$pkg_root/usr/bin/google-dev-setup" || fail "google-dev-setup falló bash -n"
  bash -n "$pkg_root/usr/bin/rf-android-backup" || fail "rf-android-backup falló bash -n"
  pass "binarios y licencia instalados con permisos correctos"

  if grep -Eq '^[^ ]+ [^ ]+ .* (etc/skel/|z-drive/|opt/android-sdk/)' "$tar_listing"; then
    fail "el paquete no debe tocar /etc/skel, /z-drive ni /opt/android-sdk"
  fi
  pass "no toca /etc/skel, /z-drive ni /opt/android-sdk"

  [[ -f "$PACKAGE_DIR/.SRCINFO" ]] || fail "falta .SRCINFO"
  diff -u "$PACKAGE_DIR/.SRCINFO" <(cd "$PACKAGE_DIR" && makepkg --printsrcinfo) ||
    fail ".SRCINFO está desincronizado respecto a PKGBUILD"
  pass ".SRCINFO sincronizado con PKGBUILD"
}

main "$@"
