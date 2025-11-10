#!/bin/bash

# =============================================================================
# Claude Code 绕过Cursor配置指南
# =============================================================================
# 功能: 提供多种方式在不启用Cursor或绕过Cursor的情况下使用Claude Code
# 作者: AI配置管理器
# 版本: 1.0
# =============================================================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印标题
print_title() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

# 打印成功信息
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

# 打印警告信息
print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# 打印错误信息
print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# =============================================================================
# 主菜单
# =============================================================================
show_menu() {
    clear
    print_title "Claude Code 绕过Cursor配置指南"
    echo ""
    echo "选择你想了解或执行的方案:"
    echo ""
    echo "  1) 查看问题分析 (为什么需要绕过Cursor)"
    echo "  2) 方案1: 在独立终端运行 (最简单)"
    echo "  3) 方案2: 使用88code-claude (推荐新手)"
    echo "  4) 方案3: 使用agentrouter-config (最灵活)"
    echo "  5) 方案4: 使用claude-code-router (最强大)"
    echo "  6) 方案5: 创建Shell别名 (最方便)"
    echo "  7) 方案6: 退出OAuth登录 (彻底解决)"
    echo "  8) 检查当前配置状态"
    echo "  9) 一键应用推荐方案"
    echo "  0) 退出"
    echo ""
    echo -n "请输入选项 [0-9]: "
}

# =============================================================================
# 方案详解
# =============================================================================

# 方案1: 问题分析
show_problem_analysis() {
    clear
    print_title "问题分析: 为什么需要绕过Cursor?"
    echo ""
    echo -e "${YELLOW}问题层面1: OAuth认证优先级${NC}"
    echo "  • Claude Code使用OAuth登录时,优先级最高"
    echo "  • 会忽略settings.json中的apiBaseUrl配置"
    echo "  • 会忽略环境变量中的配置"
    echo "  • 直连Anthropic官方API,无法使用自定义代理"
    echo ""
    echo -e "${YELLOW}问题层面2: Cursor IDE环境拦截${NC}"
    echo "  • 在Cursor集成终端运行时,Cursor接管通信"
    echo "  • 通过端口26177与Claude Code通信"
    echo "  • Cursor有自己的API配置系统"
    echo "  • Claude Code的配置被Cursor代理层接管"
    echo ""
    echo -e "${GREEN}解决思路:${NC}"
    echo "  1. 使用独立终端 - 完全绕过Cursor环境"
    echo "  2. 使用独立配置 - 不影响Cursor内的配置"
    echo "  3. 退出OAuth登录 - 使用API Key模式"
    echo "  4. 创建别名区分 - 灵活切换使用场景"
    echo ""
    echo "按回车键返回菜单..."
    read
}

# 方案2: 独立终端运行
show_solution_independent_terminal() {
    clear
    print_title "方案1: 在独立终端运行 (推荐度: ⭐⭐⭐⭐⭐)"
    echo ""
    echo -e "${GREEN}优点:${NC}"
    echo "  • 最简单直接"
    echo "  • 完全绕过Cursor环境"
    echo "  • 不影响Cursor内的现有配置"
    echo "  • 立即生效,无需重启"
    echo ""
    echo -e "${YELLOW}操作步骤:${NC}"
    echo ""
    echo "1. 打开独立的SSH终端(不要用Cursor的集成终端)"
    echo "   - 使用 PuTTY / XShell / iTerm2 等工具"
    echo "   - 或直接在服务器上打开新终端"
    echo ""
    echo "2. 设置环境变量并启动:"
    echo ""
    echo "   export ANTHROPIC_API_KEY=\"你的API密钥\""
    echo "   export ANTHROPIC_BASE_URL=\"http://127.0.0.1:3456\""
    echo "   claude"
    echo ""
    echo "3. 在另一个终端监控日志(验证是否生效):"
    echo ""
    echo "   tail -f /home/ai-config-manager/claude-code-router/ccr.log"
    echo ""
    echo -e "${GREEN}验证方法:${NC}"
    echo "  • 在Claude Code中发送消息"
    echo "  • 查看日志文件是否有新记录"
    echo "  • 如果有记录 = 成功绕过Cursor"
    echo ""
    echo "按回车键返回菜单..."
    read
}

