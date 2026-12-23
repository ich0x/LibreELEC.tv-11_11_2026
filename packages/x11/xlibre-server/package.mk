# SPDX-License-Identifier: GPL-2.0-only
PKG_NAME="xlibre-server"
# Default to 25.2.4; the release workflow overrides this with a second pin.
PKG_VERSION="${XLIBRE_SERVER_COMMIT:-2c8d442e113324e03f849ed8bc466157fe70aac2}"
PKG_SHA256="SKIP"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/ich0x/x11libre-xserver-11_11_26"
PKG_URL="https://github.com/ich0x/x11libre-xserver-11_11_26.git"
PKG_DEPENDS_TARGET="toolchain pixman libepoxy libxkbfile libXfont2 libpciaccess libdrm mesa xorgproto"
PKG_LONGDESC="XLibre X11 display server installed to /usr/xlibre"

PKG_MESON_OPTS_TARGET="--prefix=/usr/xlibre \
                       -Dxorg=true \
                       -Dxwayland=false \
                       -Dxnest=false \
                       -Dxvfb=false \
                       -Dudev=true \
                       -Dsystemd_logind=true \
                       -Dsuid_wrapper=true \
                       -Dxcsecurity=true \
                       -Ddri2=true \
                       -Ddri3=true \
                       -Dglamor=true \
                       -Dlegacy_nvidia_padding=true \
                       -Dlegacy_nvidia_340x=true \
                       -Dmodesetting=true \
                       -Dnamespace=true \
                       -Dagp=true \
                       -Dxf86_input_inputtest \
                       -Dxf86_input_null"