#!/bin/bash
# ========================================
# AgentRouter 环境变量配置脚本
# ========================================
# 说明：此脚本用于配置 AgentRouter 的环境变量
# 使用方法：source /home/agentrouter-config/setup-env.sh
# 创建日期：2025-11-05
# ========================================

# AgentRouter API 基础 URL
export ANTHROPIC_BASE_URL="https://agentrouter.org/"

# AgentRouter API Key（从 https://agentrouter.org/console/token 获取）
export ANTHROPIC_AUTH_TOKEN="sk-ogYXyx9U4rE8ImCB3iWgQCq1bKyzvatLP1UKZJYjaPu68I9E"
export ANTHROPIC_API_KEY="sk-ogYXyx9U4rE8ImCB3iWgQCq1bKyzvatLP1UKZJYjaPu68I9E"

# 显示配置信息
echo "✅ AgentRouter 环境变量已配置成功！"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📌 ANTHROPIC_BASE_URL: $ANTHROPIC_BASE_URL"
echo "📌 ANTHROPIC_AUTH_TOKEN: ${ANTHROPIC_AUTH_TOKEN:0:10}...（已隐藏）"
echo "📌 ANTHROPIC_API_KEY: ${ANTHROPIC_API_KEY:0:10}...（已隐藏）"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "💡 您现在可以在当前终端中使用 Claude Code 了"
echo "💡 使用命令: claude"
echo ""

