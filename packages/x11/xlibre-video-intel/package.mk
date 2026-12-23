# SPDX-License-Identifier: GPL-2.0-only
PKG_NAME="xlibre-video-intel"
# xlibre-xf86-video-intel-25.0.2
PKG_VERSION="931b1d931899531c964996de83c64c529bf48a2f"
PKG_SHA256="SKIP"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/X11Libre/xf86-video-intel"
PKG_URL="https://github.com/X11Libre/xf86-video-intel.git"
PKG_DEPENDS_TARGET="toolchain libdrm mesa pixman xlibre-server"
PKG_LONGDESC="XLibre Intel X11 video driver"
PKG_CONFIGURE_OPTS_TARGET="--prefix=/usr/xlibre \
                           --enable-kms-only \
                           --enable-uxa \
                           --enable-sna \
                           --with-default-accel=sna"

pre_configure_target() {
  export PKG_CONFIG_PATH="${SYSROOT_PREFIX}/usr/xlibre/lib/pkgconfig:${PKG_CONFIG_PATH}"
  export CFLAGS="${CFLAGS} -I${SYSROOT_PREFIX}/usr/xlibre/include/xorg"
  cd ${PKG_BUILD}
  autoreconf -vif
}
