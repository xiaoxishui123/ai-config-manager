#!/bin/bash
# 切换到 Code Router 简单中转配置

echo "🔄 正在切换到 Code Router 简单中转..."

# 备份当前配置
cp ~/.claude/settings.json ~/.claude/settings.json.backup.$(date +%Y%m%d_%H%M%S)

# 写入新配置
cat > ~/.claude/settings.json << 'EOF'
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "sk-836WBTQ6cv4uZKlZONTBOEoYEKfYyQCgcjl7XS3edNsPZr9o",
    "ANTHROPIC_API_KEY": "sk-836WBTQ6cv4uZKlZONTBOEoYEKfYyQCgcjl7XS3edNsPZr9o",
    "ANTHROPIC_BASE_URL": "https://api.codemirror.codes/",
    "ANTHROPIC_DEFAULT_MODEL": "claude-sonnet-4-5-20250929",
    "ANTHROPIC_MODEL": "claude-sonnet-4-5-20250929"
  },
  "apiBaseUrl": "https://api.codemirror.codes/",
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

echo "✅ 配置已切换到 Code Router"
echo ""
echo "📋 当前配置："
echo "  API 地址: https://api.codemirror.codes/"
echo "  类型: 直连中转"
echo "  额度: 无限额度，永不过期"
echo ""
echo "🔍 验证配置..."
http_code=$(curl -s -o /dev/null -w "%{http_code}" -X POST "https://api.codemirror.codes/v1/messages" \
  -H "x-api-key: sk-836WBTQ6cv4uZKlZONTBOEoYEKfYyQCgcjl7XS3edNsPZr9o" \
  -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model": "claude-sonnet-4-5-20250929", "max_tokens": 10, "messages": [{"role": "user", "content": "test"}]}' \
  --connect-timeout 5)

if [ "$http_code" = "200" ]; then
  echo "✅ API 连接正常"
else
  echo "⚠️  API 返回状态码: $http_code"
fi

echo ""
echo "🚀 现在可以重启 Claude Code 使用新配置"
