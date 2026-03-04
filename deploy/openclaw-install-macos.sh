#!/usr/bin/env bash
set -euo pipefail

# OpenClaw one-click installer for macOS beginners.
# Usage:
#   bash openclaw-install-macos.sh
#   bash openclaw-install-macos.sh --dry-run
#   bash openclaw-install-macos.sh --method git --no-onboard

METHOD="npm"
VERSION="latest"
NO_ONBOARD=0
DRY_RUN=0

print_help() {
  cat <<'USAGE'
OpenClaw macOS 一键安装脚本

Options:
  --method <npm|git>   安装方式，默认 npm
  --version <tag>      版本标签，默认 latest（可选 beta/dev）
  --no-onboard         跳过首次引导
  --dry-run            干运行（不实际安装）
  -h, --help           显示帮助
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --method)
      METHOD="${2:-}"
      shift 2
      ;;
    --version)
      VERSION="${2:-}"
      shift 2
      ;;
    --no-onboard)
      NO_ONBOARD=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      print_help
      exit 0
      ;;
    *)
      echo "[ERROR] 未知参数: $1"
      print_help
      exit 1
      ;;
  esac
done

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "[ERROR] 此脚本仅用于 macOS。"
  exit 1
fi

if [[ "$METHOD" != "npm" && "$METHOD" != "git" ]]; then
  echo "[ERROR] --method 仅支持 npm 或 git。"
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "[ERROR] 缺少 curl，请先安装。"
  exit 1
fi

if ! curl -fsSLI https://openclaw.ai/install.sh >/dev/null; then
  echo "[ERROR] 无法访问 https://openclaw.ai/install.sh，请检查网络。"
  exit 1
fi

echo "[INFO] 开始安装 OpenClaw (method=${METHOD}, version=${VERSION})"

args=("--install-method" "$METHOD" "--version" "$VERSION")
if [[ "$NO_ONBOARD" -eq 1 ]]; then
  args+=("--no-onboard")
fi
if [[ "$DRY_RUN" -eq 1 ]]; then
  args+=("--dry-run")
fi

curl -fsSL --proto '=https' --tlsv1.2 https://openclaw.ai/install.sh | bash -s -- "${args[@]}"

echo "[INFO] 安装流程结束。"
if command -v openclaw >/dev/null 2>&1; then
  echo "[OK] openclaw 已可用: $(openclaw --version 2>/dev/null || echo '版本读取失败，但命令存在')"
  echo "[NEXT] 建议执行:"
  echo "  openclaw onboard --install-daemon"
  echo "  openclaw gateway status"
  echo "  openclaw dashboard"
else
  echo "[WARN] 当前终端未识别 openclaw，请重开终端后重试。"
fi