# 方案3: 使用88code-claude
show_solution_88code() {
    clear
    print_title "方案2: 使用88code-claude (推荐度: ⭐⭐⭐⭐)"
    echo ""
    echo -e "${GREEN}特点:${NC}"
    echo "  • 最简单易用,一键启动"
    echo "  • 稳定可靠的88code.org代理"
    echo "  • 支持Claude全系列模型"
    echo "  • 适合新手快速上手"
    echo ""
    echo -e "${YELLOW}使用方法:${NC}"
    echo ""
    echo "# 方式A: 使用快捷命令(需要先更新别名)"
    echo "bash /home/ai-config-manager/更新别名.sh"
    echo "source ~/.bashrc"
    echo "88code"
    echo ""
    echo "# 方式B: 手动启动"
    echo "cd /home/ai-config-manager/88code-claude"
    echo "bash start.sh"
    echo ""
    echo -e "${BLUE}是否现在启动88code-claude? (y/n): ${NC}"
    read -r answer
    if [[ "$answer" == "y" || "$answer" == "Y" ]]; then
        cd /home/ai-config-manager/88code-claude
        bash start.sh
    fi
    echo ""
    echo "按回车键返回菜单..."
    read
}

# 方案4: 使用agentrouter-config
show_solution_agentrouter() {
    clear
    print_title "方案3: 使用agentrouter-config (推荐度: ⭐⭐⭐⭐)"
    echo ""
    echo -e "${GREEN}特点:${NC}"
    echo "  • 最灵活的配置方式"
    echo "  • 使用环境变量,不影响其他配置"
    echo "  • 支持快速启用/禁用"
    echo "  • 适合需要频繁切换的用户"
    echo ""
    echo -e "${YELLOW}使用方法:${NC}"
    echo ""
    echo "# 方式A: 使用快捷命令(需要先更新别名)"
    echo "bash /home/ai-config-manager/更新别名.sh"
    echo "source ~/.bashrc"
    echo "agentrouter-on  # 启用"
    echo "claude"
    echo "agentrouter-off # 用完后禁用"
    echo ""
    echo "# 方式B: 手动启动"
    echo "source /home/ai-config-manager/agentrouter-config/setup-env.sh"
    echo "claude"
    echo ""
    echo -e "${BLUE}是否现在查看agentrouter配置? (y/n): ${NC}"
    read -r answer
    if [[ "$answer" == "y" || "$answer" == "Y" ]]; then
        cat /home/ai-config-manager/agentrouter-config/README.md | less
    fi
    echo ""
    echo "按回车键返回菜单..."
    read
}

# 方案5: 使用claude-code-router
show_solution_ccr() {
    clear
    print_title "方案4: 使用claude-code-router (推荐度: ⭐⭐⭐⭐⭐)"
    echo ""
    echo -e "${GREEN}特点:${NC}"
    echo "  • 最强大的智能路由系统"
    echo "  • 支持多模型(Claude + Gemini + Kimi)"
    echo "  • 智能路由,自动选择最佳模型"
    echo "  • 提供Web界面管理"
    echo "  • 适合处理复杂任务"
    echo ""
    echo -e "${YELLOW}使用方法:${NC}"
    echo ""
    echo "# 方式A: 使用快捷命令(需要先更新别名)"
    echo "bash /home/ai-config-manager/更新别名.sh"
    echo "source ~/.bashrc"
    echo "ccr-start   # 启动服务"
    echo "ccr-status  # 查看状态"
    echo "ccr-stop    # 停止服务"
    echo ""
    echo "# 方式B: 手动启动"
    echo "cd /home/ai-config-manager/claude-code-router"
    echo "./start.sh start"
    echo ""
    echo -e "${BLUE}是否现在查看claude-code-router状态? (y/n): ${NC}"
    read -r answer
    if [[ "$answer" == "y" || "$answer" == "Y" ]]; then
        cd /home/ai-config-manager/claude-code-router
        ./start.sh status
    fi
    echo ""
    echo "按回车键返回菜单..."
    read
}

