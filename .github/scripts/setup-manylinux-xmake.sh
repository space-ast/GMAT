#!/usr/bin/env bash
# 在 manylinux 容器内安装 xmake。官方预编译包在旧 glibc 容器里跑不起来，
# 所以从固定版本的源码编译，并将 xmake 本身与依赖包缓存放在同一目录。
set -euo pipefail

xmake_version="${XMAKE_VERSION:-v3.1.2}"
xmake_root="${XMAKE_GLOBALDIR:?XMAKE_GLOBALDIR 必须指向工作区内的缓存目录}"

if [ ! -x "$xmake_root/bin/xmake" ]; then
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' EXIT
  tarball="$tmpdir/xmake.tar.gz"
  echo "从源码安装 xmake $xmake_version 到 $xmake_root"
  curl -fsSL "https://github.com/xmake-io/xmake/releases/download/${xmake_version}/xmake-${xmake_version}.tar.gz" \
    -o "$tarball"
  tar -xzf "$tarball" -C "$tmpdir"
  srcdir="$tmpdir/xmake-${xmake_version#v}"
  (
    cd "$srcdir"
    sh ./configure
    make -j"$(nproc)"
    make install "PREFIX=$xmake_root"
  )
fi

ln -sf "$xmake_root/bin/xmake" /usr/local/bin/xmake
xmake --version | head -n 1
