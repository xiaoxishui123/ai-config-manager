#!/bin/bash

# =============================================================================
# AI配置管理器 - 测试所有代理脚本
# =============================================================================
# 功能: 测试每个代理的连通性和模型响应
# 版本: 1.0
# =============================================================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# 日志文件
LOG_FILE="/tmp/ai-config-测试报告-$(date +%Y%m%d-%H%M%S).log"

# 打印函数
print_title() {
    echo ""
    echo -e "${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
    echo "✅ $1" >> "$LOG_FILE"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
    echo "❌ $1" >> "$LOG_FILE"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
    echo "⚠️  $1" >> "$LOG_FILE"
}

print_info() {
    echo -e "${CYAN}ℹ️  $1${NC}"
    echo "ℹ️  $1" >> "$LOG_FILE"
}

# 初始化
echo "AI配置管理器 - 代理测试报告" > "$LOG_FILE"
echo "测试时间: $(date)" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"

print_title "AI配置管理器 - 代理测试"

echo "📝 测试报告将保存到: $LOG_FILE"
echo ""

print_warning "重要提示: 本脚本只测试配置连通性,不启动Claude Code"
print_info "实际模型验证需要在独立SSH终端手动测试"
echo ""

# 统计变量
total_tests=0
passed_tests=0
failed_tests=0

# =============================================================================
# 测试1: 88code-claude
# =============================================================================
print_title "1️⃣  测试 88code-claude"

total_tests=$((total_tests + 1))

# 检查配置文件
if [ ! -f "/home/ai-config-manager/88code-claude/env.sh" ]; then
    print_error "配置文件不存在"
    failed_tests=$((failed_tests + 1))
else
    # 读取配置
    source /home/ai-config-manager/88code-claude/env.sh > /dev/null 2>&1
    
    print_info "API地址: $ANTHROPIC_BASE_URL"
    print_info "API密钥: ${ANTHROPIC_AUTH_TOKEN:0:20}..."
    
    # 测试网络连通性
    print_info "测试API连通性..."
    
    if curl -s -I -m 10 "$ANTHROPIC_BASE_URL" > /dev/null 2>&1; then
        print_success "88code API 可达"
        print_info "  使用命令: 88code"
        print_info "  预期模型: Claude系列(由88code提供)"
        passed_tests=$((passed_tests + 1))
    else
        print_error "88code API 不可达"
        print_warning "  可能原因: 网络问题或API地址变更"
        failed_tests=$((failed_tests + 1))
    fi
    
    # 清除环境变量
    unset ANTHROPIC_BASE_URL
    unset ANTHROPIC_AUTH_TOKEN
fi

# =============================================================================
# 测试2: agentrouter-config
# =============================================================================
print_title "2️⃣  测试 agentrouter-config"

total_tests=$((total_tests + 1))

# 检查配置文件
if [ ! -f "/home/ai-config-manager/agentrouter-config/setup-env.sh" ]; then
    print_error "配置文件不存在"
    failed_tests=$((failed_tests + 1))
else
    # 读取配置
    source /home/ai-config-manager/agentrouter-config/setup-env.sh > /dev/null 2>&1
    
    print_info "API地址: $ANTHROPIC_BASE_URL"
    print_info "API密钥: ${ANTHROPIC_AUTH_TOKEN:0:20}..."
    
    # 测试网络连通性
    print_info "测试API连通性..."
    
    if curl -s -I -m 10 "$ANTHROPIC_BASE_URL" > /dev/null 2>&1; then
        print_success "agentrouter API 可达"
        print_info "  使用命令: agentrouter-on && claude"
        print_info "  预期模型: Claude系列(由agentrouter提供)"
        passed_tests=$((passed_tests + 1))
    else
        print_error "agentrouter API 不可达"
        print_warning "  可能原因: 网络问题或API地址变更"
        failed_tests=$((failed_tests + 1))
    fi
    
    # 清除环境变量
    unset ANTHROPIC_BASE_URL
    unset ANTHROPIC_AUTH_TOKEN
    unset ANTHROPIC_API_KEY
fi

# =============================================================================
# 测试3: claude-code-router
# =============================================================================
print_title "3️⃣  测试 claude-code-router"

total_tests=$((total_tests + 1))

# 检查配置文件
if [ ! -f "/home/ai-config-manager/claude-code-router/config.json" ]; then
    print_error "配置文件不存在"
    failed_tests=$((failed_tests + 1))
