#!/usr/bin/env bash
# 把 debug 中的 Windows x64 压缩包写入安装器。
# 用法：HCLOUD_RELEASE_TAG=v1.2.0 bash installer/windows/build.sh
# 发布标签是 vA.B.C。安装器文件名使用去掉 v 的版本号。
set -euo pipefail

raw=${HCLOUD_RELEASE_TAG:-}
if [[ "$raw" =~ ^v([0-9]+\.[0-9]+\.[0-9]+)$ ]]; then
  tag="${BASH_REMATCH[1]}"
elif [[ "$raw" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  tag=$raw
else
  printf '需要有效的 HCLOUD_RELEASE_TAG，例如 v1.2.0。\n' >&2
  exit 1
fi

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
source="$repo/debug/huaweicloud-cli-windows-amd64.zip"
if [[ ! -f "$source" ]]; then
  printf '缺少 %s\n' "$source" >&2
  exit 1
fi

hash=$(sha256sum "$source" | awk '{print $1}')
mkdir -p "$here/payload"
cp "$source" "$here/payload/huaweicloud-cli-windows-amd64.zip"

(
  cd "$here"
  CGO_ENABLED=0 GOOS=windows GOARCH=amd64 go build \
    -ldflags "-H windowsgui -s -w -X main.releaseTag=${tag} -X main.payloadSHA256=${hash}" \
    -o "hcloudSetup-windows-x64-${tag}.exe" .
)

printf '已生成 %s\n' "$here/hcloudSetup-windows-x64-${tag}.exe"
