#!/bin/bash

# AI 配置管理器 - 安装脚本

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}  AI 配置管理器 - 安装向导${NC}"
echo -e "${BLUE}================================${NC}\n"

# 1. 添加执行权限
echo -e "${YELLOW}[1/3]${NC} 添加执行权限..."
chmod +x /home/ai-config-manager/config-manager.sh
echo -e "${GREEN}✓${NC} 完成\n"

# 2. 检测 shell 类型
echo -e "${YELLOW}[2/3]${NC} 检测 Shell 环境..."
if [ -n "$ZSH_VERSION" ]; then
    SHELL_RC="$HOME/.zshrc"
    SHELL_NAME="Zsh"
elif [ -n "$BASH_VERSION" ]; then
    SHELL_RC="$HOME/.bashrc"
    SHELL_NAME="Bash"
else
    SHELL_RC="$HOME/.profile"
    SHELL_NAME="Shell"
fi
echo -e "${GREEN}✓${NC} 检测到: $SHELL_NAME ($SHELL_RC)\n"

# 3. 添加别名
echo -e "${YELLOW}[3/3]${NC} 配置别名..."

# 检查别名是否已存在
if grep -q "alias aiconf=" "$SHELL_RC" 2>/dev/null; then
    echo -e "${YELLOW}!${NC} 别名已存在,跳过添加"
else
    cat >> "$SHELL_RC" << 'EOF'

# AI 配置管理器别名
alias aiconf='/home/ai-config-manager/config-manager.sh'
EOF
    echo -e "${GREEN}✓${NC} 已添加别名到 $SHELL_RC"
fi

echo -e "\n${BLUE}================================${NC}"
echo -e "${GREEN}安装完成! 🎉${NC}"
echo -e "${BLUE}================================${NC}\n"

echo -e "${YELLOW}接下来的步骤:${NC}\n"
echo -e "1. 重新加载配置:"
echo -e "   ${BLUE}source $SHELL_RC${NC}\n"

echo -e "2. 初始化配置目录:"
echo -e "   ${BLUE}aiconf init${NC}\n"

echo -e "3. 查看使用帮助:"
echo -e "   ${BLUE}aiconf help${NC}\n"

echo -e "${YELLOW}快速示例:${NC}"
echo -e "  aiconf save 我的配置 claude   # 保存配置"
echo -e "  aiconf list                   # 列出配置"
echo -e "  aiconf switch 我的配置 claude # 切换配置\n"

echo -e "${GREEN}祝使用愉快! 🚀${NC}\n"

