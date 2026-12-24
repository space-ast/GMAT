#!/usr/bin/env bash
# 校验发布包内所有 ELF 的最高 GLIBC 符号版本不超过指定的 manylinux 基线。
set -euo pipefail

root="${1%/}"
max_allowed="${2:-2.17}"

if [ ! -d "$root" ]; then
  echo "::error::产物目录不存在: $root" >&2
  exit 1
fi

occurrences="$(mktemp)"
trap 'rm -f "$occurrences"' EXIT
elf_count=0

while IFS= read -r -d '' file; do
  magic="$(od -An -tx1 -N4 "$file" | tr -d '[:space:]')"
  if [ "$magic" != "7f454c46" ]; then
    continue
  fi

  elf_count=$((elf_count + 1))
  info="$(readelf --version-info "$file" 2>/dev/null || true)"
  for family in GLIBC GLIBCXX CXXABI; do
    file_max="$(printf '%s\n' "$info" \
      | grep -oE "${family}_[0-9]+(\.[0-9]+)+" \
      | sed "s/^${family}_//" \
      | sort -Vu \
      | tail -n 1 || true)"
    if [ -n "$file_max" ]; then
      printf '%s\t%s\n' "${family}_${file_max}" "${file#$root/}" >> "$occurrences"
    fi
  done
done < <(find "$root" -type f -print0)

echo "共扫描 $elf_count 个 ELF 文件："
for family in GLIBC GLIBCXX CXXABI; do
  prefix="${family}_"
  max_value="$(awk -F '\t' -v prefix="$prefix" 'index($1, prefix) == 1 { print substr($1, length(prefix) + 1) }' "$occurrences" \
    | sort -Vu \
    | tail -n 1)"
  if [ -z "$max_value" ]; then
    echo "  $family: 未发现"
    continue
  fi

  count="$(awk -F '\t' -v target="${prefix}${max_value}" '$1 == target { n++ } END { print n + 0 }' "$occurrences")"
  echo "  $family 最高: ${prefix}${max_value}（$count 个 ELF）"
  awk -F '\t' -v target="${prefix}${max_value}" '$1 == target { print "    " $2 }' "$occurrences" | head -n 5
  if [ "$family" = "GLIBC" ]; then
    glibc_max="$max_value"
  fi
done

if [ -z "${glibc_max:-}" ]; then
  echo "::error::没有从产物中找到 GLIBC 版本需求"
  exit 1
fi

highest="$(printf '%s\n%s\n' "$glibc_max" "$max_allowed" | sort -V | tail -n 1)"
if [ "$highest" != "$max_allowed" ]; then
  echo "::error::GLIBC 基线超标：最高需要 GLIBC_${glibc_max}，允许的上限是 GLIBC_${max_allowed}" >&2
  exit 1
fi

echo "GLIBC 基线检查通过：GLIBC_${glibc_max} <= GLIBC_${max_allowed}"
