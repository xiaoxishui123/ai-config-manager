#!/bin/bash

# ========================================
# 88Code Claude Code 启动脚本
# ========================================
# 作者: 系统管理员
# 版本: v1.0
# 用途: 一键启动88code.org中转服务的Claude Code

echo "╔═══════════════════════════════════════════════════════╗"
echo "║                                                       ║"
echo "║        🎯 88Code Claude Code 启动脚本                 ║"
echo "║                                                       ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo ""

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# 清除可能冲突的Claude Code Router环境变量
if [ ! -z "$ANTHROPIC_API_KEY" ]; then
    echo "⚠️  检测到 ANTHROPIC_API_KEY（来自Claude Code Router），正在清除..."
    unset ANTHROPIC_API_KEY
    unset OPENROUTER_API_KEY
fi

# 加载环境变量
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

# 验证环境变量（优先使用 ANTHROPIC_API_KEY）
if [ -z "$ANTHROPIC_BASE_URL" ]; then
    echo "❌ 错误: 缺少 ANTHROPIC_BASE_URL"
    exit 1
fi
if [ -z "$ANTHROPIC_API_KEY" ] && [ -z "$ANTHROPIC_AUTH_TOKEN" ]; then
    echo "❌ 错误: 缺少 API Key (ANTHROPIC_API_KEY/ANTHROPIC_AUTH_TOKEN)"
    exit 1
fi
if [ -n "$ANTHROPIC_AUTH_TOKEN" ] && [ -z "$ANTHROPIC_API_KEY" ]; then
    export ANTHROPIC_API_KEY="$ANTHROPIC_AUTH_TOKEN"
fi

echo "🎉 一切准备就绪，正在启动 Claude Code..."
echo "   使用 ANTHROPIC_API_KEY: ${ANTHROPIC_API_KEY:0:25}..."
echo ""
echo "═══════════════════════════════════════════════════════"
echo ""

# 启动 Claude Code
claude

