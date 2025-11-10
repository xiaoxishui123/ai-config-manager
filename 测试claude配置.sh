#!/bin/bash

# ========================================
# Claude Code 配置测试脚本
# ========================================
# 作者: AI 助手
# 创建时间: 2025-11-09
# 用途: 测试 Claude Code 配置是否正确

echo "🔍 Claude Code 配置测试工具"
echo "========================================"
echo ""

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 测试1: 检查 claude-code-router 服务
echo "📋 测试1: claude-code-router 服务状态"
if curl -s http://127.0.0.1:3456 >/dev/null 2>&1; then
    echo -e "${GREEN}✅ claude-code-router 服务正常运行${NC}"
    echo "   URL: http://127.0.0.1:3456"
else
    echo -e "${RED}❌ claude-code-router 服务未运行${NC}"
    echo "   请运行: bash /home/.claude-code-router/start-fixed.sh start"
fi
echo ""

# 测试2: 检查环境变量
echo "📋 测试2: 环境变量配置"
if [ -n "$ANTHROPIC_BASE_URL" ]; then
    echo -e "${GREEN}✅ ANTHROPIC_BASE_URL 已设置${NC}"
    echo "   值: $ANTHROPIC_BASE_URL"
else
    echo -e "${YELLOW}⚠️  ANTHROPIC_BASE_URL 未设置${NC}"
    echo "   建议: export ANTHROPIC_BASE_URL=\"http://127.0.0.1:3456\""
fi

if [ -n "$ANTHROPIC_API_KEY" ]; then
    echo -e "${GREEN}✅ ANTHROPIC_API_KEY 已设置${NC}"
    echo "   值: ${ANTHROPIC_API_KEY:0:25}..."
else
    echo -e "${YELLOW}⚠️  ANTHROPIC_API_KEY 未设置${NC}"
    echo "   建议: export ANTHROPIC_API_KEY=\"sk-or-v1-...\""
fi

if [ -n "$ANTHROPIC_MODEL" ]; then
    echo -e "${GREEN}✅ ANTHROPIC_MODEL 已设置${NC}"
    echo "   值: $ANTHROPIC_MODEL"
else
    echo -e "${YELLOW}⚠️  ANTHROPIC_MODEL 未设置${NC}"
    echo "   建议: export ANTHROPIC_MODEL=\"moonshotai/Kimi-K2-Instruct\""
fi
echo ""

# 测试3: 检查 Claude CLI
echo "📋 测试3: Claude CLI 安装"
if command -v claude &> /dev/null; then
    claude_version=$(claude --version 2>&1 || echo "unknown")
    echo -e "${GREEN}✅ Claude CLI 已安装${NC}"
    echo "   版本: $claude_version"
else
    echo -e "${RED}❌ Claude CLI 未安装${NC}"
fi
echo ""

# 测试4: 检查 CC-Switch 配置
echo "📋 测试4: CC-Switch 配置文件"
if [ -f ~/.ai-configs/claude/claude-code-router.json ]; then
    echo -e "${GREEN}✅ CC-Switch claude-code-router 配置存在${NC}"
    echo "   位置: ~/.ai-configs/claude/claude-code-router.json"
    
    # 提取配置信息
    base_url=$(cat ~/.ai-configs/claude/claude-code-router.json | python3 -c "import sys, json; print(json.load(sys.stdin)['env']['ANTHROPIC_BASE_URL'])" 2>/dev/null || echo "未知")
    model=$(cat ~/.ai-configs/claude/claude-code-router.json | python3 -c "import sys, json; print(json.load(sys.stdin)['env']['ANTHROPIC_MODEL'])" 2>/dev/null || echo "未知")
    echo "   配置的 Base URL: $base_url"
    echo "   配置的 Model: $model"
else
    echo -e "${YELLOW}⚠️  CC-Switch claude-code-router 配置不存在${NC}"
fi
echo ""

# 测试5: API 连接测试
echo "📋 测试5: API 连接测试"
if [ -n "$ANTHROPIC_BASE_URL" ] && [ -n "$ANTHROPIC_API_KEY" ]; then
    echo "正在测试 API 连接..."
    response=$(curl -s -X POST "${ANTHROPIC_BASE_URL}/v1/messages" \
      -H "Content-Type: application/json" \
      -H "x-api-key: ${ANTHROPIC_API_KEY}" \
      -H "anthropic-version: 2023-06-01" \
      -d '{
        "model": "moonshotai/Kimi-K2-Instruct",
        "messages": [{"role": "user", "content": "test"}],
        "max_tokens": 5
      }' 2>&1)
    
    if echo "$response" | grep -q '"id"'; then
        echo -e "${GREEN}✅ API 连接测试成功${NC}"
        echo "   响应: $(echo $response | python3 -c 'import sys, json; d=json.load(sys.stdin); print(d.get("model", "unknown"))' 2>/dev/null || echo 'OK')"
    else
        echo -e "${RED}❌ API 连接测试失败${NC}"
        echo "   错误: ${response:0:100}..."
    fi
else
    echo -e "${YELLOW}⚠️  跳过 API 测试（环境变量未设置）${NC}"
fi
echo ""

# 总结
echo "========================================"
echo "📊 测试总结"
echo "========================================"

# 判断配置状态
if curl -s http://127.0.0.1:3456 >/dev/null 2>&1 && \
   [ -n "$ANTHROPIC_BASE_URL" ] && \
   [ -n "$ANTHROPIC_API_KEY" ] && \
   command -v claude &> /dev/null; then
    echo -e "${GREEN}🎉 所有测试通过！配置正确！${NC}"
    echo ""
    echo "💡 使用建议:"
    echo "   • 直接运行: claude"
    echo "   • 或使用启动脚本: bash /home/ai-config-manager/启动claude-with-ccr.sh"
else
    echo -e "${YELLOW}⚠️  存在配置问题${NC}"
    echo ""
    echo "💡 修复建议:"
    
    if ! curl -s http://127.0.0.1:3456 >/dev/null 2>&1; then
        echo "   1. 启动 claude-code-router:"
        echo "      bash /home/.claude-code-router/start-fixed.sh start"
    fi
    
    if [ -z "$ANTHROPIC_BASE_URL" ] || [ -z "$ANTHROPIC_API_KEY" ]; then
        echo "   2. 使用启动脚本（会自动设置环境变量）:"
        echo "      bash /home/ai-config-manager/启动claude-with-ccr.sh"
    fi
    
    echo "   3. 或者在 CC-Switch 界面重新启用配置:"
    echo "      http://8.148.70.18:7000/"
fi

echo ""
echo "📚 详细文档: /home/ai-config-manager/CC-Switch使用问题解决方案.md"
echo "========================================"

