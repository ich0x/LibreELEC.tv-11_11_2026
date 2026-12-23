# SPDX-License-Identifier: GPL-2.0-only
PKG_NAME="xlibre-input-libinput"
# xlibre-xf86-input-libinput-25.0.1
PKG_VERSION="4eb6691efeef4969a05b1d6b77d980943fb9760e"
PKG_SHA256="SKIP"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/X11Libre/xf86-input-libinput"
PKG_URL="https://github.com/X11Libre/xf86-input-libinput.git"
PKG_DEPENDS_TARGET="toolchain libinput xlibre-server"
PKG_LONGDESC="XLibre libinput X11 input driver"
PKG_CONFIGURE_OPTS_TARGET="--prefix=/usr/xlibre \
                           --with-sdkdir=/usr/xlibre/include/xorg \
                           --with-xorg-conf-dir=/usr/xlibre/share/X11/xorg.conf.d"

pre_configure_target() {
  export PKG_CONFIG_PATH="${SYSROOT_PREFIX}/usr/xlibre/lib/pkgconfig:${PKG_CONFIG_PATH}"
  export CFLAGS="${CFLAGS} -I${SYSROOT_PREFIX}/usr/xlibre/include/xorg"
  cd ${PKG_BUILD}
  autoreconf -vif
}
