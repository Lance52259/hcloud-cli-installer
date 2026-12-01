# hcloud-cli-installer

HWCloudCLI 尚未开源，也还没有官方发布仓库。本仓库暂时做两件事：

- 在 `debug/` 中存放当前调试用的 Linux、Windows 与 macOS 安装包
- 预开发一键安装脚本。临时发布版本发到本仓库的 GitHub Releases

`install.sh` 用 `-v` 或 `--version` 选择 Release 标签，下载 Linux 或 macOS 压缩包并安装到 `/usr/local/bin/hcloud`。脚本按 `huaweicloud/huaweicloud-cli` 的发布约定编写，当前组织名和仓库名仍指向本仓库，以后只改 `install.sh` 顶部的这两处。Windows 不运行这个脚本，直接下载 Release 中的 `huaweicloud-cli-windows-amd64.zip`。

## 目录

```text
.
├── .github/
│   └── workflows/
│       └── release-assets.yml
├── install.sh
├── scripts/
│   └── gen-sha256sums.sh
└── debug/
    ├── huaweicloud-cli-linux-amd64.tar.gz
    ├── huaweicloud-cli-linux-arm64.tar.gz
    ├── huaweicloud-cli-windows-amd64.zip
    ├── huaweicloud-cli-darwin-amd64.tar.gz
    └── huaweicloud-cli-darwin-arm64.tar.gz
```

`debug/` 放这些压缩包，文件名不带版本号。包的顶层要包含可执行文件，也可以同时放说明文件。Linux 和 macOS 包的可执行文件是 `hcloud`，Windows 包是 `hcloud.exe`。仓库里不存放版本目录。提交到这里的单个文件需小于 GitHub 约 100MB 的限制。

## GitHub Releases

临时发布版本创建为本仓库的 Release。标签格式为 `vA.B.C`，例如 `v1.2.0`。命令行工具的资产名不带版本号，格式为 `huaweicloud-cli-{os}-{arch}.{ext}`。每个压缩包旁边还有同名的 `.sha256` 文件，例如 `huaweicloud-cli-linux-amd64.tar.gz.sha256`。文件内容是一行 `sha256sum` 结果：`<sha256>  <文件名>`。发布 Release 后，`.github/workflows/release-assets.yml` 按这个文件名上传 `debug/` 中的压缩包和对应的 `.sha256`。

以标签 `v1.2.0` 为例，Release 附件是：

- `huaweicloud-cli-linux-amd64.tar.gz`
- `huaweicloud-cli-linux-amd64.tar.gz.sha256`
- `huaweicloud-cli-linux-arm64.tar.gz`
- `huaweicloud-cli-linux-arm64.tar.gz.sha256`
- `huaweicloud-cli-darwin-amd64.tar.gz`
- `huaweicloud-cli-darwin-amd64.tar.gz.sha256`
- `huaweicloud-cli-darwin-arm64.tar.gz`
- `huaweicloud-cli-darwin-arm64.tar.gz.sha256`
- `huaweicloud-cli-windows-amd64.zip`
- `huaweicloud-cli-windows-amd64.zip.sha256`

`.sha256` 文件不保存在仓库里。workflow 只处理该标签所指向的提交；缺少对应的 `debug/` 压缩包时，相关上传会失败。

本地要对一组压缩包生成同样格式的校验文件时：

```bash
./scripts/gen-sha256sums.sh /path/to/assets
```

## 安装

Linux 和 macOS 用 `install.sh` 安装。目标路径为 `/usr/local/bin/hcloud`，目录不可写时会使用 `sudo`。不带参数时先查询最新 Release 标签，再下载 `huaweicloud-cli-<os>-<arch>.tar.gz`，并用同一 Release 里的 `huaweicloud-cli-<os>-<arch>.tar.gz.sha256` 校验。标签必须是 `vA.B.C`。

```bash
bash install.sh
bash install.sh -v v1.2.0
bash install.sh --version latest
```

从 `master` 上的脚本远程执行：

```bash
# 下载最新版本的 CLI
curl -fsSL https://raw.githubusercontent.com/Lance52259/hcloud-cli-installer/master/install.sh | bash

# 下载指定版本的 CLI
curl -fsSL https://raw.githubusercontent.com/Lance52259/hcloud-cli-installer/master/install.sh | bash -s -- -v v1.2.0
```

| 参数 | 说明 | 默认 |
| --- | --- | --- |
| `-h` | 显示帮助 | |
| `-v`, `--version` | `latest`，或 `vA.B.C` 形式的 Release 标签 | `latest` |

Windows 直接下载 Release 中的 `huaweicloud-cli-windows-amd64.zip`，并用同目录的 `huaweicloud-cli-windows-amd64.zip.sha256` 核对。`install.sh` 在 Windows 上不会安装。

可用环境变量 `HCLOUD_INSTALL_DIR` 改 Linux 和 macOS 的安装位置。下载地址由脚本顶部的 `GITHUB_OWNER` 和 `GITHUB_REPO` 决定。
