#!/bin/bash

# ========================================
# Claude Code 重启脚本
# ========================================
# 用途: 停止所有旧的 claude 进程并重新启动

echo "🔄 Claude Code 重启脚本"
echo "========================================"
echo ""

# 显示当前运行的 claude 进程
echo "📊 当前运行的 Claude 进程："
ps aux | grep "[c]laude" | awk '{print "  PID:",$2,"  启动时间:",$9,"  CPU:",$3"%  内存:",$4"%"}' || echo "  无进程运行"
echo ""

# 统计进程数量
count=$(ps aux | grep "[c]laude" | wc -l)

if [ $count -eq 0 ]; then
    echo "✅ 没有发现运行中的 Claude 进程"
    echo ""
    echo "💡 可以直接启动 Claude Code："
    echo "   claude"
    exit 0
fi

echo "⚠️  发现 $count 个 Claude 进程"
echo ""

# 询问是否停止
read -p "是否停止所有 Claude 进程？(y/n) " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🛑 正在停止所有 Claude 进程..."
    
    # 友好停止
    pkill -TERM claude 2>/dev/null
    sleep 2
    
    # 检查是否还有残留
    remaining=$(ps aux | grep "[c]laude" | wc -l)
    if [ $remaining -gt 0 ]; then
        echo "   部分进程未响应，强制停止..."
        pkill -9 claude 2>/dev/null
        sleep 1
    fi
    
    # 验证
    final_count=$(ps aux | grep "[c]laude" | wc -l)
    if [ $final_count -eq 0 ]; then
        echo "✅ 所有 Claude 进程已停止"
    else
        echo "⚠️  仍有 $final_count 个进程运行"
        ps aux | grep "[c]laude"
        exit 1
    fi
    
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "✨ 现在可以重新启动 Claude Code 了！"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "💡 启动命令："
    echo "   claude"
    echo ""
    echo "🔍 验证配置："
    echo "   当前 API 地址: $(cat ~/.claude/settings.json | grep apiBaseUrl | awk -F'"' '{print $4}')"
    echo ""
    
    # 询问是否立即启动
    read -p "是否立即启动 Claude Code？(y/n) " -n 1 -r
    echo ""
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🚀 启动 Claude Code..."
        echo ""
        claude
    fi
else
    echo "❌ 已取消操作"
fi

