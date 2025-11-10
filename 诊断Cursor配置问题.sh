#!/bin/bash

# ===========================================
# 诊断 Cursor 配置问题脚本
# 用于检查为什么选择了 code-router-config 但还是访问 88code
# ===========================================

echo "=========================================="
echo "  Cursor 配置问题诊断工具"
echo "=========================================="
echo ""

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 1. 检查当前配置文件
echo -e "${BLUE}[1] 检查当前配置文件${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ -f ~/.claude/settings.json ]; then
    echo -e "${GREEN}✓${NC} 配置文件存在: ~/.claude/settings.json"
    echo ""
    echo "当前配置内容:"
    cat ~/.claude/settings.json | python3 -m json.tool 2>/dev/null || cat ~/.claude/settings.json
    echo ""
    
    # 提取配置信息
    CURRENT_URL=$(cat ~/.claude/settings.json | python3 -c "import json, sys; print(json.load(sys.stdin).get('env', {}).get('ANTHROPIC_BASE_URL', '') or json.load(sys.stdin).get('apiBaseUrl', ''))" 2>/dev/null)
    CURRENT_KEY=$(cat ~/.claude/settings.json | python3 -c "import json, sys; print(json.load(sys.stdin).get('env', {}).get('ANTHROPIC_AUTH_TOKEN', '')[:30] + '...')" 2>/dev/null)
    
    echo "配置的 API URL: ${CURRENT_URL}"
    echo "配置的 API Key (前30字符): ${CURRENT_KEY}"
    echo ""
else
    echo -e "${RED}✗${NC} 配置文件不存在: ~/.claude/settings.json"
    echo ""
fi

# 2. 检查环境变量
echo -e "${BLUE}[2] 检查环境变量${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ -n "$ANTHROPIC_BASE_URL" ]; then
    echo -e "${YELLOW}⚠${NC} 发现环境变量 ANTHROPIC_BASE_URL: $ANTHROPIC_BASE_URL"
    echo -e "${YELLOW}   注意: 环境变量的优先级高于配置文件！${NC}"
else
    echo -e "${GREEN}✓${NC} 未设置 ANTHROPIC_BASE_URL 环境变量"
fi

if [ -n "$ANTHROPIC_AUTH_TOKEN" ]; then
    echo -e "${YELLOW}⚠${NC} 发现环境变量 ANTHROPIC_AUTH_TOKEN: ${ANTHROPIC_AUTH_TOKEN:0:30}..."
else
    echo -e "${GREEN}✓${NC} 未设置 ANTHROPIC_AUTH_TOKEN 环境变量"
fi

if [ -n "$ANTHROPIC_API_KEY" ]; then
    echo -e "${YELLOW}⚠${NC} 发现环境变量 ANTHROPIC_API_KEY: ${ANTHROPIC_API_KEY:0:30}..."
else
    echo -e "${GREEN}✓${NC} 未设置 ANTHROPIC_API_KEY 环境变量"
fi
echo ""

# 3. 检查所有配置文件
echo -e "${BLUE}[3] 检查所有保存的配置${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
CONFIG_DIR="$HOME/.ai-configs/claude"
if [ -d "$CONFIG_DIR" ]; then
    echo "配置文件目录: $CONFIG_DIR"
    echo ""
    for config_file in "$CONFIG_DIR"/*.json; do
        if [ -f "$config_file" ]; then
            name=$(basename "$config_file" .json)
            url=$(cat "$config_file" | python3 -c "import json, sys; print(json.load(sys.stdin).get('env', {}).get('ANTHROPIC_BASE_URL', '') or json.load(sys.stdin).get('apiBaseUrl', ''))" 2>/dev/null)
            echo "  - $name: $url"
        fi
    done
    echo ""
else
    echo -e "${RED}✗${NC} 配置目录不存在: $CONFIG_DIR"
    echo ""
fi

# 4. 检查 Cursor 进程
echo -e "${BLUE}[4] 检查 Cursor 进程${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
CURSOR_PIDS=$(ps aux | grep -i cursor | grep -v grep | awk '{print $2}')
if [ -n "$CURSOR_PIDS" ]; then
    echo -e "${YELLOW}⚠${NC} 发现 Cursor 进程:"
    ps aux | grep -i cursor | grep -v grep | head -5
    echo ""
    echo -e "${YELLOW}提示:${NC} Cursor 进程可能使用了启动时的环境变量"
    echo -e "${YELLOW}建议:${NC} 重启 Cursor 以使新配置生效"
    echo ""
else
    echo -e "${GREEN}✓${NC} 未发现 Cursor 进程"
    echo ""
fi

# 5. 检查配置匹配
echo -e "${BLUE}[5] 配置匹配分析${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ -f ~/.claude/settings.json ]; then
    CONFIG_URL=$(cat ~/.claude/settings.json | python3 -c "import json, sys; print(json.load(sys.stdin).get('env', {}).get('ANTHROPIC_BASE_URL', '') or json.load(sys.stdin).get('apiBaseUrl', ''))" 2>/dev/null)
    
    if [[ "$CONFIG_URL" == *"codemirror.codes"* ]]; then
        echo -e "${GREEN}✓${NC} 配置文件指向: code-router-config (https://api.codemirror.codes/)"
    elif [[ "$CONFIG_URL" == *"88code.org"* ]]; then
        echo -e "${RED}✗${NC} 配置文件指向: 88code (https://www.88code.org/api)"
        echo -e "${YELLOW}   问题: 配置文件指向了 88code，需要切换到 code-router-config${NC}"
    elif [[ "$CONFIG_URL" == *"127.0.0.1:3456"* ]]; then
        echo -e "${YELLOW}⚠${NC} 配置文件指向: claude-code-router (本地服务)"
    else
        echo -e "${YELLOW}?${NC} 配置文件指向: $CONFIG_URL"
    fi
    
    if [ -n "$ANTHROPIC_BASE_URL" ] && [ "$ANTHROPIC_BASE_URL" != "$CONFIG_URL" ]; then
        echo -e "${RED}✗${NC} 环境变量与配置文件不一致！"
        echo "  环境变量: $ANTHROPIC_BASE_URL"
        echo "  配置文件: $CONFIG_URL"
        echo -e "${YELLOW}   注意: 环境变量优先级更高，会覆盖配置文件${NC}"
    fi
    echo ""
fi

# 6. 提供解决方案
echo -e "${BLUE}[6] 解决方案建议${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "如果配置文件正确但 Cursor 仍访问 88code，请尝试以下方案："
echo ""
echo -e "${GREEN}方案1: 清除环境变量并重启 Cursor${NC}"
echo "  1. 在 Cursor 终端中执行:"
echo "     unset ANTHROPIC_BASE_URL"
echo "     unset ANTHROPIC_AUTH_TOKEN"
echo "     unset ANTHROPIC_API_KEY"
echo "  2. 完全退出并重启 Cursor"
echo ""
echo -e "${GREEN}方案2: 使用配置管理器切换${NC}"
echo "  执行: /home/ai-config-manager/config-manager.sh switch code-router-config claude"
echo ""
echo -e "${GREEN}方案3: 手动验证配置文件${NC}"
echo "  检查 ~/.claude/settings.json 是否包含正确的配置"
echo ""
echo "=========================================="

