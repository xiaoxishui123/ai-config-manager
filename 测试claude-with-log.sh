#!/bin/bash

# 实时监控claude与ccr的交互日志

LOG_FILE=$(ls -t /root/.claude-code-router/logs/*.log 2>/dev/null | head -1)

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║          Claude Code 实时测试与日志监控                   ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""
echo "最新日志: $LOG_FILE"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "开始监控日志（Ctrl+C 停止）..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 实时显示日志，带解析
tail -f "$LOG_FILE" 2>/dev/null | while read -r line; do
    # 尝试解析 JSON
    if echo "$line" | python3 -c "
import json, sys
try:
    data = json.loads(sys.stdin.read())
    
    # 解析请求
    if 'req' in data and 'url' in data['req']:
        print(f\"\\n📥 收到请求: {data['req']['method']} {data['req']['url']}\")
        if 'body' in data:
            print(f\"   请求体: {data['body']}\")
    
    # 解析响应
    if 'res' in data:
        status = data['res'].get('statusCode', 'N/A')
        time = data.get('responseTime', 0)
        if status == 200:
            print(f\"✅ 响应: {status} ({time:.1f}ms)\")
        elif status == 401:
            print(f\"❌ 认证失败: {status}\")
        else:
            print(f\"⚠️  响应: {status} ({time:.1f}ms)\")
    
    # 解析错误
    if 'err' in data:
        err = data['err']
        print(f\"🔴 错误: {err.get('message', 'Unknown')}\")
        if '88code' in str(err):
            print(f\"   ⚠️  包含 88code 错误！\")
    
    # 解析最终请求
    if data.get('msg') == 'final request':
        print(f\"   → 转发到: {data.get('requestUrl', 'N/A')}\")
        headers = data.get('headers', {})
        if 'authorization' in headers:
            auth = headers['authorization']
            print(f\"   → API Key: {auth[:30]}...\")

except:
    pass
" 2>/dev/null; then
        :
    else
        # 如果不是JSON，直接显示
        if echo "$line" | grep -qiE "error|401|88code"; then
            echo "⚠️  $line"
        fi
    fi
done



