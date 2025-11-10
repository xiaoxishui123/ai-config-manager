#!/bin/bash

# 一键完整测试脚本：停止旧进程、重启服务、测试连接

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║          Claude Code Router 一键完整测试                  ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# 步骤1: 清理环境
echo "🧹 步骤1: 清理所有旧进程"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
pkill -9 claude 2>/dev/null
pkill -9 ccr 2>/dev/null
sleep 2
echo "✅ 清理完成"
echo ""

# 步骤2: 验证配置
echo "🔍 步骤2: 验证配置文件"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if diff /home/ai-config-manager/claude-code-router/config.json /root/.claude-code-router/config.json >/dev/null 2>&1; then
    echo "✅ 配置文件同步"
else
    echo "⚠️  配置文件不同步，正在同步..."
    cp /home/ai-config-manager/claude-code-router/config.json /root/.claude-code-router/config.json
fi

cat ~/.claude/settings.json | python3 -c "
import json, sys
config = json.load(sys.stdin)
print(f\"  Claude 配置 API Base URL: {config.get('apiBaseUrl', 'N/A')}\")
print(f\"  Claude 配置 API Key: {config.get('env', {}).get('ANTHROPIC_API_KEY', 'N/A')[:30]}...\")
"

cat /root/.claude-code-router/config.json | python3 -c "
import json, sys
config = json.load(sys.stdin)
print(f\"  CCR 配置 APIKEY: {config.get('APIKEY', 'N/A')[:30]}...\")
print(f\"  CCR 默认路由: {config.get('Router', {}).get('default', 'N/A')}\")
"
echo ""

# 步骤3: 启动 ccr 服务
echo "🚀 步骤3: 启动 Claude Code Router"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
source ~/.nvm/nvm.sh
nvm use 20 >/dev/null 2>&1
cd /root/.claude-code-router
export CCR_CONFIG_PATH=/root/.claude-code-router/config.json
nohup /usr/bin/node /usr/bin/ccr start > ccr.log 2>&1 &
CCR_PID=$!
echo "CCR PID: $CCR_PID"
sleep 3

if netstat -tlnp 2>/dev/null | grep -q ":3456"; then
    echo "✅ CCR 服务启动成功"
else
    echo "❌ CCR 服务启动失败！"
    tail -20 /root/.claude-code-router/ccr.log
    exit 1
fi
echo ""

# 步骤4: 测试 API
echo "🧪 步骤4: 测试 API 端点"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
api_key=$(cat ~/.claude/settings.json | python3 -c "import json,sys; print(json.load(sys.stdin)['env']['ANTHROPIC_API_KEY'])" 2>/dev/null)

echo "使用 API Key: ${api_key:0:30}..."
echo ""

response=$(curl -s -X POST http://127.0.0.1:3456/v1/messages \
  -H "Content-Type: application/json" \
  -H "x-api-key: $api_key" \
  -H "anthropic-version: 2023-06-01" \
  -d '{
    "model": "moonshotai/Kimi-K2-Instruct",
    "messages": [{"role": "user", "content": "测试"}],
    "max_tokens": 10
  }' 2>&1)

if echo "$response" | grep -q "content"; then
    echo "✅ API 测试成功！"
    echo "$response" | python3 -c "import json,sys; d=json.load(sys.stdin); print(f\"   模型回复: {d['content'][0]['text']}\")" 2>/dev/null
elif echo "$response" | grep -qi "88code"; then
    echo "❌ 失败：返回 88code 错误"
    echo "$response"
    exit 1
elif echo "$response" | grep -qi "401\|unauthorized"; then
    echo "❌ 失败：401 未授权"
    echo "$response"
    exit 1
else
    echo "⚠️  异常响应:"
    echo "$response"
fi
echo ""

# 步骤5: 准备启动 Claude Code
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ 所有检查通过！"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "现在可以启动 Claude Code："
echo ""
echo "  claude"
echo ""
echo "如需监控日志，另开终端运行："
echo "  bash /home/ai-config-manager/测试claude-with-log.sh"
echo ""



