#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
  meson \
  ninja \
  gettext \
  glib2-devel \
  git \
  desktop-file-utils \
  gsettings-desktop-schemas \
  gtk4 \
  libadwaita \
  vte4 \
  python \
  python-gobject \
  python-setproctitle \
  python-xapp \
  xapp-symbolic-icons

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Building velocitty from upstream source..."
echo "---------------------------------------------------------------"
git clone https://github.com/xapp-project/velocitty.git ./velocitty && (
  cd ./velocitty

  if [ "${DEVEL_RELEASE-}" = 1 ]; then
    VERSION=$(git describe --tags --always)
  else
    git fetch --tags origin
    TAG=$(git tag --sort=-v:refname | grep -E '^[0-9]+\.[0-9]+' | head -n 1)
    if [ -n "$TAG" ]; then
      git checkout "$TAG"
      VERSION="$TAG"
    else
      VERSION=$(git describe --tags --always)
    fi
  fi
  echo "$VERSION" >~/version

  git apply ../patches/0001-palette-xdg-data-dirs.patch

  meson setup build \
    --prefix=/usr \
    --buildtype=plain

  ninja -C build
  ninja -C build install
  glib-compile-schemas /usr/share/glib-2.0/schemas
)
