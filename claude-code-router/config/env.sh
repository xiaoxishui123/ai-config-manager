#!/bin/bash

# Claude Code Router 环境变量配置
# 作者: 系统管理员
# 版本: v1.0

# 设置 Python 3.9 为默认版本
export PATH="/usr/bin:$PATH"
alias python3="/usr/bin/python3.9"
alias python="/usr/bin/python3.9"

# Claude Code Router 配置
# 统一默认路径为项目目录，避免多处路径分歧
export CCR_CONFIG_PATH=/home/ai-config-manager/claude-code-router/config.json

# Claude Code API 密钥
export ANTHROPIC_API_KEY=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

# 清除可能冲突的 AUTH_TOKEN（避免与 API_KEY 冲突）
unset ANTHROPIC_AUTH_TOKEN

# OpenRouter API 密钥 (备用)
export OPENROUTER_API_KEY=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

echo "✅ Claude Code Router 环境变量已设置"
echo "🐍 Python 版本: $(python3 --version)"
echo "📋 当前环境变量:"
echo "  CCR_CONFIG_PATH: $CCR_CONFIG_PATH"
if [ -n "$ANTHROPIC_API_KEY" ]; then
  echo "  ANTHROPIC_API_KEY: ${ANTHROPIC_API_KEY:0:6}******${ANTHROPIC_API_KEY: -4}"
else
  echo "  ANTHROPIC_API_KEY: (未设置)"
fi
if [ -n "$OPENROUTER_API_KEY" ]; then
  echo "  OPENROUTER_API_KEY: ${OPENROUTER_API_KEY:0:6}******${OPENROUTER_API_KEY: -4}"
else
  echo "  OPENROUTER_API_KEY: (未设置)"
fi