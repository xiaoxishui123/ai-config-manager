#!/bin/bash
# MCP环境变量配置

# Figma Context MCP URL (可修改)
export FIGMA_MCP_URL="https://mcp.api-inference.modelscope.cn/sse/a6f48fdc1d9249"

# 其他MCP相关环境变量
export BROWSERBASE_API_KEY="bb_live_owkwAqcBj5OAu18FnFqwGe8kr44"
export BROWSERBASE_PROJECT_ID="649c0da2-c344-4161-abbb-76135911fbd9"
export MAGIC_API_KEY="38da2390-a0e9-4951-b2de-c904dfc26538"

echo "✅ MCP环境变量已加载"
echo "📋 MCP环境变量:"
echo "  FIGMA_MCP_URL: ${FIGMA_MCP_URL}"
echo "  BROWSERBASE_API_KEY: ${BROWSERBASE_API_KEY:0:20}..."
echo "  BROWSERBASE_PROJECT_ID: ${BROWSERBASE_PROJECT_ID}"
echo "  MAGIC_API_KEY: ${MAGIC_API_KEY:0:20}..."