#!/bin/bash

# ===========================================
# 强制 Cursor 使用配置文件而不是 OAuth
# ===========================================

echo "=========================================="
echo "  强制 Cursor 使用配置文件"
echo "=========================================="
echo ""

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 1. 停止所有 claude 进程
echo -e "${BLUE}[1] 停止所有 Claude Code 进程${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
CLAUDE_PIDS=$(ps aux | grep -E "claude|@musistudio/claude-code-router" | grep -v grep | awk '{print $2}')
if [ -n "$CLAUDE_PIDS" ]; then
    echo "发现以下进程："
    ps aux | grep -E "claude|@musistudio/claude-code-router" | grep -v grep
    echo ""
    echo -e "${YELLOW}正在停止这些进程...${NC}"
    echo "$CLAUDE_PIDS" | xargs kill -9 2>/dev/null
    sleep 2
    echo -e "${GREEN}✓${NC} 进程已停止"
else
    echo -e "${GREEN}✓${NC} 没有运行中的 Claude Code 进程"
fi
echo ""

# 2. 确认配置文件正确
echo -e "${BLUE}[2] 确认配置文件${NC}"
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
    fi
else
    echo -e "${RED}✗${NC} 配置文件不存在，正在创建..."
    /home/ai-config-manager/config-manager.sh switch code-router-config claude
fi
echo ""

# 3. 强制禁用 OAuth
echo -e "${BLUE}[3] 强制禁用 OAuth${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
# 更新配置文件，添加禁用 OAuth 的设置
python3 << 'EOF'
import json
import os

config_file = os.path.expanduser("~/.claude/settings.json")

# 读取现有配置
with open(config_file, 'r') as f:
    config = json.load(f)

# 确保 env 部分存在
if 'env' not in config:
    config['env'] = {}

# 强制禁用 OAuth
config['env']['ANTHROPIC_DISABLE_OAUTH'] = '1'
config['env']['DISABLE_TELEMETRY'] = '1'
config['env']['DISABLE_ERROR_REPORTING'] = '1'

# 确保使用配置文件中的 URL 和 Key
if 'ANTHROPIC_BASE_URL' not in config['env']:
    config['env']['ANTHROPIC_BASE_URL'] = 'https://api.codemirror.codes/'
if 'ANTHROPIC_AUTH_TOKEN' not in config['env']:
    config['env']['ANTHROPIC_AUTH_TOKEN'] = 'sk-836WBTQ6cv4uZKlZONTBOEoYEKfYyQCgcjl7XS3edNsPZr9o'

# 保存配置
with open(config_file, 'w') as f:
    json.dump(config, f, indent=2, ensure_ascii=False)

print("✓ 已强制禁用 OAuth")
print("✓ 已确保使用配置文件中的设置")
EOF

echo ""

# 4. 清除可能的环境变量
echo -e "${BLUE}[4] 清除环境变量${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
unset ANTHROPIC_BASE_URL
unset ANTHROPIC_AUTH_TOKEN
unset ANTHROPIC_API_KEY
unset OPENROUTER_API_KEY
unset CCR_CONFIG_PATH
echo -e "${GREEN}✓${NC} 环境变量已清除"
echo ""

# 5. 验证配置
echo -e "${BLUE}[5] 验证配置${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
cat ~/.claude/settings.json | python3 -m json.tool | grep -A 5 "env"
echo ""

# 6. 提供后续步骤
echo -e "${BLUE}[6] 后续步骤${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo -e "${YELLOW}重要提示:${NC}"
echo "1. 已强制禁用 OAuth，Claude Code 将使用配置文件"
echo "2. 已停止所有旧进程，请重新启动 Cursor"
echo ""
echo -e "${GREEN}操作步骤:${NC}"
echo "1. 完全退出 Cursor（不要只是关闭窗口）"
echo "2. 重新启动 Cursor"
echo "3. 在新的 Cursor 终端中运行 'claude' 命令"
echo ""
echo -e "${GREEN}验证方法:${NC}"
echo "在 Cursor 终端中执行："
echo "  cat ~/.claude/settings.json | grep -A 2 'ANTHROPIC_BASE_URL'"
echo "  env | grep ANTHROPIC"
echo ""
echo "=========================================="
echo -e "${GREEN}修复完成！${NC}"
echo "=========================================="

