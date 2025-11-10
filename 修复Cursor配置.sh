#!/bin/bash

# ===========================================
# 修复 Cursor 配置问题脚本
# 确保 Cursor 使用 code-router-config 而不是 88code
# ===========================================

echo "=========================================="
echo "  Cursor 配置修复工具"
echo "=========================================="
echo ""

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 1. 确认配置文件正确
echo -e "${BLUE}[1] 确认配置文件${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ -f ~/.claude/settings.json ]; then
    CURRENT_URL=$(cat ~/.claude/settings.json | python3 -c "import json, sys; print(json.load(sys.stdin).get('env', {}).get('ANTHROPIC_BASE_URL', '') or json.load(sys.stdin).get('apiBaseUrl', ''))" 2>/dev/null)
    
    if [[ "$CURRENT_URL" == *"codemirror.codes"* ]]; then
        echo -e "${GREEN}✓${NC} 配置文件正确指向: code-router-config"
        echo "  URL: $CURRENT_URL"
    else
        echo -e "${YELLOW}⚠${NC} 配置文件指向: $CURRENT_URL"
        echo -e "${YELLOW}   正在切换到 code-router-config...${NC}"
        /home/ai-config-manager/config-manager.sh switch code-router-config claude
        CURRENT_URL=$(cat ~/.claude/settings.json | python3 -c "import json, sys; print(json.load(sys.stdin).get('env', {}).get('ANTHROPIC_BASE_URL', '') or json.load(sys.stdin).get('apiBaseUrl', ''))" 2>/dev/null)
        echo -e "${GREEN}✓${NC} 已切换到 code-router-config"
        echo "  URL: $CURRENT_URL"
    fi
else
    echo -e "${RED}✗${NC} 配置文件不存在，正在创建..."
    /home/ai-config-manager/config-manager.sh switch code-router-config claude
fi
echo ""

# 2. 清除冲突的环境变量
echo -e "${BLUE}[2] 清除冲突的环境变量${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "正在清除可能冲突的环境变量..."
unset ANTHROPIC_BASE_URL
unset ANTHROPIC_AUTH_TOKEN
unset ANTHROPIC_API_KEY
unset OPENROUTER_API_KEY
unset CCR_CONFIG_PATH

echo -e "${GREEN}✓${NC} 环境变量已清除"
echo ""

# 3. 更新 .bashrc 确保启动时清除环境变量
echo -e "${BLUE}[3] 更新 .bashrc 配置${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if ! grep -q "# 清除 Claude Code 环境变量" ~/.bashrc 2>/dev/null; then
    echo ""
    echo "# 清除 Claude Code 环境变量（确保使用配置文件）" >> ~/.bashrc
    echo "unset ANTHROPIC_BASE_URL" >> ~/.bashrc
    echo "unset ANTHROPIC_AUTH_TOKEN" >> ~/.bashrc
    echo "unset ANTHROPIC_API_KEY" >> ~/.bashrc
    echo -e "${GREEN}✓${NC} 已更新 .bashrc"
else
    echo -e "${GREEN}✓${NC} .bashrc 已包含清除环境变量的配置"
fi
echo ""

# 4. 验证配置
echo -e "${BLUE}[4] 验证配置${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
CONFIG_URL=$(cat ~/.claude/settings.json | python3 -c "import json, sys; print(json.load(sys.stdin).get('env', {}).get('ANTHROPIC_BASE_URL', '') or json.load(sys.stdin).get('apiBaseUrl', ''))" 2>/dev/null)
CONFIG_KEY=$(cat ~/.claude/settings.json | python3 -c "import json, sys; print(json.load(sys.stdin).get('env', {}).get('ANTHROPIC_AUTH_TOKEN', '')[:30])" 2>/dev/null)

echo "配置文件 URL: $CONFIG_URL"
echo "配置文件 Key (前30字符): $CONFIG_KEY..."
echo ""

if [[ "$CONFIG_URL" == *"codemirror.codes"* ]]; then
    echo -e "${GREEN}✓${NC} 配置验证通过"
else
    echo -e "${RED}✗${NC} 配置验证失败"
    exit 1
fi
echo ""

# 5. 提供后续步骤
echo -e "${BLUE}[5] 后续步骤${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo -e "${YELLOW}重要提示:${NC}"
echo "1. 环境变量已清除，但 Cursor 进程可能仍在使用旧的环境变量"
echo "2. 请完全退出并重启 Cursor 以使新配置生效"
echo ""
echo -e "${GREEN}操作步骤:${NC}"
echo "1. 完全退出 Cursor（不要只是关闭窗口，要完全退出应用）"
echo "2. 重新启动 Cursor"
echo "3. 在新的 Cursor 终端中运行 'claude' 命令测试"
echo ""
echo -e "${GREEN}验证方法:${NC}"
echo "在 Cursor 终端中执行以下命令验证配置："
echo "  cat ~/.claude/settings.json | grep -A 2 'ANTHROPIC_BASE_URL'"
echo ""
echo "=========================================="
echo -e "${GREEN}修复完成！${NC}"
echo "=========================================="

