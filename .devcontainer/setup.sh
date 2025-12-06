#!/bin/bash

# 遇到错误立即停止
set -e

# 定义 Oh-My-Zsh 目录
ZSH_CUSTOM=${ZSH_CUSTOM:-~/.oh-my-zsh/custom}

echo "🌏 当前区域设置: ${REGION:-GLOBAL}"

# --- 0. 定义源地址变量 ---
if [ "$REGION" = "CN" ]; then
    echo "🇨🇳 已切换至中国大陆加速模式..."

    # Git 代理前缀 (这里使用 ghproxy，也可以换成 https://gitclone.com/github.com/)
    # 注意：ghproxy 有时会变，备选方案是 kgithub.com
    GIT_PREFIX="https://gh-proxy.org/"

    # NPM 镜像源 (淘宝源新域名)
    NPM_REGISTRY="https://registry.npmmirror.com"

    # 替换 Ubuntu apt 源 (可选，加速 apt install)
    # 只有当你有 sudo 权限且确实觉得 apt 慢时才取消下面的注释
    # sudo sed -i 's/archive.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list
    # sudo sed -i 's/security.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list
    # sudo apt-get update
else
    echo "🌐 使用国际标准模式..."
    GIT_PREFIX=""
    NPM_REGISTRY="https://registry.npmjs.org"
fi

# --- 1. 安装 Spaceship Prompt ---
echo "🎨 安装 Spaceship 主题..."
if [ ! -d "$ZSH_CUSTOM/themes/spaceship-prompt" ]; then
  # 拼接 URL: GIT_PREFIX + 原地址
  git clone "${GIT_PREFIX}https://github.com/spaceship-prompt/spaceship-prompt.git" "$ZSH_CUSTOM/themes/spaceship-prompt" --depth=1
  ln -s "$ZSH_CUSTOM/themes/spaceship-prompt/spaceship.zsh-theme" "$ZSH_CUSTOM/themes/spaceship.zsh-theme"
fi

# --- 2. 安装 Zsh 插件 ---
echo "🔌 安装 Zsh 插件..."
clone_plugin() {
  local REPO_URL="https://github.com/$1"
  local DEST_DIR="$ZSH_CUSTOM/plugins/$2"

  if [ ! -d "$DEST_DIR" ]; then
    echo "⬇️ Cloning $2 from ${GIT_PREFIX}${REPO_URL}..."
    git clone "${GIT_PREFIX}${REPO_URL}" "$DEST_DIR"
  fi
}

# 使用封装好的函数，自动应用前缀
clone_plugin "zsh-users/zsh-autosuggestions" "zsh-autosuggestions"
clone_plugin "zsh-users/zsh-completions" "zsh-completions"
clone_plugin "agkozak/zsh-z" "zsh-z"
clone_plugin "zsh-users/zsh-syntax-highlighting" "zsh-syntax-highlighting"

# --- 3. 修改 .zshrc (针对已有行的修改) ---
echo "📝 更新 .zshrc 基础配置..."
if ! grep -q "zsh-syntax-highlighting" ~/.zshrc; then
  sed -i 's/plugins=(git)/plugins=(git zsh-autosuggestions zsh-completions zsh-z zsh-syntax-highlighting)/' ~/.zshrc
fi
sed -i 's/^ZSH_THEME=.*/ZSH_THEME="spaceship"/' ~/.zshrc

# --- 4. 配置 PNPM 核心设置 ---
echo "📦 配置 PNPM Registry..."
pnpm config set registry $NPM_REGISTRY --global
pnpm config set store-dir /home/vscode/.local/share/pnpm/store --global

# --- 5. 统一写入 .zshrc (环境变量、主题配置、别名) ---
# 使用 <<'EOF' (单引号) 是关键！
# 这样 $PATH 和 $PNPM_HOME 不会在脚本执行时被展开，而是原样写入文件
echo "📝 写入环境变量和别名..."

if ! grep -q "PNPM_HOME" ~/.zshrc; then
cat <<'EOF' >> ~/.zshrc

# --- PNPM Configuration ---
export PNPM_HOME="/home/vscode/.local/share/pnpm"
export PATH="$PNPM_HOME:$PATH"

# --- Spaceship Theme Config ---
SPACESHIP_DOCKER_SHOW=false
SPACESHIP_DIR_TRUNC_REPO=false
SPACESHIP_ASYNC_SYMBOL=""
# SPACESHIP_TIME_SHOW=false

# --- Custom Aliases ---
alias rm="rm -v"
alias mv="mv -v"
alias cp="cp -v"
alias npm="npm --verbose"
EOF
fi

echo "✅ 开发环境配置完毕！"