else
    print_info "读取配置..."
    
    # 检查服务状态
    if netstat -tuln 2>/dev/null | grep -q ":3456 "; then
        print_success "claude-code-router 服务正在运行(端口3456)"
        
        # 测试本地服务
        print_info "测试本地服务..."
        if curl -s -m 5 "http://127.0.0.1:3456" > /dev/null 2>&1; then
            print_success "本地服务响应正常"
            
            # 显示配置信息
            if command -v jq &> /dev/null; then
                default_route=$(jq -r '.Router.default' /home/ai-config-manager/claude-code-router/config.json)
                print_info "  默认路由: $default_route"
                
                providers=$(jq -r '.Providers[].name' /home/ai-config-manager/claude-code-router/config.json | tr '\n' ', ')
                print_info "  可用提供商: ${providers%,}"
            fi
            
            print_info "  使用方法:"
            print_info "    1. 设置环境变量"
            print_info "       export ANTHROPIC_API_KEY=\"密钥\""
            print_info "       export ANTHROPIC_BASE_URL=\"http://127.0.0.1:3456\""
            print_info "    2. 启动: claude"
            print_info "  预期模型: Kimi-K2-Instruct(默认)"
            
            passed_tests=$((passed_tests + 1))
        else
            print_error "本地服务无响应"
            failed_tests=$((failed_tests + 1))
        fi
    else
        print_warning "claude-code-router 服务未运行"
        print_info "  启动命令: ccr-start"
        print_info "  或: cd /home/ai-config-manager/claude-code-router && ./start.sh start"
        failed_tests=$((failed_tests + 1))
    fi
fi

# =============================================================================
# 生成测试报告
# =============================================================================
print_title "📊 测试报告汇总"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${CYAN}测试统计${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "  总测试项: ${BLUE}$total_tests${NC}"
echo -e "  通过: ${GREEN}$passed_tests${NC}"
echo -e "  失败: ${RED}$failed_tests${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 写入报告
echo "" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"
echo "测试统计汇总" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"
echo "总测试项: $total_tests" >> "$LOG_FILE"
echo "通过: $passed_tests" >> "$LOG_FILE"
echo "失败: $failed_tests" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# 成功率
if [ $total_tests -gt 0 ]; then
    success_rate=$((passed_tests * 100 / total_tests))
    echo -e "成功率: ${GREEN}$success_rate%${NC}"
    echo "成功率: $success_rate%" >> "$LOG_FILE"
fi
echo ""

# 结论
if [ $failed_tests -eq 0 ]; then
    print_success "🎉 所有代理测试通过!"
    echo "结论: 所有代理测试通过" >> "$LOG_FILE"
else
    print_warning "⚠️  有 $failed_tests 个代理测试失败"
    echo "结论: 有代理测试失败" >> "$LOG_FILE"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${CYAN}下一步 - 手动验证模型${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "⚠️  重要: 以下步骤必须在独立SSH终端执行(不是Cursor集成终端!)"
echo ""

if grep -q "✅" <<< "$(grep "88code API 可达" $LOG_FILE)"; then
    echo "1️⃣  测试 88code-claude:"
    echo "   88code"
    echo "   # 在Claude Code中问: 你好,请介绍一下你自己"
    echo "   # 应该收到Claude的响应"
    echo ""
fi

if grep -q "✅" <<< "$(grep "agentrouter API 可达" $LOG_FILE)"; then
    echo "2️⃣  测试 agentrouter-config:"
    echo "   agentrouter-on"
    echo "   claude"
    echo "   # 在Claude Code中问: 你好,请介绍一下你自己"
    echo "   # 应该收到Claude的响应"
    echo ""
fi

if grep -q "✅" <<< "$(grep "claude-code-router 服务正在运行" $LOG_FILE)" || \
   grep -q "✅" <<< "$(grep "本地服务响应正常" $LOG_FILE)"; then
    echo "3️⃣  测试 claude-code-router:"
    echo "   export ANTHROPIC_API_KEY=\"sk-whiqhcrowdhgoecvpqegixemvikemtwbmsaykigwvfmkxluw\""
    echo "   export ANTHROPIC_BASE_URL=\"http://127.0.0.1:3456\""
    echo "   claude"
    echo "   # 在Claude Code中问: 你是由哪个公司开发的?"
    echo "   # 应该回答\"月之暗面\"(Kimi-K2模型)"
    echo ""
    echo "   # 查看路由日志:"
    echo "   tail -f /home/ai-config-manager/claude-code-router/ccr.log"
    echo ""
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${CYAN}模型验证方法${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "在Claude Code中提问,根据回答判断模型:"
echo ""
echo "问题: 你是由哪个公司或组织开发的?"
echo ""
echo "预期回答:"
echo "  • 88code-claude → 提到\"Anthropic\"公司"
echo "  • agentrouter-config → 提到\"Anthropic\"公司"
echo "  • claude-code-router → 提到\"月之暗面\"(Kimi)或\"Anthropic\"(Claude)"
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📝 详细报告已保存到: $LOG_FILE"
echo ""

# 退出码
if [ $failed_tests -eq 0 ]; then
    exit 0
else
    exit 1
fi

