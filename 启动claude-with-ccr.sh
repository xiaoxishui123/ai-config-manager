#!/bin/bash

# ========================================
# Claude Code with Claude-Code-Router
# ========================================
# 作者: AI 助手
# 创建时间: 2025-11-09
# 用途: 使用 claude-code-router 启动 Claude Code

echo "🚀 正在启动 Claude Code (使用 claude-code-router)..."
echo ""

# 检查 claude-code-router 服务是否运行
if ! curl -s http://127.0.0.1:3456 >/dev/null 2>&1; then
    echo "❌ claude-code-router 服务未运行"
    echo "正在启动服务..."
    bash /home/.claude-code-router/start-fixed.sh start
    sleep 2
fi

# 加载 claude-code-router 配置
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
export ANTHROPIC_API_KEY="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"
export ANTHROPIC_MODEL="moonshotai/Kimi-K2-Instruct"
export ANTHROPIC_DEFAULT_MODEL="moonshotai/Kimi-K2-Instruct"
export ANTHROPIC_AUTH_TOKEN="$ANTHROPIC_API_KEY"

# 显示配置信息
echo "✅ 配置已加载"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🌐 Base URL: $ANTHROPIC_BASE_URL"
echo "🤖 Model: $ANTHROPIC_MODEL"
echo "🔑 API Key: ${ANTHROPIC_API_KEY:0:25}..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 测试连接
echo "🔍 测试 claude-code-router 连接..."
if curl -s http://127.0.0.1:3456 >/dev/null 2>&1; then
    echo "✅ claude-code-router 连接正常"
else
    echo "❌ claude-code-router 连接失败"
    echo "请检查服务是否运行: bash /home/.claude-code-router/start-fixed.sh status"
    exit 1
fi

echo ""
echo "🎉 准备就绪！启动 Claude Code..."
echo ""

# 启动 Claude Code
claude

