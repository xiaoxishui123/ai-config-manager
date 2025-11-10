#!/bin/bash

# Code Router 平台 Claude Code 快速配置脚本
# 使用方法: bash setup-code-router.sh "你的API密钥"

echo "================================================"
echo "  Code Router 平台 Claude Code 配置工具"
echo "================================================"
echo ""

# 检查参数
if [ -z "$1" ]; then
    echo "❌ 错误: 缺少API密钥参数"
    echo ""
    echo "使用方法:"
    echo "  bash setup-code-router.sh \"你的API密钥\""
    echo ""
    echo "示例:"
    echo "  bash setup-code-router.sh \"sk-xxxxxx\""
    echo ""
    exit 1
fi

API_KEY="$1"
CONFIG_DIR="$HOME/.claude"
CONFIG_FILE="$CONFIG_DIR/settings.json"

# 创建配置目录
echo "📁 创建配置目录..."
mkdir -p "$CONFIG_DIR"

# 备份现有配置
if [ -f "$CONFIG_FILE" ]; then
    BACKUP_FILE="$CONFIG_FILE.backup.$(date +%Y%m%d_%H%M%S)"
    echo "💾 备份现有配置到: $BACKUP_FILE"
    cp "$CONFIG_FILE" "$BACKUP_FILE"
fi

# 创建新配置文件
echo "✍️  写入配置文件..."
cat > "$CONFIG_FILE" << EOF
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.codemirror.codes/",
    "ANTHROPIC_AUTH_TOKEN": "$API_KEY"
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
  }
}
EOF

echo ""
echo "✅ 配置完成！"
echo ""
echo "配置文件位置: $CONFIG_FILE"
echo "API端点: https://api.codemirror.codes/"
echo ""
echo "================================================"
echo "  验证安装"
echo "================================================"
echo ""

# 验证Claude Code是否安装
if command -v claude &> /dev/null; then
    echo "✅ Claude Code 已安装"
    claude -v
    echo ""
    echo "================================================"
    echo "  开始使用"
    echo "================================================"
    echo ""
    echo "现在你可以使用以下命令:"
    echo ""
    echo "  claude              # 启动交互式会话"
    echo "  claude --help       # 查看帮助"
    echo "  claude --continue   # 继续上次对话"
    echo ""
    echo "📖 详细使用指南: /home/Code-Router配置指南.md"
    echo ""
else
    echo "⚠️  未检测到 Claude Code"
    echo ""
    echo "请先安装 Claude Code:"
    echo "  npm install -g @anthropic-ai/claude-code"
    echo ""
fi

echo "================================================"
echo "  配置完成 🎉"
echo "================================================"

