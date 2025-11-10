#!/bin/bash

# =============================================================================
# AI配置管理器 - 一键验证配置脚本
# =============================================================================
# 功能: 验证所有代理配置是否正确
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
LOG_FILE="/tmp/ai-config-验证报告-$(date +%Y%m%d-%H%M%S).log"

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
echo "AI配置管理器 - 一键验证配置" > "$LOG_FILE"
echo "验证时间: $(date)" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"

print_title "AI配置管理器 - 配置验证"

echo "📝 验证报告将保存到: $LOG_FILE"
echo ""

# 统计变量
total_checks=0
passed_checks=0
failed_checks=0
warning_checks=0

# =============================================================================
# 检查1: 验证项目目录
# =============================================================================
print_title "1️⃣  检查项目目录结构"
total_checks=$((total_checks + 1))

if [ -d "/home/ai-config-manager" ]; then
    print_success "项目主目录存在: /home/ai-config-manager"
    passed_checks=$((passed_checks + 1))
else
    print_error "项目主目录不存在: /home/ai-config-manager"
    failed_checks=$((failed_checks + 1))
fi

# 检查各代理目录
for dir in "88code-claude" "agentrouter-config" "code-router-config" "claude-code-router"; do
    total_checks=$((total_checks + 1))
    if [ -d "/home/ai-config-manager/$dir" ]; then
        print_success "代理目录存在: $dir"
        passed_checks=$((passed_checks + 1))
    else
        print_error "代理目录不存在: $dir"
        failed_checks=$((failed_checks + 1))
    fi
done

# =============================================================================
# 检查2: 验证配置文件
# =============================================================================
print_title "2️⃣  检查配置文件"

# 88code-claude
total_checks=$((total_checks + 1))
if [ -f "/home/ai-config-manager/88code-claude/env.sh" ]; then
    print_success "88code-claude 配置文件存在"
    
    # 检查API配置
    if grep -q "ANTHROPIC_BASE_URL" "/home/ai-config-manager/88code-claude/env.sh"; then
        print_info "  API地址: $(grep ANTHROPIC_BASE_URL /home/ai-config-manager/88code-claude/env.sh | cut -d'"' -f2)"
    fi
    
    if grep -q "ANTHROPIC_AUTH_TOKEN" "/home/ai-config-manager/88code-claude/env.sh"; then
        token=$(grep ANTHROPIC_AUTH_TOKEN /home/ai-config-manager/88code-claude/env.sh | cut -d'"' -f2)
        print_info "  API密钥: ${token:0:20}..."
    fi
    passed_checks=$((passed_checks + 1))
else
    print_error "88code-claude 配置文件不存在"
    failed_checks=$((failed_checks + 1))
fi

# agentrouter-config
total_checks=$((total_checks + 1))
if [ -f "/home/ai-config-manager/agentrouter-config/setup-env.sh" ]; then
    print_success "agentrouter-config 配置文件存在"
    
    # 检查API配置
    if grep -q "ANTHROPIC_BASE_URL" "/home/ai-config-manager/agentrouter-config/setup-env.sh"; then
        print_info "  API地址: $(grep ANTHROPIC_BASE_URL /home/ai-config-manager/agentrouter-config/setup-env.sh | cut -d'"' -f2)"
    fi
    passed_checks=$((passed_checks + 1))
else
    print_error "agentrouter-config 配置文件不存在"
    failed_checks=$((failed_checks + 1))
fi

# claude-code-router
total_checks=$((total_checks + 1))
if [ -f "/home/ai-config-manager/claude-code-router/config.json" ]; then
    print_success "claude-code-router 配置文件存在"
    
    # 检查配置
    if command -v jq &> /dev/null; then
        port=$(jq -r '.PORT' /home/ai-config-manager/claude-code-router/config.json 2>/dev/null)
        print_info "  服务端口: $port"
        
        default_model=$(jq -r '.Router.default' /home/ai-config-manager/claude-code-router/config.json 2>/dev/null)
        print_info "  默认模型: $default_model"
    else
        print_warning "  未安装jq,无法解析JSON配置"
    fi
    passed_checks=$((passed_checks + 1))
else
    print_error "claude-code-router 配置文件不存在"
    failed_checks=$((failed_checks + 1))
fi

# =============================================================================
# 检查3: 验证启动脚本
# =============================================================================
print_title "3️⃣  检查启动脚本"

scripts=(
    "/home/ai-config-manager/88code-claude/start.sh"
    "/home/ai-config-manager/claude-code-router/start.sh"
    "/home/ai-config-manager/更新别名.sh"
)

for script in "${scripts[@]}"; do
    total_checks=$((total_checks + 1))
    if [ -f "$script" ]; then
        if [ -x "$script" ]; then
            print_success "$(basename $script) - 存在且可执行"
            passed_checks=$((passed_checks + 1))
        else
            print_warning "$(basename $script) - 存在但不可执行"
            print_info "  运行: chmod +x $script"
            warning_checks=$((warning_checks + 1))
        fi
    else
        print_error "$(basename $script) - 不存在"
        failed_checks=$((failed_checks + 1))
    fi
done

# =============================================================================
# 检查4: 验证网络连通性
# =============================================================================
print_title "4️⃣  检查网络连通性"

# 检查88code
total_checks=$((total_checks + 1))
print_info "测试88code.org连通性..."
if curl -s -I -m 5 "https://www.88code.org" > /dev/null 2>&1; then
    print_success "88code.org 网络可达"
    passed_checks=$((passed_checks + 1))
else
    print_warning "88code.org 网络不可达(可能需要代理)"
    warning_checks=$((warning_checks + 1))
fi

