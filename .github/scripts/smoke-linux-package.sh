#!/usr/bin/env bash
# 对打包出的 Linux 产物做最小冒烟：解压后在 bin/ 下直接启动 GmatConsole，
# 覆盖同包库加载、RPATH、内置数据和 SPAD 文件读取。
# 该示例不依赖 xmake 当前没有构建的 OpenFramesInterface 等插件。
set -euo pipefail

assets_dir="${1:-assets}"
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

unzip -q "${assets_dir}"/*.zip -d "$tmpdir"
cd "$tmpdir/bin"
./GmatConsole --run ../samples/Ex_HighFidelitySRP.script