# 方案6: 创建Shell别名
show_solution_aliases() {
    clear
    print_title "方案5: 创建Shell别名 (推荐度: ⭐⭐⭐⭐)"
    echo ""
    echo -e "${GREEN}特点:${NC}"
    echo "  • 最方便的日常使用方式"
    echo "  • 一个命令快速切换"
    echo "  • 可以同时保留多种配置"
    echo "  • 适合需要在不同场景间切换"
    echo ""
    echo -e "${YELLOW}建议的别名配置:${NC}"
    echo ""
    cat << 'ALIASES'
# 添加到 ~/.bashrc

# Claude Code - Cursor内使用(OAuth模式,真Claude)
alias claude-cursor='claude'

# Claude Code - 独立使用(通过88code代理)
alias claude-88code='cd /home/ai-config-manager/88code-claude && bash start.sh'

# Claude Code - 使用AgentRouter
alias claude-agent='source /home/ai-config-manager/agentrouter-config/setup-env.sh && claude'

# Claude Code - 使用智能路由(Kimi-K2等多模型)
alias claude-router='export ANTHROPIC_API_KEY="你的密钥" && export ANTHROPIC_BASE_URL="http://127.0.0.1:3456" && claude'

# 快捷命令
alias 88code='cd /home/ai-config-manager/88code-claude && bash start.sh'
alias ccr-start='cd /home/ai-config-manager/claude-code-router && ./start.sh start'
alias ccr-stop='cd /home/ai-config-manager/claude-code-router && ./start.sh stop'
alias ccr-status='cd /home/ai-config-manager/claude-code-router && ./start.sh status'
ALIASES
    echo ""
    echo -e "${BLUE}是否现在应用这些别名? (y/n): ${NC}"
    read -r answer
    if [[ "$answer" == "y" || "$answer" == "Y" ]]; then
        bash /home/ai-config-manager/更新别名.sh
        print_success "别名已更新!请运行: source ~/.bashrc"
    fi
    echo ""
    echo "按回车键返回菜单..."
    read
}

# 方案7: 退出OAuth登录
show_solution_logout_oauth() {
    clear
    print_title "方案6: 退出OAuth登录 (推荐度: ⭐⭐⭐)"
    echo ""
    print_warning "注意: 这是最彻底的方案,但会影响你当前的Claude订阅登录"
    echo ""
    echo -e "${GREEN}适用情况:${NC}"
    echo "  • 你不需要使用Claude订阅账户"
    echo "  • 你想完全使用自定义代理"
    echo "  • 你有自己的API Key"
    echo ""
    echo -e "${RED}缺点:${NC}"
    echo "  • 会失去订阅账户的便利性"
    echo "  • 需要手动管理API Key"
    echo "  • 无法使用官方的特殊功能"
    echo ""
    echo -e "${YELLOW}操作步骤:${NC}"
    echo ""
    echo "1. 备份当前配置"
    echo "   cp -r /root/.claude /root/.claude-backup-\$(date +%Y%m%d-%H%M%S)"
    echo ""
    echo "2. 清除OAuth数据"
    echo "   rm -rf /root/.claude/session-env/*"
    echo ""
    echo "3. 编辑配置文件,移除OAuth相关字段"
    echo "   vim /root/.claude.json"
    echo "   # 删除 customApiKeyResponses 等字段"
    echo ""
    echo "4. 重新启动Claude Code"
    echo "   # 会提示登录,选择\"API Key\"方式"
    echo ""
    echo -e "${RED}⚠ 这个操作会影响你的现有配置,不建议新手使用${NC}"
    echo ""
    echo "按回车键返回菜单..."
    read
}

