#!/bin/bash

# =============================================================================
# AI配置管理器 - 任务完成清理脚本
# =============================================================================
# 功能: 清理临时文件和测试报告
# 版本: 1.0
# =============================================================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

print_title() {
    echo ""
    echo -e "${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_info() {
    echo -e "${CYAN}ℹ️  $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_title "AI配置管理器 - 任务完成清理"

echo "本脚本将清理以下临时文件:"
echo ""

# 定义要清理的临时文件列表
TEMP_FILES=(
    # 临时测试报告
    "/tmp/ai-config-验证报告-*.log"
    "/tmp/ai-config-测试报告-*.log"
    "/tmp/claude-quick-start.txt"
    "/tmp/start-claude-with-router.sh"
    "/tmp/ultimate-test.sh"
    
    # 旧的诊断报告(已被新文档取代)
    "/home/ai-config-manager/问题诊断报告.md"
    "/home/ai-config-manager/模型身份验证报告.md"
    "/home/ai-config-manager/深度诊断最终报告.md"
    
    # 中间过程文件(不再需要)
    "/home/ai-config-manager/强制切换到claude-code-router.sh"
    "/home/ai-config-manager/验证修复.sh"
    
    # 旧的分析文档(已整合到新文档)
    "/home/ai-config-manager/为什么Cursor不是拦截.md"
    "/home/ai-config-manager/根本原因和解决方案.md"
    "/home/ai-config-manager/最终解决方案.md"
)

# 显示将要删除的文件
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${CYAN}准备清理的文件:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

found_files=()
for pattern in "${TEMP_FILES[@]}"; do
    # 处理通配符
    if [[ "$pattern" == *"*"* ]]; then
        for file in $pattern; do
            if [ -f "$file" ]; then
                found_files+=("$file")
                echo "  📄 $(basename $file)"
            fi
        done
    else
        if [ -f "$pattern" ]; then
            found_files+=("$pattern")
            echo "  📄 $(basename $pattern)"
        fi
    fi
done

if [ ${#found_files[@]} -eq 0 ]; then
    echo "  (没有找到临时文件)"
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 保留的重要文件
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}将保留的核心文档:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ✅ README.md - 项目主文档"
echo "  ✅ 最佳实践方案.md - 最佳实践指南"
echo "  ✅ 绕过Cursor完全指南.md - 详细使用指南"
echo "  ✅ 快速参考-绕过Cursor.txt - 速查卡片"
echo "  ✅ 绕过Cursor配置指南.sh - 交互式工具"
echo "  ✅ 一键验证配置.sh - 配置验证脚本"
echo "  ✅ 测试所有代理.sh - 代理测试脚本"
echo "  ✅ Cursor配置分析报告.md - 分析报告"
echo "  ✅ 已为您准备-绕过Cursor资源清单.md - 资源清单"
echo "  ✅ 四大代理配置目录"
echo "  ✅ 所有管理脚本"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ ${#found_files[@]} -eq 0 ]; then
    print_info "没有需要清理的临时文件"
    exit 0
fi

# 确认删除
echo -e "${YELLOW}是否确认清理这些临时文件? (y/N)${NC}"
read -r confirmation

if [[ ! "$confirmation" =~ ^[Yy]$ ]]; then
    print_warning "清理已取消"
    exit 0
fi

echo ""
print_title "开始清理"

# 执行清理
deleted_count=0
for file in "${found_files[@]}"; do
    if [ -f "$file" ]; then
        rm -f "$file"
        if [ $? -eq 0 ]; then
            print_success "已删除: $(basename $file)"
            ((deleted_count++))
        else
            print_error "删除失败: $file"
        fi
    fi
done

echo ""
print_title "清理完成"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${CYAN}清理统计${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  已删除文件数: $deleted_count"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ $deleted_count -gt 0 ]; then
    print_success "临时文件已清理完成!"
else
    print_warning "没有文件被删除"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${CYAN}核心资源仍然保留${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📚 查看主文档:"
echo "   cat /home/ai-config-manager/README.md"
echo ""
echo "📖 查看最佳实践:"
echo "   cat /home/ai-config-manager/最佳实践方案.md"
echo ""
echo "🚀 快速开始:"
echo "   bash /home/ai-config-manager/更新别名.sh"
echo "   source ~/.bashrc"
echo "   88code"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

print_success "任务完成! 项目已整理完毕 🎉"
echo ""

