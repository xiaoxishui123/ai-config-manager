#!/usr/bin/env python3
"""
openrouter_cli.py

功能：
- 提供命令行子命令以管理 OpenRouter 预配密钥（Provisioning API Keys）。
- 支持将新创建的密钥一键写入 `claude-code-router/config.json` 的 `Providers.openrouter.api_key` 字段。

前提：
- 需设置环境变量 `OPENROUTER_PROVISIONING_API_KEY` 为 OpenRouter 的 Provisioning API Key。
- 该密钥仅用于密钥管理，不可用于模型推理。

示例：
- 创建密钥并写入配置：
  `python -m ai-config-manager.tools.openrouter_cli create --name "Customer Key" --limit 1000 --apply-config`

"""

import argparse
import json
import os
import sys
from typing import Any, Dict

from .openrouter_keys import (
    create_key,
    delete_key,
    get_key,
    list_keys,
    update_key,
)


DEFAULT_CONFIG_PATH = "/home/ai-config-manager/claude-code-router/config.json"


def _read_json(path: str) -> Dict[str, Any]:
    """读取 JSON 文件并返回字典。

    参数：
    - path: JSON 文件路径。

    返回：
    - dict：解析后的 JSON 对象。
    """

    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def _write_json(path: str, data: Dict[str, Any]) -> None:
    """将字典写回 JSON 文件。

    参数：
    - path: JSON 文件路径。
    - data: 要写入的字典对象。
    返回：
    - 无。
    """

    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)


def _apply_key_to_config(config_path: str, new_key: str) -> None:
    """将新生成的 OpenRouter API Key 写入 claude-code-router 的配置文件。

    实现：
    - 寻找 `Providers` 中 `name == "openrouter"` 的项，更新其中的 `api_key`。
    - 不修改顶层 `APIKEY`（该字段为 CCR 自身对外认证密钥）。

    参数：
    - config_path: 配置文件路径。
    - new_key: 新的 OpenRouter 普通 API Key（用于调用推理接口）。
    返回：
    - 无。
    """

    cfg = _read_json(config_path)
    providers = cfg.get("Providers") or []
    updated = False
    for p in providers:
        if isinstance(p, dict) and p.get("name") == "openrouter":
            p["api_key"] = new_key
            updated = True
            break
    if not updated:
        raise RuntimeError("未在配置中找到 name=openrouter 的 Providers 条目，无法写入 api_key。")
    _write_json(config_path, cfg)
    print(f"[OK] 已写入 openrouter.api_key 到 {config_path}")


def cmd_list(args: argparse.Namespace) -> None:
    """列出最近的密钥（支持 offset 翻页）。"""
    keys = list_keys(offset=args.offset)
    print(json.dumps([k.__dict__ for k in keys], ensure_ascii=False, indent=2))


def cmd_create(args: argparse.Namespace) -> None:
    """创建新的密钥，支持可选限额，并可选择写入配置。"""
    result = create_key(name=args.name, limit=args.limit)
    print(json.dumps(result, ensure_ascii=False, indent=2))
    # OpenRouter 创建接口的返回中会包含新密钥字符串；常见字段为 data 或直接 key。
    new_key = result.get("key") or result.get("data", {}).get("key")
    if args.apply_config:
        if not new_key:
            raise RuntimeError("响应中未找到新密钥字段，无法写入配置。")
        _apply_key_to_config(args.config_path, new_key)


def cmd_get(args: argparse.Namespace) -> None:
    """根据 hash 查询密钥详情。"""
    info = get_key(args.hash)
    print(json.dumps(info.__dict__, ensure_ascii=False, indent=2))


def cmd_update(args: argparse.Namespace) -> None:
    """更新密钥属性：名称、禁用、BYOK 计入、限额重置策略、限额。"""
    result = update_key(
        key_hash=args.hash,
        name=args.name,
        disabled=args.disabled,
        include_byok_in_limit=args.include_byok_in_limit,
        limit_reset=args.limit_reset,
        limit=args.limit,
    )
    print(json.dumps(result, ensure_ascii=False, indent=2))


def cmd_delete(args: argparse.Namespace) -> None:
    """删除指定哈希的密钥。"""
    ok = delete_key(args.hash)
    print(json.dumps({"deleted": ok, "hash": args.hash}, ensure_ascii=False, indent=2))


def cmd_apply_config(args: argparse.Namespace) -> None:
    """将指定的普通 API Key 写入 `openrouter.api_key`。"""
    if not args.key:
        raise ValueError("请通过 --key 传入要写入配置的普通 API Key。")
    _apply_key_to_config(args.config_path, args.key)


def build_parser() -> argparse.ArgumentParser:
    """构建命令行解析器并注册子命令。"""
    parser = argparse.ArgumentParser(
        prog="openrouter-cli",
        description="OpenRouter 预配密钥管理与配置写入 CLI",
    )
    sub = parser.add_subparsers(required=True)

    p_list = sub.add_parser("list", help="列出最近的密钥")
    p_list.add_argument("--offset", type=int, default=0, help="分页偏移量，默认 0")
    p_list.set_defaults(func=cmd_list)

    p_create = sub.add_parser("create", help="创建新密钥")
    p_create.add_argument("--name", required=True, help="密钥名称")
    p_create.add_argument("--limit", type=int, default=None, help="可选配额上限")
    p_create.add_argument(
        "--apply-config",
        action="store_true",
        help="创建后自动写入 claude-code-router 配置",
    )
    p_create.add_argument(
        "--config-path",
        default=DEFAULT_CONFIG_PATH,
        help="配置文件路径，默认指向 ai-config-manager/claude-code-router/config.json",
    )
    p_create.set_defaults(func=cmd_create)

    p_get = sub.add_parser("get", help="根据 hash 获取密钥详情")
    p_get.add_argument("--hash", required=True, help="密钥哈希标识")
    p_get.set_defaults(func=cmd_get)

    p_update = sub.add_parser("update", help="更新密钥属性")
    p_update.add_argument("--hash", required=True, help="密钥哈希标识")
    p_update.add_argument("--name", default=None, help="新名称")
    p_update.add_argument("--disabled", type=lambda v: v.lower() == "true", default=None, help="是否禁用 true/false")
    p_update.add_argument(
        "--include-byok-in-limit",
        type=lambda v: v.lower() == "true",
        default=None,
        help="是否将 BYOK 计入配额 true/false",
    )
    p_update.add_argument(
        "--limit-reset",
        choices=["daily", "weekly", "monthly", "none"],
        default=None,
        help="配额重置策略",
    )
    p_update.add_argument("--limit", type=int, default=None, help="配额上限")
    p_update.set_defaults(func=cmd_update)

    p_delete = sub.add_parser("delete", help="删除密钥")
    p_delete.add_argument("--hash", required=True, help="密钥哈希标识")
    p_delete.set_defaults(func=cmd_delete)

    p_apply = sub.add_parser("apply-config", help="将普通 API Key 写入配置")
    p_apply.add_argument("--key", required=True, help="要写入的普通 API Key")
    p_apply.add_argument("--config-path", default=DEFAULT_CONFIG_PATH, help="配置文件路径")
    p_apply.set_defaults(func=cmd_apply_config)

    return parser


def main(argv=None) -> None:
    """命令行入口：解析参数并分发到子命令。"""
    parser = build_parser()
    args = parser.parse_args(argv)
    args.func(args)


if __name__ == "__main__":
    main()