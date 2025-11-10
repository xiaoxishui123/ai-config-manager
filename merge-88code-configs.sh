#!/bin/bash

# ============================================================================
# 88code 配置合并脚本
# 功能：将 88code-快速版-Haiku 和 88code-强力版-Sonnet 合并为一个支持模型切换的配置
# ============================================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

CONFIG_DIR="$HOME/.ai-configs/claude"
BACKUP_DIR="$HOME/.ai-configs/backups/$(date +%Y%m%d_%H%M%S)"

echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗"
echo -e "║     88code 配置合并工具 - 智能模型切换                    ║"
echo -e "╚════════════════════════════════════════════════════════════╝${NC}\n"

# 检查配置文件是否存在
HAIKU_CONFIG="$CONFIG_DIR/88code-快速版-Haiku.json"
SONNET_CONFIG="$CONFIG_DIR/88code-强力版-Sonnet.json"

if [[ ! -f "$HAIKU_CONFIG" ]] || [[ ! -f "$SONNET_CONFIG" ]]; then
    echo -e "${RED}✗ 错误：找不到 88code 的配置文件${NC}"
    echo "  需要的文件："
    echo "  - $HAIKU_CONFIG"
    echo "  - $SONNET_CONFIG"
    exit 1
fi

# 创建备份
echo -e "${YELLOW}[1/4]${NC} 备份现有配置..."
mkdir -p "$BACKUP_DIR"
cp "$HAIKU_CONFIG" "$BACKUP_DIR/" 2>/dev/null || true
cp "$SONNET_CONFIG" "$BACKUP_DIR/" 2>/dev/null || true
echo -e "${GREEN}✓${NC} 备份完成：$BACKUP_DIR\n"

# 读取配置信息
echo -e "${YELLOW}[2/4]${NC} 读取配置信息..."
API_KEY=$(cat "$HAIKU_CONFIG" | grep "ANTHROPIC_AUTH_TOKEN" | cut -d'"' -f4)
API_URL=$(cat "$HAIKU_CONFIG" | grep "ANTHROPIC_BASE_URL" | cut -d'"' -f4)
HAIKU_MODEL=$(cat "$HAIKU_CONFIG" | grep "ANTHROPIC_DEFAULT_MODEL" | cut -d'"' -f4)
SONNET_MODEL=$(cat "$SONNET_CONFIG" | grep "ANTHROPIC_DEFAULT_MODEL" | cut -d'"' -f4)

echo -e "  API URL: ${CYAN}$API_URL${NC}"
echo -e "  Haiku 模型: ${CYAN}$HAIKU_MODEL${NC}"
echo -e "  Sonnet 模型: ${CYAN}$SONNET_MODEL${NC}\n"

# 创建合并后的配置文件
echo -e "${YELLOW}[3/4]${NC} 创建合并配置..."
cat > "$CONFIG_DIR/88code.json" << EOF
{
  "\$schema": "https://json.schemastore.org/claude-code-settings.json",
  "env": {
    "ANTHROPIC_BASE_URL": "$API_URL",
    "ANTHROPIC_AUTH_TOKEN": "$API_KEY",
    "ANTHROPIC_DEFAULT_MODEL": "$SONNET_MODEL"
  },
  "apiBaseUrl": "$API_URL",
  "model_variants": {
    "haiku": {
      "name": "Haiku 4.5 (快速版)",
      "model": "$HAIKU_MODEL",
      "description": "快速响应，适合日常开发"
    },
    "sonnet": {
      "name": "Sonnet 4.5 (强力版)",
      "model": "$SONNET_MODEL",
      "description": "强大能力，适合复杂任务"
    }
  },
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
  },
  "_comment": "此配置支持多模型切换，使用 aiconf switch 88code claude --model haiku|sonnet"
}
EOF

echo -e "${GREEN}✓${NC} 合并配置已创建：$CONFIG_DIR/88code.json\n"

# 询问是否删除旧配置
echo -e "${YELLOW}[4/4]${NC} 清理旧配置..."
echo -e "${CYAN}是否删除旧的分离配置？${NC}"
echo "  - 88code-快速版-Haiku.json"
echo "  - 88code-强力版-Sonnet.json"
echo ""
echo "（已备份到：$BACKUP_DIR）"
echo ""
read -p "删除旧配置？[y/N] " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -f "$HAIKU_CONFIG"
    rm -f "$SONNET_CONFIG"
    echo -e "${GREEN}✓${NC} 已删除旧配置\n"
else
    echo -e "${YELLOW}⊙${NC} 保留旧配置（您可以手动删除）\n"
fi

# 完成
echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗"
echo -e "║                    ✓ 配置合并完成！                        ║"
echo -e "╚════════════════════════════════════════════════════════════╝${NC}\n"

echo -e "${CYAN}现在您可以：${NC}\n"
echo -e "  ${GREEN}1.${NC} 切换到合并后的配置："
echo -e "     ${YELLOW}aiconf switch 88code claude${NC}\n"
echo -e "  ${GREEN}2.${NC} 切换模型（即将支持）："
echo -e "     ${YELLOW}aiconf switch 88code claude --model haiku${NC}"
echo -e "     ${YELLOW}aiconf switch 88code claude --model sonnet${NC}\n"
echo -e "  ${GREEN}3.${NC} 在 Web 界面查看："
echo -e "     ${YELLOW}http://8.148.70.18:7000${NC}\n"

echo -e "${CYAN}备份位置：${NC}$BACKUP_DIR\n"

