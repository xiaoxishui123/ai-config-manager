#!/bin/bash

# ========================================
# 88Code Claude Code 清洁启动脚本
# ========================================
# 用途: 清除所有环境变量后重新启动，避免冲突

echo "╔═══════════════════════════════════════════════════════╗"
echo "║                                                       ║"
echo "║     🧹 88Code Claude Code 清洁启动脚本               ║"
echo "║                                                       ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo ""

# 清除所有可能冲突的环境变量
echo "🧹 正在清除可能冲突的环境变量..."
unset ANTHROPIC_API_KEY
unset ANTHROPIC_BASE_URL
unset ANTHROPIC_AUTH_TOKEN
unset OPENROUTER_API_KEY
unset CCR_CONFIG_PATH

echo "✅ 环境变量已清除"
echo ""

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# 加载88Code专用环境变量
if [ -f "$SCRIPT_DIR/env.sh" ]; then
    source "$SCRIPT_DIR/env.sh"
else
    echo "❌ 错误: 找不到环境配置文件 env.sh"
    exit 1
fi

# 检查 Claude Code 是否已安装
if ! command -v claude &> /dev/null; then
    echo "❌ 错误: Claude Code 未安装"
    echo ""
    echo "请先安装 Claude Code:"
    echo "  sudo npm install -g @anthropic-ai/claude-code"
    exit 1
fi

# 显示版本信息
echo "📦 Claude Code 版本: $(claude --version)"
echo ""

# 验证环境变量
if [ -z "$ANTHROPIC_BASE_URL" ] || [ -z "$ANTHROPIC_AUTH_TOKEN" ]; then
    echo "❌ 错误: 环境变量未正确设置"
    exit 1
fi

# 显示当前使用的环境变量
echo "🔍 当前环境变量状态:"
echo "  ANTHROPIC_API_KEY: ${ANTHROPIC_API_KEY:-未设置} ✅"
echo "  ANTHROPIC_BASE_URL: $ANTHROPIC_BASE_URL ✅"
echo "  ANTHROPIC_AUTH_TOKEN: ${ANTHROPIC_AUTH_TOKEN:0:25}... ✅"
echo ""

echo "🎉 一切准备就绪，正在启动 Claude Code..."
echo ""
echo "═══════════════════════════════════════════════════════"
echo ""

# 启动 Claude Code
claude





