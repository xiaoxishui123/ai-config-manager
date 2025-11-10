#!/bin/bash
# 测试通过Cursor配置禁用OAuth注入

echo "════════════════════════════════════════════════════"
echo "  测试Cursor配置 - 尝试禁用OAuth注入"
echo "════════════════════════════════════════════════════"
echo ""

echo "📋 准备测试配置..."
echo ""

# 确保目录存在
mkdir -p .vscode
mkdir -p ~/.cursor-server/data/User

echo "方案1: 工作区级别配置 (.vscode/settings.json)"
echo "────────────────────────────────────────────────────"
cat > .vscode/settings.json << 'EOF'
{
  "// 禁用终端环境继承（关键配置）": "",
  "terminal.integrated.inheritEnv": false,
  
  "// 自定义终端环境变量": "",
  "terminal.integrated.env.linux": {
    "ANTHROPIC_API_KEY": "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",
    "ANTHROPIC_BASE_URL": "http://127.0.0.1:3456",
    "DISABLE_OAUTH": "1",
    "CLAUDE_DISABLE_OAUTH": "1",
    "ANTHROPIC_DISABLE_OAUTH": "1"
  },
  
  "// 尝试禁用Claude功能（如果可用）": "",
  "claude.enabled": false,
  "claude.disableOAuth": true,
  
  "// 尝试禁用AI功能": "",
  "ai.enabled": false,
  "cursor.cpp.disabledLanguages": ["*"]
}
EOF

echo "✅ 已创建: .vscode/settings.json"
echo ""

echo "方案2: 用户级别配置 (~/.cursor-server/data/User/settings.json)"
echo "────────────────────────────────────────────────────"
cat > ~/.cursor-server/data/User/settings.json << 'EOF'
{
  "terminal.integrated.inheritEnv": false,
  "terminal.integrated.env.linux": {
    "ANTHROPIC_API_KEY": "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",
    "ANTHROPIC_BASE_URL": "http://127.0.0.1:3456",
    "DISABLE_OAUTH": "1"
  }
}
EOF

echo "✅ 已创建: ~/.cursor-server/data/User/settings.json"
echo ""

echo "方案3: 添加到~/.bashrc (终端启动时自动设置)"
echo "────────────────────────────────────────────────────"

# 检查是否已存在
if grep -q "# Cursor OAuth Override" ~/.bashrc 2>/dev/null; then
    echo "⚠️  配置已存在，跳过添加"
else
    cat >> ~/.bashrc << 'EOF'

# Cursor OAuth Override - 强制使用自定义配置
if [ -n "$CURSOR_AGENT" ]; then
    export ANTHROPIC_API_KEY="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"
    export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
    export DISABLE_OAUTH=1
fi
EOF
    echo "✅ 已添加到 ~/.bashrc"
fi
echo ""

echo "════════════════════════════════════════════════════"
echo "  📝 测试步骤"
echo "════════════════════════════════════════════════════"
echo ""
echo "1️⃣  完全退出Cursor IDE"
echo ""
echo "2️⃣  重新打开Cursor"
echo ""
echo "3️⃣  在Cursor集成终端中运行："
echo "    source ~/.bashrc"
echo "    env | grep ANTHROPIC"
echo ""
echo "4️⃣  启动Claude Code："
echo "    claude"
echo ""
echo "5️⃣  验证是否生效："
echo "    问：你是由哪个公司开发的？"
echo "    预期回答：月之暗面 / Moonshot AI"
echo ""
echo "════════════════════════════════════════════════════"
echo "  📊 预期结果"
echo "════════════════════════════════════════════════════"
echo ""
echo "✅ 如果配置生效："
echo "   - 环境变量正确设置"
echo "   - Claude Code使用claude-code-router"
echo "   - 回答\"月之暗面\"或\"Moonshot AI\""
echo ""
echo "❌ 如果配置无效（很可能）："
echo "   - OAuth仍被注入"
echo "   - Claude Code使用Anthropic官方API"
echo "   - 回答\"Anthropic\""
echo ""
echo "💡 如果失败："
echo "   使用独立SSH终端（100%可靠）："
echo "   bash /home/ai-config-manager/claude-force-config.sh"
echo ""
echo "════════════════════════════════════════════════════"
echo "  🎯 配置文件位置"
echo "════════════════════════════════════════════════════"
echo ""
echo "工作区配置: $(pwd)/.vscode/settings.json"
echo "用户配置: ~/.cursor-server/data/User/settings.json"
echo "Shell配置: ~/.bashrc"
echo ""

# 显示当前配置
echo "════════════════════════════════════════════════════"
echo "  📄 当前工作区配置内容"
echo "════════════════════════════════════════════════════"
echo ""
cat .vscode/settings.json
echo ""

echo "✅ 配置准备完成！请按照上述步骤测试。"
echo ""


