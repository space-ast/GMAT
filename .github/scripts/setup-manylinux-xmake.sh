#!/usr/bin/env bash
# 在 manylinux 容器内安装 xmake。官方预编译包在旧 glibc 容器里跑不起来，
# 所以从最新的 dev 源码编译，并将 xmake 本身与依赖包缓存放在同一目录。
set -euo pipefail

xmake_ref="${XMAKE_REF:-dev}"
xmake_root="${XMAKE_GLOBALDIR:?XMAKE_GLOBALDIR 必须指向工作区内的缓存目录}"

if [ ! -x "$xmake_root/bin/xmake" ]; then
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' EXIT
  echo "从源码安装 xmake $xmake_ref 到 $xmake_root"
  srcdir="$tmpdir/xmake-src"
  git init -q "$srcdir"
  git -C "$srcdir" remote add origin https://github.com/xmake-io/xmake.git
  git -C "$srcdir" fetch --depth 1 origin "$xmake_ref"
  git -C "$srcdir" checkout -q FETCH_HEAD
  git -C "$srcdir" submodule update --init --recursive
  (
    cd "$srcdir"
    sh ./configure
    make -j"$(nproc)"
    make install "PREFIX=$xmake_root"
  )
fi

ln -sf "$xmake_root/bin/xmake" /usr/local/bin/xmake
xmake --version | head -n 1
