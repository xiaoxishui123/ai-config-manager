#!/bin/bash
# 切换到 Claude Code Router 配置

echo "🔄 正在切换到 Claude Code Router..."

# 备份当前配置
cp ~/.claude/settings.json ~/.claude/settings.json.backup.$(date +%Y%m%d_%H%M%S)

# 写入新配置
cat > ~/.claude/settings.json << 'EOF'
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "env": {
    "ANTHROPIC_API_KEY": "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",
    "ANTHROPIC_BASE_URL": "http://localhost:3456/v1",
    "ANTHROPIC_DEFAULT_MODEL": "claude-sonnet-4-5-20250929",
    "ANTHROPIC_MODEL": "claude-sonnet-4-5-20250929"
  },
  "apiBaseUrl": "http://localhost:3456/v1",
  "permissions": {
    "allow": [
      "Bash",
      "BashOutput",
      "Edit",
      "Glob",
      "Grep",
      "Read",
      "Write"
    ],
    "deny": [],
    "ask": []
  }
}
EOF

echo "✅ 配置已切换到 Claude Code Router"
echo ""
echo "📋 当前配置："
echo "  API 地址: http://localhost:3456/v1"
echo "  路由器: 本地智能路由"
echo "  提供商: OpenRouter + SiliconFlow"
echo ""
echo "🔍 验证配置..."
curl -s http://localhost:3456/health > /dev/null && echo "✅ Router 运行正常" || echo "❌ Router 未运行"
echo ""
echo "🚀 现在可以重启 Claude Code 使用新配置"
