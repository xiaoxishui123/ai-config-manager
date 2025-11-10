#!/bin/bash

# 更新 Shell 别名脚本
# 用途：自动更新 ~/.bashrc 中的代理路径别名

echo "================================================"
echo "  AI 配置管理器 - 别名更新工具"
echo "================================================"
echo ""

BASHRC="$HOME/.bashrc"

# 备份原始 bashrc
if [ -f "$BASHRC" ]; then
    cp "$BASHRC" "$BASHRC.backup.$(date +%Y%m%d%H%M%S)"
    echo "✅ 已备份 ~/.bashrc"
else
    touch "$BASHRC"
    echo "✅ 创建新的 ~/.bashrc"
fi

echo ""
echo "📝 开始更新别名..."
echo ""

# 定义新的别名
NEW_ALIASES="
# ============================================
# AI 配置管理器 - 代理快捷命令
# 更新时间: $(date +%Y-%m-%d)
# ============================================

# 88code Claude 代理
alias 88code='cd /home/ai-config-manager/88code-claude && bash start.sh'

# AgentRouter 代理
alias agentrouter-on='source /home/ai-config-manager/agentrouter-config/setup-env.sh'
alias agentrouter-off='source /home/ai-config-manager/agentrouter-config/clear-env.sh'

# Code Router 代理
alias code-router='cd /home/ai-config-manager/code-router-config'
alias code-router-on='source /home/ai-config-manager/code-router-config/setup-env.sh'
alias code-router-off='source /home/ai-config-manager/code-router-config/clear-env.sh'
alias setup-code-router='bash /home/ai-config-manager/code-router-config/setup-code-router.sh'

# Claude Code Router 智能路由
alias ccr='cd /home/ai-config-manager/claude-code-router'
alias ccr-start='cd /home/ai-config-manager/claude-code-router && ./start.sh start'
alias ccr-stop='cd /home/ai-config-manager/claude-code-router && ./start.sh stop'
alias ccr-status='cd /home/ai-config-manager/claude-code-router && ./start.sh status'

# AI 配置管理器主目录
alias ai-config='cd /home/ai-config-manager'
alias ai-web='bash /home/ai-config-manager/启动CC-Switch完整版.sh'

# CC-Switch 守护管理快捷命令
alias ai-web-start='bash /home/ai-config-manager/启动CC-Switch完整版.sh start'
alias ai-web-stop='bash /home/ai-config-manager/启动CC-Switch完整版.sh stop'
alias ai-web-status='bash /home/ai-config-manager/启动CC-Switch完整版.sh status'
alias ai-web-restart='bash /home/ai-config-manager/启动CC-Switch完整版.sh restart'
alias ai-web-logs='bash /home/ai-config-manager/启动CC-Switch完整版.sh logs'

# ============================================
"

# 移除旧的别名（如果存在）
if grep -q "88code=" "$BASHRC" 2>/dev/null; then
    echo "🔍 检测到旧的别名，正在移除..."
    
    # 使用临时文件来避免直接修改
    temp_file=$(mktemp)
    
    # 移除包含旧路径的行
    grep -v "/home/88code-claude" "$BASHRC" | \
    grep -v "/home/agentrouter-config" | \
    grep -v "/home/code-router-config" | \
    grep -v "/home/.claude-code-router" > "$temp_file"
    
    mv "$temp_file" "$BASHRC"
    echo "✅ 已移除旧别名"
fi

# 检查是否已经存在新的别名
if grep -q "AI 配置管理器 - 代理快捷命令" "$BASHRC"; then
    echo "⚠️  检测到已存在 AI 配置管理器别名"
    echo "正在更新..."
    
    # 移除旧的配置块
    temp_file=$(mktemp)
    awk '/AI 配置管理器 - 代理快捷命令/,/============================================/ {
        if (/============================================/ && seen) { seen=0; next }
        if (/AI 配置管理器 - 代理快捷命令/) { seen=1 }
        if (seen) next
    }
    { print }' "$BASHRC" > "$temp_file"
    mv "$temp_file" "$BASHRC"
fi

# 添加新的别名
echo "$NEW_ALIASES" >> "$BASHRC"

echo ""
echo "✅ 别名更新完成！"
echo ""
echo "================================================"
echo "  已添加以下快捷命令："
echo "================================================"
echo ""
echo "📦 代理启动命令："
echo "  88code              - 启动 88code Claude"
echo "  agentrouter-on      - 启用 AgentRouter"
echo "  agentrouter-off     - 禁用 AgentRouter"
echo "  code-router-on      - 启用 Code Router"
echo "  code-router-off     - 禁用 Code Router"
echo "  code-router         - 进入 Code Router 目录"
echo "  setup-code-router   - 配置 Code Router"
echo "  ccr                 - 进入 Claude Code Router 目录"
echo "  ccr-start           - 启动 Claude Code Router"
echo "  ccr-stop            - 停止 Claude Code Router"
echo "  ccr-status          - 查看 Claude Code Router 状态"
echo ""
echo "🏠 快捷导航："
echo "  ai-config           - 进入 AI 配置管理器目录"
echo "  ai-web              - 启动 Web 控制台(前台)"
echo "  ai-web-start        - 后台守护启动 CC-Switch"
echo "  ai-web-stop         - 停止 CC-Switch"
echo "  ai-web-status       - 查看 CC-Switch 状态"
echo "  ai-web-restart      - 重启 CC-Switch"
echo "  ai-web-logs         - 查看 CC-Switch 最新日志"
echo ""
echo "================================================"
echo ""
echo "⚡ 立即生效请运行："
echo "   source ~/.bashrc"
echo ""
echo "或重新打开终端"
echo ""

