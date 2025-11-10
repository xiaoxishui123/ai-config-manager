#!/bin/bash

# ========================================
# 88Code Claude Code 环境变量配置
# ========================================
# 作者: 系统管理员
# 版本: v1.0
# 创建时间: 2025年10月25日
# 用途: 配置88code.org中转服务的Claude Code环境

echo "🚀 正在加载 88Code Claude Code 环境..."
echo ""

# 统一令牌变量名，映射到 Claude CLI 默认的 ANTHROPIC_API_KEY
if [ ! -z "$ANTHROPIC_API_KEY" ]; then
    echo "⚠️  检测到现有 ANTHROPIC_API_KEY，保持现有令牌并进行规范化..."
fi

# 88Code API 配置（使用88code官方推荐的变量名）
export ANTHROPIC_BASE_URL="https://www.88code.org/api"

# ----------------------------------------
# 函数: normalize_api_key
# 作用: 规范化并导出 API Key，去除可能的前后空白与回车
# 参数: 无（使用环境中的 ANTHROPIC_API_KEY 或 ANTHROPIC_AUTH_TOKEN）
# 返回: 将规范化后的值导出到 ANTHROPIC_API_KEY
# ----------------------------------------
normalize_api_key() {
    # 优先使用 ANTHROPIC_API_KEY，其次使用 ANTHROPIC_AUTH_TOKEN
    local raw_key="${ANTHROPIC_API_KEY:-$ANTHROPIC_AUTH_TOKEN}"
    if [ -z "$raw_key" ]; then
        echo "⚠️  未检测到 API Key，请在会话中先导出 ANTHROPIC_API_KEY"
        return 0
    fi
    # 去除回车与前后空白
    local cleaned
    cleaned=$(echo "$raw_key" | tr -d '\r' | sed 's/^\s\+//;s/\s\+$//')
    export ANTHROPIC_API_KEY="$cleaned"
}

# 规范化当前会话中的 API Key（不再使用硬编码演示令牌）
normalize_api_key

# 禁用 OAuth 以避免被官方登录劫持
export DISABLE_OAUTH=1
export CLAUDE_DISABLE_OAUTH=1
export ANTHROPIC_DISABLE_OAUTH=1

# 设置 Claude Code 工作目录
export CLAUDE_WORK_DIR="/home"

# 显示配置信息
echo "✅ 88Code Claude Code 环境变量已加载"
echo ""
echo "📋 配置信息："
echo "  🌐 API Base URL: $ANTHROPIC_BASE_URL"
echo "  🔑 API Token(ANTHROPIC_API_KEY): ${ANTHROPIC_API_KEY:0:25}..."
echo "  📁 工作目录: $CLAUDE_WORK_DIR"
echo "  🚫 OAuth 禁用: DISABLE_OAUTH=$DISABLE_OAUTH, CLAUDE_DISABLE_OAUTH=$CLAUDE_DISABLE_OAUTH"
echo ""
echo "💡 使用提示："
echo "  - 输入 'claude' 启动 Claude Code"
echo "  - 输入 'claude --help' 查看帮助"
echo "  - 输入 'claude --version' 查看版本"
echo ""

