#!/bin/bash

# ===========================================
# 导入所有代理配置到 AI 配置管理器
# ===========================================

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}"
cat << "EOF"
╔════════════════════════════════════════════════════════════╗
║                                                            ║
║        导入所有 Claude Code 代理配置                       ║
║                                                            ║
╚════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}\n"

# 确保配置管理器已初始化
if ! command -v aiconf &> /dev/null; then
    echo -e "${YELLOW}!${NC} 配置管理器未安装，正在安装..."
    bash /home/ai-config-manager/install.sh
    source ~/.bashrc
fi

echo -e "${YELLOW}[1/4]${NC} 初始化配置目录...\n"
aiconf init

CONFIG_DIR="$HOME/.ai-configs/claude"
mkdir -p "$CONFIG_DIR"

# ========================================
# 1. claude-code-router (本地路由)
# ========================================
echo -e "${BLUE}[1/3]${NC} 导入 ${GREEN}claude-code-router${NC} 配置...\n"
echo -e "  📍 地址: ${CYAN}http://127.0.0.1:3456${NC}"
echo -e "  📝 说明: 本地多模型路由（OpenRouter + SiliconFlow）\n"

cat > "$CONFIG_DIR/claude-code-router.json" << 'ENDOFFILE'
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "env": {
    "DISABLE_TELEMETRY": "1",
    "DISABLE_ERROR_REPORTING": "1",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
    "MCP_TIMEOUT": "60000",
    "ANTHROPIC_API_KEY": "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",
    "ANTHROPIC_BASE_URL": "http://127.0.0.1:3456"
  },
  "apiBaseUrl": "http://127.0.0.1:3456",
  "includeCoAuthoredBy": false,
  "permissions": {
    "allow": [
      "Bash",
      "BashOutput",
      "Edit",
      "Glob",
      "Grep",
      "KillShell",
      "NotebookEdit",
      "Read",
      "SlashCommand",
      "Task",
      "TodoWrite",
      "WebFetch",
      "WebSearch",
      "Write"
    ],
    "deny": [],
    "ask": []
  }
}
ENDOFFILE

echo -e "${GREEN}✓${NC} claude-code-router 配置已创建\n"

# ========================================
# 2. agentrouter-config (AgentRouter)
# ========================================
echo -e "${BLUE}[2/3]${NC} 导入 ${GREEN}agentrouter-config${NC} 配置...\n"
echo -e "  📍 地址: ${CYAN}https://agentrouter.org/${NC}"
echo -e "  📝 说明: AgentRouter 智能路由服务\n"

cat > "$CONFIG_DIR/agentrouter-config.json" << 'ENDOFFILE'
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "env": {
    "DISABLE_TELEMETRY": "1",
    "DISABLE_ERROR_REPORTING": "1",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
    "MCP_TIMEOUT": "60000",
    "ANTHROPIC_AUTH_TOKEN": "sk-ogYXyx9U4rE8ImCB3iWgQCq1bKyzvatLP1UKZJYjaPu68I9E",
    "ANTHROPIC_API_KEY": "sk-ogYXyx9U4rE8ImCB3iWgQCq1bKyzvatLP1UKZJYjaPu68I9E",
    "ANTHROPIC_BASE_URL": "https://agentrouter.org/"
  },
  "apiBaseUrl": "https://agentrouter.org/",
  "includeCoAuthoredBy": false,
  "permissions": {
    "allow": [
      "Bash",
      "BashOutput",
      "Edit",
      "Glob",
      "Grep",
      "KillShell",
      "NotebookEdit",
      "Read",
      "SlashCommand",
      "Task",
      "TodoWrite",
      "WebFetch",
      "WebSearch",
      "Write"
    ],
    "deny": [],
    "ask": []
  }
}
ENDOFFILE

echo -e "${GREEN}✓${NC} agentrouter-config 配置已创建\n"

# ========================================
# 3. code-router-config (Code Router)
# ========================================
echo -e "${BLUE}[3/3]${NC} 导入 ${GREEN}code-router-config${NC} 配置...\n"
echo -e "  📍 地址: ${CYAN}https://api.codemirror.codes/${NC}"
echo -e "  📝 说明: Code Router 中转服务\n"

cat > "$CONFIG_DIR/code-router-config.json" << 'ENDOFFILE'
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.codemirror.codes/",
    "ANTHROPIC_AUTH_TOKEN": "sk-836WBTQ6cv4uZKlZONTBOEoYEKfYyQCgcjl7XS3edNsPZr9o"
  },
  "apiBaseUrl": "https://api.codemirror.codes/",
  "permissions": {
    "allow": [
      "Bash(systemctl status:*)",
      "Read(/home/**)",
      "Write(/home/**)",
      "Bash(ss:*)",
      "Bash(nginx:*)"
    ],
    "deny": [],
    "ask": []
  }
}
ENDOFFILE

echo -e "${GREEN}✓${NC} code-router-config 配置已创建\n"

# 显示所有配置
echo -e "${YELLOW}[2/4]${NC} 查看所有配置...\n"
aiconf list

# 运行健康检查
echo -e "\n${YELLOW}[3/4]${NC} 检查所有代理状态和速度...\n"
bash /home/ai-config-manager/check-proxy.sh check

# 完成
echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ 导入完成！${NC}\n"

echo -e "${YELLOW}📋 已导入的代理：${NC}\n"
echo -e "  1️⃣  ${CYAN}claude-code-router${NC}    - 本地路由（需先启动）"
echo -e "  2️⃣  ${CYAN}agentrouter-config${NC}    - AgentRouter 服务"
echo -e "  3️⃣  ${CYAN}code-router-config${NC}    - Code Router 服务"
echo -e "  4️⃣  ${CYAN}88code-快速版-Haiku${NC}   - 88code Haiku（已有）"
echo -e "  5️⃣  ${CYAN}88code-强力版-Sonnet${NC}  - 88code Sonnet（已有）\n"

echo -e "${YELLOW}⚡ 快速切换命令：${NC}\n"
echo -e "  ${CYAN}aiconf switch claude-code-router claude${NC}  # 本地路由"
echo -e "  ${CYAN}aiconf switch agentrouter-config claude${NC}  # AgentRouter"
echo -e "  ${CYAN}aiconf switch code-router-config claude${NC}  # Code Router"
echo -e "  ${CYAN}aiconf switch 88code-快速版-Haiku claude${NC} # 88code Haiku\n"

echo -e "${YELLOW}🌐 Web 控制台：${NC}"
echo -e "  ${CYAN}bash /home/ai-config-manager/启动控制台.sh${NC}"
echo -e "  然后访问: ${CYAN}http://localhost:7000${NC}\n"

echo -e "${YELLOW}⚠️  重要提示：${NC}"
echo -e "  • ${RED}claude-code-router${NC} 需要先启动服务："
echo -e "    ${CYAN}cd /home/.claude-code-router && bash start.sh${NC}"
echo -e "  • 切换后需要 ${YELLOW}重启 Claude Code${NC}\n"

echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"



