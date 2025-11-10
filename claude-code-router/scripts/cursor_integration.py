#!/usr/bin/env python3
"""
Cursor 集成脚本 - Claude Code Router
用于在 Cursor 中直接调用 Claude Code Router API
"""

import requests
import json
import sys
import os

class ClaudeCodeRouter:
    def __init__(self):
        """初始化路由器
        函数级注释：从环境变量读取密钥与配置，避免在代码中出现明文。
        支持 `OPENROUTER_API_KEY` 与备用 `ANTHROPIC_API_KEY`。
        """
        self.api_key = os.getenv("OPENROUTER_API_KEY") or os.getenv("ANTHROPIC_API_KEY")
        self.base_url = os.getenv("OPENROUTER_BASE_URL", "https://openrouter.ai/api/v1/chat/completions")
        self.model = os.getenv("OPENROUTER_MODEL", "anthropic/claude-sonnet-4")
    
    def analyze_code(self, code, prompt="请分析这段代码"):
        """分析代码
        函数级注释：调用 OpenRouter/Anthropic API 分析代码，优先使用环境变量中的密钥。
        若密钥缺失，返回明确错误提示。
        """
        if not self.api_key:
            return "错误: 未设置 OPENROUTER_API_KEY 或 ANTHROPIC_API_KEY 环境变量"
        try:
            headers = {
                "Authorization": f"Bearer {self.api_key}",
                "Content-Type": "application/json"
            }
            
            data = {
                "model": self.model,
                "messages": [
                    {
                        "role": "user",
                        "content": f"{prompt}\n\n代码：\n```\n{code}\n```"
                    }
                ],
                "max_tokens": 2000
            }
            
            response = requests.post(self.base_url, headers=headers, json=data)
            response.raise_for_status()
            
            result = response.json()
            return result["choices"][0]["message"]["content"]
            
        except Exception as e:
            return f"错误: {str(e)}"
    
    def refactor_code(self, code, language="python"):
        """重构代码
        函数级注释：请求模型进行重构建议，语言可配置。
        """
        return self.analyze_code(code, f"请重构这段{language}代码，使其更清晰、高效")
    
    def debug_code(self, code, error_message=""):
        """调试代码
        函数级注释：携带错误信息上下文以获得更精确的调试建议。
        """
        prompt = f"请帮我调试这段代码"
        if error_message:
            prompt += f"，错误信息：{error_message}"
        return self.analyze_code(code, prompt)
    
    def optimize_code(self, code, language="python"):
        """优化代码性能
        函数级注释：请求模型关注性能优化方向，语言可配置。
        """
        return self.analyze_code(code, f"请优化这段{language}代码的性能")

def main():
    """主函数
    函数级注释：处理命令行参数、读取文件并调用相应方法。
    """
    if len(sys.argv) < 3:
        print("使用方法:")
        print("  python cursor_integration.py analyze <代码文件>")
        print("  python cursor_integration.py refactor <代码文件>")
        print("  python cursor_integration.py debug <代码文件> [错误信息]")
        print("  python cursor_integration.py optimize <代码文件>")
        return
    
    action = sys.argv[1]
    file_path = sys.argv[2]
    
    if not os.path.exists(file_path):
        print(f"错误: 文件 {file_path} 不存在")
        return
    
    # 读取代码文件
    with open(file_path, 'r', encoding='utf-8') as f:
        code = f.read()
    
    # 创建分析器
    analyzer = ClaudeCodeRouter()
    
    # 执行相应操作
    if action == "analyze":
        result = analyzer.analyze_code(code)
    elif action == "refactor":
        result = analyzer.refactor_code(code)
    elif action == "debug":
        error_msg = sys.argv[3] if len(sys.argv) > 3 else ""
        result = analyzer.debug_code(code, error_msg)
    elif action == "optimize":
        result = analyzer.optimize_code(code)
    else:
        print(f"未知操作: {action}")
        return
    
    print("=" * 50)
    print("Claude Code Router 分析结果:")
    print("=" * 50)
    print(result)

if __name__ == "__main__":
    main()