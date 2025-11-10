#!/bin/bash
# ========================================
# AgentRouter 环境变量清除脚本
# ========================================
# 说明：此脚本用于清除 AgentRouter 的环境变量配置
# 使用方法：source /home/agentrouter-config/clear-env.sh
# 使用场景：当您需要使用其他中转代理时，运行此脚本清除 AgentRouter 配置
# ========================================

# 清除 AgentRouter 环境变量
unset ANTHROPIC_BASE_URL
unset ANTHROPIC_AUTH_TOKEN
unset ANTHROPIC_API_KEY

# 显示清除信息
echo "🧹 AgentRouter 环境变量已清除"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ ANTHROPIC_BASE_URL: 已清除"
echo "✅ ANTHROPIC_AUTH_TOKEN: 已清除"
echo "✅ ANTHROPIC_API_KEY: 已清除"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "💡 环境已恢复，可以使用其他中转代理配置了"
echo ""

