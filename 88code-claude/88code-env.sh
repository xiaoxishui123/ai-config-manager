#!/bin/bash

# ========================================
# 88Code Claude Code 环境变量配置
# ========================================
# 作者: AI 助手
# 创建时间: 2025-10-25
# 用途: 配置 88Code 中转服务的环境变量

# 88Code API 配置
export ANTHROPIC_BASE_URL="https://www.88code.org/api"
export ANTHROPIC_AUTH_TOKEN="88_9b2a42358f375f050f368cad147e8b3bda0cecbcdef12a9767c74f77558123e8"

# 显示配置信息
echo "✅ 88Code Claude Code 环境变量已加载"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🌐 Base URL: $ANTHROPIC_BASE_URL"
echo "🔑 API Token: ${ANTHROPIC_AUTH_TOKEN:0:25}..."
echo "📦 Claude Code 版本: $(claude --version 2>/dev/null || echo '未安装')"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "💡 提示: 现在可以运行 'claude' 命令启动 Claude Code"
echo ""