# 方案8: 检查配置状态
check_current_status() {
    clear
    print_title "当前配置状态检查"
    echo ""
    
    # 检查Claude配置文件
    if [ -f /root/.claude/settings.json ]; then
        print_success "找到Claude配置文件: /root/.claude/settings.json"
        echo ""
        echo "API配置:"
        cat /root/.claude/settings.json | grep -E "(apiBaseUrl|ANTHROPIC)" || echo "  未找到API配置"
    else
        print_warning "未找到Claude配置文件"
    fi
    echo ""
    
    # 检查OAuth状态
    if [ -f /root/.claude.json ]; then
        if grep -q "customApiKeyResponses" /root/.claude.json; then
            print_warning "检测到OAuth登录配置(可能影响自定义代理)"
        else
            print_success "未检测到OAuth登录配置"
        fi
    fi
    echo ""
    
    # 检查环境变量
    echo "当前环境变量:"
    if [ -n "$ANTHROPIC_API_KEY" ]; then
        echo "  ANTHROPIC_API_KEY: ${ANTHROPIC_API_KEY:0:20}..."
    else
        echo "  ANTHROPIC_API_KEY: 未设置"
    fi
    
    if [ -n "$ANTHROPIC_BASE_URL" ]; then
        echo "  ANTHROPIC_BASE_URL: $ANTHROPIC_BASE_URL"
    else
        echo "  ANTHROPIC_BASE_URL: 未设置"
    fi
    echo ""
    
    # 检查代理服务状态
    echo "代理服务状态:"
    if pgrep -f "claude-code-router" > /dev/null; then
        print_success "claude-code-router 正在运行"
    else
        print_warning "claude-code-router 未运行"
    fi
    echo ""
    
    # 检查别名
    echo "已配置的别名:"
    alias | grep -E "(claude|88code|ccr-|ai-)" || echo "  未找到相关别名"
    echo ""
    
    echo "按回车键返回菜单..."
    read
}

# 方案9: 一键应用推荐方案
apply_recommended_solution() {
    clear
    print_title "一键应用推荐方案"
    echo ""
    echo "推荐方案: 使用Shell别名 + 88code-claude"
    echo ""
    echo "这个方案会:"
    echo "  1. 更新所有快捷别名"
    echo "  2. 配置88code-claude"
    echo "  3. 让你可以灵活切换使用场景"
    echo ""
    echo -e "${BLUE}是否继续? (y/n): ${NC}"
    read -r answer
    
    if [[ "$answer" != "y" && "$answer" != "Y" ]]; then
        echo "操作已取消"
        echo "按回车键返回菜单..."
        read
        return
    fi
    
    echo ""
    print_title "执行配置..."
    
    # 步骤1: 更新别名
    echo ""
    echo "步骤 1/3: 更新Shell别名..."
    bash /home/ai-config-manager/更新别名.sh
    print_success "别名更新完成"
    
    # 步骤2: 验证88code配置
    echo ""
    echo "步骤 2/3: 检查88code-claude配置..."
    if [ -d /home/ai-config-manager/88code-claude ]; then
        print_success "88code-claude配置存在"
    else
        print_error "88code-claude配置不存在"
    fi
    
    # 步骤3: 创建快速启动指南
    echo ""
    echo "步骤 3/3: 生成快速使用指南..."
    cat > /tmp/claude-quick-start.txt << 'GUIDE'
===========================================
Claude Code 快速使用指南
===========================================

场景1: 在Cursor内使用(使用OAuth,真Claude)
  命令: claude

场景2: 在独立终端使用88code代理
  命令: 88code

场景3: 使用AgentRouter
  命令: agentrouter-on && claude

场景4: 使用智能路由(多模型)
  命令: ccr-start
  然后在独立终端配置环境变量后运行claude

重要提示:
  • 独立终端 = 不使用Cursor的集成终端
  • 每次打开新终端需要: source ~/.bashrc
  • 查看日志: tail -f /home/ai-config-manager/*/ccr.log

===========================================
GUIDE
    print_success "快速指南已生成: /tmp/claude-quick-start.txt"
    
    echo ""
    print_title "配置完成!"
    echo ""
    echo "下一步:"
    echo "  1. 运行: source ~/.bashrc (加载新别名)"
    echo "  2. 查看快速指南: cat /tmp/claude-quick-start.txt"
    echo "  3. 选择一个场景开始使用"
    echo ""
    echo "按回车键返回菜单..."
    read
}

# =============================================================================
# 主程序
# =============================================================================
main() {
    while true; do
        show_menu
        read -r choice
        
        case $choice in
            1) show_problem_analysis ;;
            2) show_solution_independent_terminal ;;
            3) show_solution_88code ;;
            4) show_solution_agentrouter ;;
            5) show_solution_ccr ;;
            6) show_solution_aliases ;;
            7) show_solution_logout_oauth ;;
            8) check_current_status ;;
            9) apply_recommended_solution ;;
            0) 
                clear
                print_success "感谢使用! 再见!"
                exit 0
                ;;
            *)
                print_error "无效选项,请重新选择"
                sleep 2
                ;;
        esac
    done
}

# 运行主程序
main

