#!/bin/bash

# ========================================
# Claude Code Router 启动脚本
# ========================================
# 用途: 清除环境变量冲突，启动使用 claude-code-router 的 Claude Code

echo "🚀 正在启动 Claude Code (使用 claude-code-router)..."
echo ""

# 清除所有可能冲突的环境变量
unset ANTHROPIC_BASE_URL
unset ANTHROPIC_API_KEY
unset ANTHROPIC_AUTH_TOKEN
unset ANTHROPIC_API_URL
unset OPENAI_API_KEY
unset OPENAI_BASE_URL

echo "✅ 已清除冲突的环境变量"

# 加载 claude-code-router 的配置
export ANTHROPIC_AUTH_TOKEN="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"
export ANTHROPIC_API_KEY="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"
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
export ANTHROPIC_DEFAULT_MODEL="google/gemini-2.5-pro"
export ANTHROPIC_MODEL="google/gemini-2.5-pro"

# 禁用 OAuth
export DISABLE_OAUTH=1
export CLAUDE_DISABLE_OAUTH=1
export ANTHROPIC_DISABLE_OAUTH=1

# 设置工作目录
export CLAUDE_WORK_DIR="/home/ai-config-manager"

echo "✅ 已加载 claude-code-router 配置"
echo ""
echo "📋 配置信息："
echo "  🌐 API Base URL: $ANTHROPIC_BASE_URL"
echo "  🤖 默认模型: $ANTHROPIC_DEFAULT_MODEL"
echo "  🔑 API Key: ${ANTHROPIC_API_KEY:0:15}...${ANTHROPIC_API_KEY: -4}"
echo "  📁 工作目录: $CLAUDE_WORK_DIR"
echo ""

# 切换到工作目录
cd "$CLAUDE_WORK_DIR" || exit 1

# 启动 Claude Code
echo "🎯 正在启动 Claude Code..."
echo ""
exec claude
