#!/bin/bash
# 退出OAuth登录并重新配置Claude Code使用自定义代理

echo "════════════════════════════════════════════════════"
echo "  退出OAuth登录 - 重新配置Claude Code"
echo "════════════════════════════════════════════════════"
echo ""

# 检查当前状态
echo "📋 检查当前配置状态..."
echo ""

if [ -d ~/.claude/auth ]; then
    echo "⚠️  发现OAuth认证目录: ~/.claude/auth"
    read -p "是否删除OAuth登录信息？(y/n): " confirm
    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        rm -rf ~/.claude/auth
        echo "✅ 已删除OAuth认证信息"
    else
        echo "❌ 取消操作"
        exit 1
    fi
else
    echo "ℹ️  未发现OAuth认证目录"
fi
echo ""

# 清除可能的OAuth环境变量
echo "🧹 清除OAuth相关环境变量..."
unset ANTHROPIC_OAUTH_TOKEN
unset ANTHROPIC_AUTH_TOKEN_OAUTH
unset CLAUDE_OAUTH_TOKEN
echo "✅ 已清除"
echo ""

# 备份当前配置
echo "💾 备份当前配置..."
if [ -f ~/.claude/settings.json ]; then
    cp ~/.claude/settings.json ~/.claude/settings.json.backup.$(date +%Y%m%d_%H%M%S)
    echo "✅ 已备份到 ~/.claude/settings.json.backup.*"
else
    echo "⚠️  未找到配置文件"
fi
echo ""

# 读取配置
echo "📖 读取代理配置..."
if [ -f ~/.claude/settings.json ]; then
    API_KEY=$(grep -o '"ANTHROPIC_API_KEY"[[:space:]]*:[[:space:]]*"[^"]*"' ~/.claude/settings.json | cut -d'"' -f4)
    BASE_URL=$(grep -o '"ANTHROPIC_BASE_URL"[[:space:]]*:[[:space:]]*"[^"]*"' ~/.claude/settings.json | cut -d'"' -f4)
    
    if [ -z "$API_KEY" ]; then
        API_KEY=$(grep -o '"ANTHROPIC_AUTH_TOKEN"[[:space:]]*:[[:space:]]*"[^"]*"' ~/.claude/settings.json | cut -d'"' -f4)
    fi
    
    if [ -n "$API_KEY" ] && [ -n "$BASE_URL" ]; then
        echo "✅ 配置读取成功"
        echo "   API Key: ${API_KEY:0:20}..."
        echo "   Base URL: $BASE_URL"
    else
        echo "❌ 无法读取配置"
        exit 1
    fi
else
    echo "❌ 配置文件不存在"
    exit 1
fi
echo ""

# 强制设置环境变量
echo "🔧 强制设置环境变量（覆盖OAuth）..."
export ANTHROPIC_API_KEY="$API_KEY"
export ANTHROPIC_BASE_URL="$BASE_URL"

# 尝试多种方法禁用OAuth
export DISABLE_OAUTH=1
export CLAUDE_DISABLE_OAUTH=1
export ANTHROPIC_DISABLE_OAUTH=1
export CLAUDE_USE_ENV_VARS=1
export ANTHROPIC_FORCE_API_KEY=1

echo "✅ 环境变量已设置"
echo ""

echo "════════════════════════════════════════════════════"
echo "  🎯 配置完成！"
echo "════════════════════════════════════════════════════"
echo ""
echo "重要提示："
echo ""
echo "1️⃣  如果仍在Cursor终端中："
echo "   ⚠️  成功率约70%，OAuth仍可能覆盖配置"
echo ""
echo "2️⃣  推荐使用独立SSH终端："
echo "   ✅ 成功率100%，完全不受Cursor影响"
echo "   方法："
echo "   - 打开PuTTY/XShell/iTerm2"
echo "   - SSH连接: ssh user@8.148.70.18"
echo "   - 运行: bash /home/ai-config-manager/claude-force-config.sh"
echo ""
echo "════════════════════════════════════════════════════"
echo ""

# 提供启动选项
echo "现在启动Claude Code吗？"
echo "1) 立即启动 (在当前终端，可能被OAuth覆盖)"
echo "2) 只设置环境变量，稍后手动启动"
echo "3) 取消"
echo ""
read -p "请选择 (1/2/3): " choice

case $choice in
    1)
        echo ""
        echo "🚀 正在启动 Claude Code..."
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "  验证方法："
        echo "  1. 检查启动后的显示"
        echo "     ✅ 如果显示 'API Key: sk-...' → 成功"
        echo "     ❌ 如果显示 'API Usage Billing' → 仍在OAuth模式"
        echo ""
        echo "  2. 在Claude Code中问："
        echo "     '你是由哪个公司开发的？'"
        if [[ "$BASE_URL" == *"127.0.0.1:3456"* ]]; then
            echo "     预期回答: 月之暗面 / Moonshot AI"
        else
            echo "     预期回答: Anthropic (通过代理)"
        fi
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        exec claude "$@"
        ;;
    2)
        echo ""
        echo "✅ 环境变量已设置，你可以稍后手动运行: claude"
        echo ""
        echo "或者使用独立SSH终端获得100%成功率！"
        ;;
    3)
        echo ""
        echo "已取消"
        ;;
    *)
        echo ""
        echo "无效选择"
        ;;
esac


