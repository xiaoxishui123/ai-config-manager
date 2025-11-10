#!/bin/bash
# ========================================
# AgentRouter 配置测试脚本
# ========================================
# 说明：此脚本用于测试 AgentRouter 配置是否正确
# 使用方法：bash /home/agentrouter-config/test-config.sh
# ========================================

echo "🔍 正在测试 AgentRouter 配置..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 加载配置
source /home/agentrouter-config/setup-env.sh

echo ""
echo "📊 配置验证结果："
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 检查环境变量
if [ -n "$ANTHROPIC_BASE_URL" ]; then
    echo "✅ ANTHROPIC_BASE_URL: 已配置"
else
    echo "❌ ANTHROPIC_BASE_URL: 未配置"
fi

if [ -n "$ANTHROPIC_AUTH_TOKEN" ]; then
    echo "✅ ANTHROPIC_AUTH_TOKEN: 已配置"
else
    echo "❌ ANTHROPIC_AUTH_TOKEN: 未配置"
fi

if [ -n "$ANTHROPIC_API_KEY" ]; then
    echo "✅ ANTHROPIC_API_KEY: 已配置"
else
    echo "❌ ANTHROPIC_API_KEY: 未配置"
fi

# 检查 Claude Code
echo ""
echo "🔍 检查 Claude Code 安装："
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if command -v claude &> /dev/null; then
    CLAUDE_VERSION=$(claude --version 2>&1)
    echo "✅ Claude Code 已安装: $CLAUDE_VERSION"
else
    echo "❌ Claude Code 未安装"
    echo "💡 请运行以下命令安装："
    echo "   npm install -g @anthropic-ai/claude-code"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎉 测试完成！"
echo ""
echo "📝 下一步操作："
echo "1. 进入您的项目目录: cd /path/to/your/project"
echo "2. 启动 Claude Code: claude"
echo ""
echo "💡 提示：如需清除配置，运行："
echo "   source /home/agentrouter-config/clear-env.sh"
echo ""

