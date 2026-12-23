# SPDX-License-Identifier: GPL-2.0-only
PKG_NAME="xlibre-video-nouveau"
# xlibre-xf86-video-nouveau-25.0.0
PKG_VERSION="05af7c08c505d405feefeeb297372bb76958e78b"
PKG_SHA256="SKIP"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/X11Libre/xf86-video-nouveau"
PKG_URL="https://github.com/X11Libre/xf86-video-nouveau.git"
PKG_DEPENDS_TARGET="toolchain libdrm mesa xlibre-server"
PKG_LONGDESC="XLibre Nouveau open-source NVIDIA X11 video driver"
PKG_CONFIGURE_OPTS_TARGET="--prefix=/usr/xlibre"

pre_configure_target() {
  export PKG_CONFIG_PATH="${SYSROOT_PREFIX}/usr/xlibre/lib/pkgconfig:${PKG_CONFIG_PATH}"
  export CFLAGS="${CFLAGS} -I${SYSROOT_PREFIX}/usr/xlibre/include/xorg"
  cd ${PKG_BUILD}
  autoreconf -vif
}
