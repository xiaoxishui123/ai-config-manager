#!/bin/bash
# Claude Code 强制使用自定义配置启动脚本
# 用途：在Cursor终端中强制使用claude-code-router等自定义代理

echo "🚀 强制使用自定义配置启动 Claude Code..."
echo ""

# 读取当前配置文件
if [ -f ~/.claude/settings.json ]; then
    API_KEY=$(grep -o '"ANTHROPIC_API_KEY"[[:space:]]*:[[:space:]]*"[^"]*"' ~/.claude/settings.json | cut -d'"' -f4)
    BASE_URL=$(grep -o '"ANTHROPIC_BASE_URL"[[:space:]]*:[[:space:]]*"[^"]*"' ~/.claude/settings.json | cut -d'"' -f4)
    
    if [ -z "$API_KEY" ]; then
        API_KEY=$(grep -o '"ANTHROPIC_AUTH_TOKEN"[[:space:]]*:[[:space:]]*"[^"]*"' ~/.claude/settings.json | cut -d'"' -f4)
    fi
    
    echo "📋 从配置文件读取："
    echo "   API Key: ${API_KEY:0:20}..."
    echo "   Base URL: $BASE_URL"
    echo ""
else
    echo "❌ 错误：找不到配置文件 ~/.claude/settings.json"
    exit 1
fi

# 强制设置环境变量（覆盖任何已存在的值）
export ANTHROPIC_API_KEY="$API_KEY"
export ANTHROPIC_BASE_URL="$BASE_URL"

# 尝试禁用OAuth（可能的环境变量）
export DISABLE_OAUTH=1
export CLAUDE_DISABLE_OAUTH=1
export ANTHROPIC_DISABLE_OAUTH=1
export CLAUDE_USE_ENV_VARS=1

echo "✅ 环境变量已设置"
echo "   ANTHROPIC_BASE_URL = $ANTHROPIC_BASE_URL"
echo ""

# 显示提示
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  验证方法："
echo "  在 Claude Code 中问：你是由哪个公司开发的？"
echo ""
if [[ "$BASE_URL" == *"127.0.0.1:3456"* ]]; then
    echo "  预期回答：月之暗面 / Moonshot AI"
elif [[ "$BASE_URL" == *"88code"* ]]; then
    echo "  预期回答：Anthropic (通过88code代理)"
else
    echo "  预期回答：取决于你的代理配置"
fi
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 启动 Claude Code
exec claude "$@"


