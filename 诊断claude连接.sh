#!/bin/bash

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║          Claude Code 连接诊断脚本                         ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# 1. 检查配置文件
echo "📋 1. 检查配置文件内容"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ -f ~/.claude/settings.json ]; then
    echo "✅ ~/.claude/settings.json 存在"
    echo ""
    echo "配置内容："
    cat ~/.claude/settings.json | python3 -m json.tool 2>/dev/null | head -20
    echo ""
    BASE_URL=$(cat ~/.claude/settings.json | python3 -c "import json,sys; print(json.load(sys.stdin).get('apiBaseUrl', 'N/A'))" 2>/dev/null)
    API_KEY=$(cat ~/.claude/settings.json | python3 -c "import json,sys; print(json.load(sys.stdin).get('env', {}).get('ANTHROPIC_API_KEY', 'N/A')[:20])" 2>/dev/null)
    echo "  API Base URL: $BASE_URL"
    echo "  API Key (前20位): $API_KEY..."
else
    echo "❌ ~/.claude/settings.json 不存在！"
fi
echo ""

# 2. 检查环境变量
echo "📋 2. 检查环境变量"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "当前shell环境变量："
env | grep -E "(ANTHROPIC|API)" | sort || echo "  无相关环境变量"
echo ""

# 3. 检查 claude-code-router 服务
echo "📋 3. 检查 claude-code-router 服务"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if netstat -tlnp 2>/dev/null | grep -q ":3456" || ss -tlnp 2>/dev/null | grep -q ":3456"; then
    echo "✅ 端口 3456 正在监听"
    netstat -tlnp 2>/dev/null | grep ":3456" || ss -tlnp 2>/dev/null | grep ":3456"
    
    echo ""
    echo "测试 HTTP 响应："
    response=$(curl -s http://127.0.0.1:3456/ 2>&1)
    if echo "$response" | grep -q "LLMs API"; then
        echo "✅ 服务正常响应: $response"
    else
        echo "⚠️  服务响应异常: $response"
    fi
else
    echo "❌ 端口 3456 未监听！服务未运行"
fi
echo ""

# 4. 测试 API 端点
echo "📋 4. 测试 API 端点 (模拟 Claude Code 请求)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ "$BASE_URL" != "N/A" ]; then
    echo "测试目标: $BASE_URL"
    echo ""
    
    test_response=$(curl -s -X POST $BASE_URL/v1/messages \
      -H "Content-Type: application/json" \
      -H "x-api-key: $API_KEY..." \
      -H "anthropic-version: 2023-06-01" \
      -d '{
        "model": "moonshotai/Kimi-K2-Instruct",
        "messages": [{"role": "user", "content": "测试"}],
        "max_tokens": 10
      }' 2>&1)
    
    if echo "$test_response" | grep -q "88code"; then
        echo "❌ 错误！返回的是 88code 的错误："
        echo "$test_response" | python3 -m json.tool 2>/dev/null || echo "$test_response"
        echo ""
        echo "🔍 这说明请求被路由到了 88code！"
    elif echo "$test_response" | grep -qE "assistant|content"; then
        echo "✅ 成功！正常响应："
        echo "$test_response" | python3 -m json.tool 2>/dev/null | head -15
    else
        echo "⚠️  异常响应："
        echo "$test_response"
    fi
else
    echo "❌ 无法获取 BASE_URL"
fi
echo ""

# 5. 检查 claude-code-router 配置
echo "📋 5. 检查 claude-code-router 上游配置"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ -f /home/.claude-code-router/config.json ]; then
    echo "配置文件: /home/.claude-code-router/config.json"
    echo ""
    echo "默认路由："
    cat /home/.claude-code-router/config.json | python3 -c "
import json, sys
config = json.load(sys.stdin)
router = config.get('Router', {})
print(f\"  default: {router.get('default', 'N/A')}\")
print(f\"  background: {router.get('background', 'N/A')}\")
" 2>/dev/null
    
    echo ""
    echo "Providers:"
    cat /home/.claude-code-router/config.json | python3 -c "
import json, sys
config = json.load(sys.stdin)
for p in config.get('Providers', []):
    print(f\"  - {p['name']}: {p['api_base_url']}\")
    print(f\"    API Key前20位: {p['api_key'][:20]}...\")
" 2>/dev/null
else
    echo "❌ 配置文件不存在"
fi
echo ""

# 6. 检查进程
echo "📋 6. 检查运行的进程"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "claude 进程："
ps aux | grep "[c]laude" | head -5 || echo "  无 claude 进程"
echo ""
echo "ccr 进程："
ps aux | grep "[c]cr" | head -3 || echo "  无 ccr 进程"
echo ""

# 7. Web 控制台状态
echo "📋 7. Web 控制台当前配置"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ -f /root/.ai-configs/claude/claude-code-router.json ]; then
    echo "Web控制台保存的 claude-code-router 配置："
    cat /root/.ai-configs/claude/claude-code-router.json | python3 -m json.tool 2>/dev/null | head -15
else
    echo "❌ Web控制台配置不存在"
fi
echo ""

# 8. 总结诊断
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                    诊断总结                               ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# 检查是否一致
if [ "$BASE_URL" == "http://127.0.0.1:3456" ]; then
    echo "✅ 配置文件指向: claude-code-router (127.0.0.1:3456)"
else
    echo "⚠️  配置文件指向: $BASE_URL"
fi

if netstat -tlnp 2>/dev/null | grep -q ":3456" || ss -tlnp 2>/dev/null | grep -q ":3456"; then
    echo "✅ claude-code-router 服务运行中"
else
    echo "❌ claude-code-router 服务未运行"
fi

echo ""
echo "💡 建议操作："
echo ""
if ! netstat -tlnp 2>/dev/null | grep -q ":3456" && ! ss -tlnp 2>/dev/null | grep -q ":3456"; then
    echo "1. 启动 claude-code-router 服务："
    echo "   ccr-start-fixed"
    echo ""
fi
echo "2. 如果仍然出现 88code 错误，可能是 claude-code-router 的上游配置问题"
echo "   需要检查 siliconflow 的 API 密钥是否正确"
echo ""
echo "3. 或者直接切换到其他代理："
echo "   cd /home/ai-config-manager"
    bash config-manager.sh switch agentrouter-config claude"
echo ""

