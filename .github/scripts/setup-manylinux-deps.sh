#!/usr/bin/env bash
# 在 manylinux 容器内安装编译 GMAT 所需的系统开发库。
set -euo pipefail

if [ "${1:-}" = "diagnostics" ]; then
  echo "=== 编译器 ==="
  which -a gcc g++ ld ar ranlib 2>/dev/null || true
  gcc --version | head -n 1
  echo "=== glibc 版本 ==="
  getconf GNU_LIBC_VERSION || true
  echo "=== CPU 基线 ==="
  echo | gcc -S -x c -o /dev/null -v - 2>&1 | grep -o 'march=[^ ]*' || true
  echo "=== 关键环境变量 ==="
  env | grep -E '^(PATH|LD_LIBRARY_PATH|LIBRARY_PATH|CPATH)=' || true
  echo "=== 工具链自带的 libstdc++ 版本上限 ==="
  readelf --version-info "$(gcc -print-file-name=libstdc++.so)" 2>/dev/null \
    | grep -oE 'GLIBCXX_[0-9.]+' | sort -V | tail -n 1 || true
fi

# 容器镜像很干净: wxWidgets 构建要用的 GTK3 与 X11/字体/GL 开发库，
# 以及 xmake 下载依赖和打包要用的 zip, 都得自己装。
# manylinux2014 是 CentOS 7（yum），其他 manylinux 镜像使用 dnf；
# 仓库里没有 graphene-devel, 交给 xmake 从源码构建。
packages=(
  ca-certificates zip unzip xz bzip2 tar which git curl wget patch
  gcc gcc-c++ binutils make
  autoconf automake libtool m4 gettext ninja-build
  ncurses-devel readline-devel
  mesa-libGL-devel mesa-libGLU-devel
  libX11-devel libXext-devel libXrender-devel libXrandr-devel libXfixes-devel
  libXi-devel libXcursor-devel libXinerama-devel libXcomposite-devel
  libXdamage-devel libXScrnSaver-devel libXtst-devel libXt-devel
  libxcb-devel libxkbcommon-devel libxkbcommon-x11-devel
  fontconfig-devel freetype-devel libXft-devel libpng-devel
  libjpeg-turbo-devel libtiff-devel zlib-devel expat-devel
  glib2-devel dbus-devel alsa-lib-devel libSM-devel libICE-devel
  gtk3-devel pango-devel cairo-devel gdk-pixbuf2-devel
  libepoxy-devel at-spi2-core-devel at-spi2-atk-devel libxml2-devel
  shared-mime-info
)

if command -v dnf >/dev/null 2>&1; then
  packages+=(pkgconf-pkg-config)
  dnf install -y --setopt=install_weak_deps=False "${packages[@]}"
else
  packages+=(pkgconfig)
  yum install -y "${packages[@]}"
fi

# xmake-repo 按包名探测系统库，而 manylinux 镜像上这两个包的 pkg-config
# 模块名和包名对不上。找不到系统包时 xmake 会从源码编译新版，其中
# at-spi2-core 2.53.90 要求 glib >= 2.67.4，但 CentOS 7 / AlmaLinux 8 自带 glib 2.56，
# 会直接配置失败。补两个只做转发的 .pc，让 xmake 复用系统包。
pcdir="$(pkg-config --variable pc_path pkg-config 2>/dev/null | cut -d: -f1)"
if [ -z "$pcdir" ] || [ ! -d "$pcdir" ]; then
  pcdir=/usr/lib64/pkgconfig
fi
cat > "$pcdir/at-spi2-core.pc" <<EOF
Name: at-spi2-core
Description: manylinux system at-spi2-core (for xmake package detection)
Version: $(pkg-config --modversion atspi-2)
Requires: atspi-2 atk-bridge-2.0
EOF
cat > "$pcdir/gdk-pixbuf.pc" <<EOF
Name: gdk-pixbuf
Description: manylinux system gdk-pixbuf (for xmake package detection)
Version: $(pkg-config --modversion gdk-pixbuf-2.0)
Requires: gdk-pixbuf-2.0
EOF
pkg-config --modversion at-spi2-core
pkg-config --modversion gdk-pixbuf