# 检查agentrouter
total_checks=$((total_checks + 1))
print_info "测试agentrouter.org连通性..."
if curl -s -I -m 5 "https://agentrouter.org" > /dev/null 2>&1; then
    print_success "agentrouter.org 网络可达"
    passed_checks=$((passed_checks + 1))
else
    print_warning "agentrouter.org 网络不可达(可能需要代理)"
    warning_checks=$((warning_checks + 1))
fi

# 检查claude-code-router端口
total_checks=$((total_checks + 1))
print_info "检查claude-code-router端口(3456)..."
if netstat -tuln 2>/dev/null | grep -q ":3456 "; then
    print_success "claude-code-router 服务正在运行(端口3456)"
    passed_checks=$((passed_checks + 1))
else
    print_warning "claude-code-router 服务未运行"
    print_info "  运行: cd /home/ai-config-manager/claude-code-router && ./start.sh start"
    warning_checks=$((warning_checks + 1))
fi

# =============================================================================
# 检查5: 验证Shell别名
# =============================================================================
print_title "5️⃣  检查Shell别名"

# 检查.bashrc中的别名
if [ -f ~/.bashrc ]; then
    aliases=("88code" "agentrouter-on" "agentrouter-off" "ccr-start" "ccr-stop" "ccr-status")
    
    for alias_name in "${aliases[@]}"; do
        total_checks=$((total_checks + 1))
        if grep -q "alias $alias_name=" ~/.bashrc; then
            print_success "别名已配置: $alias_name"
            passed_checks=$((passed_checks + 1))
        else
            print_warning "别名未配置: $alias_name"
            print_info "  运行: bash /home/ai-config-manager/更新别名.sh"
            warning_checks=$((warning_checks + 1))
        fi
    done
else
    print_error "~/.bashrc 文件不存在"
    failed_checks=$((failed_checks + 1))
fi

# =============================================================================
# 检查6: 验证Claude Code
# =============================================================================
print_title "6️⃣  检查Claude Code安装"

total_checks=$((total_checks + 1))
if command -v claude &> /dev/null; then
    print_success "Claude Code 已安装"
    
    # 获取版本
    version=$(claude --version 2>&1 | grep -oP '\d+\.\d+\.\d+' | head -1)
    if [ -n "$version" ]; then
        print_info "  版本: $version"
    fi
    passed_checks=$((passed_checks + 1))
else
    print_error "Claude Code 未安装"
    print_info "  请访问: https://claude.ai/code"
    failed_checks=$((failed_checks + 1))
fi

# =============================================================================
# 检查7: 验证文档完整性
# =============================================================================
print_title "7️⃣  检查文档完整性"

docs=(
    "/home/ai-config-manager/README.md"
    "/home/ai-config-manager/最佳实践方案.md"
    "/home/ai-config-manager/绕过Cursor完全指南.md"
    "/home/ai-config-manager/快速参考-绕过Cursor.txt"
)

for doc in "${docs[@]}"; do
    total_checks=$((total_checks + 1))
    if [ -f "$doc" ]; then
        print_success "文档存在: $(basename $doc)"
        passed_checks=$((passed_checks + 1))
    else
        print_warning "文档不存在: $(basename $doc)"
        warning_checks=$((warning_checks + 1))
    fi
done

# =============================================================================
# 生成验证报告
# =============================================================================
print_title "📊 验证报告汇总"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${CYAN}验证统计${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "  总检查项: ${BLUE}$total_checks${NC}"
echo -e "  通过: ${GREEN}$passed_checks${NC}"
echo -e "  失败: ${RED}$failed_checks${NC}"
echo -e "  警告: ${YELLOW}$warning_checks${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 写入报告
echo "" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"
echo "验证统计汇总" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"
echo "总检查项: $total_checks" >> "$LOG_FILE"
echo "通过: $passed_checks" >> "$LOG_FILE"
echo "失败: $failed_checks" >> "$LOG_FILE"
echo "警告: $warning_checks" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# 成功率
success_rate=$((passed_checks * 100 / total_checks))
echo -e "成功率: ${GREEN}$success_rate%${NC}"
echo "成功率: $success_rate%" >> "$LOG_FILE"
echo ""

# 结论
if [ $failed_checks -eq 0 ]; then
    if [ $warning_checks -eq 0 ]; then
        print_success "🎉 所有检查通过!配置完美!"
        echo "结论: 所有检查通过,配置完美!" >> "$LOG_FILE"
    else
        print_warning "⚠️  基本配置正常,但有 $warning_checks 个警告项"
        echo "结论: 基本配置正常,但有警告项" >> "$LOG_FILE"
    fi
else
    print_error "❌ 发现 $failed_checks 个严重问题,需要修复"
    echo "结论: 发现严重问题,需要修复" >> "$LOG_FILE"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${CYAN}下一步建议${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ $failed_checks -eq 0 ]; then
    echo "✅ 1. 配置验证通过,可以进行模型测试"
    echo "   bash /home/ai-config-manager/测试所有代理.sh"
    echo ""
    echo "✅ 2. 或直接开始使用"
    echo "   88code  # 最简单"
    echo ""
else
    echo "❌ 请先修复上述问题,然后重新验证"
    echo "   bash /home/ai-config-manager/一键验证配置.sh"
    echo ""
fi

if [ $warning_checks -gt 0 ]; then
    echo "⚠️  建议处理警告项:"
    echo "   - 更新Shell别名: bash /home/ai-config-manager/更新别名.sh"
    echo "   - 启动路由服务: ccr-start"
    echo ""
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📝 详细报告已保存到: $LOG_FILE"
echo ""

# 退出码
if [ $failed_checks -eq 0 ]; then
    exit 0
else
    exit 1
fi

