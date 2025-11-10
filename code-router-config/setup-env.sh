#!/bin/bash

# Code Router 环境变量设置脚本
# 使用预配置的 API 密钥

# Code Router API 配置（已预配置，无限额度，永不过期）
export ANTHROPIC_BASE_URL="https://api.codemirror.codes/"
export ANTHROPIC_AUTH_TOKEN="sk-836WBTQ6cv4uZKlZONTBOEoYEKfYyQCgcjl7XS3edNsPZr9o"

# 显示设置信息
echo "✅ Code Router 环境变量已设置"
echo ""
echo "📋 配置信息:"
echo "  API地址: $ANTHROPIC_BASE_URL"
echo "  API密钥: ${ANTHROPIC_AUTH_TOKEN:0:20}..."
echo "  额度: 无限额度"
echo "  过期: 永不过期"
echo ""
echo "🚀 现在可以启动 Claude Code:"
echo "   claude"
echo ""

