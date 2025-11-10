#!/usr/bin/env python3
"""
openrouter_keys.py

功能：
- 封装 OpenRouter 预配密钥（Provisioning API Keys）管理接口，提供创建、查询、更新、删除操作。

认证与前提：
- 需要使用 OpenRouter 的 Provisioning API Key（与普通调用模型的密钥不同）。
- 支持从环境变量 `OPENROUTER_PROVISIONING_API_KEY` 读取，也可在调用时显式传入。

参考：
- 文档： https://openrouter.ai/docs/features/provisioning-api-keys

注意：
- Provisioning API Key 仅用于密钥管理，不能用于模型推理接口。

"""

import json
import os
import typing as t
from dataclasses import dataclass

import requests


BASE_URL = "https://openrouter.ai/api/v1/keys"


@dataclass
class ORKey:
    """表示 OpenRouter 返回的单个密钥条目。

    字段说明：
    - created_at: 创建时间
    - updated_at: 更新时间
    - hash: 密钥哈希标识（用于 get/update/delete）
    - label: 显示标签，例如 `sk-or-v1-abc...123`
    - name: 名称
    - disabled: 是否禁用
    - limit: 配额上限
    - limit_remaining: 剩余配额
    - limit_reset: 重置策略（daily/weekly/monthly/None）
    - include_byok_in_limit: 是否将 BYOK 计入配额
    - usage: 总使用量
    """

    created_at: t.Optional[str] = None
    updated_at: t.Optional[str] = None
    hash: t.Optional[str] = None
    label: t.Optional[str] = None
    name: t.Optional[str] = None
    disabled: t.Optional[bool] = None
    limit: t.Optional[int] = None
    limit_remaining: t.Optional[int] = None
    limit_reset: t.Optional[str] = None
    include_byok_in_limit: t.Optional[bool] = None
    usage: t.Optional[int] = None


def _get_api_key(explicit_api_key: t.Optional[str] = None) -> str:
    """获取用于密钥管理的 Provisioning API Key。

    参数：
    - explicit_api_key: 显式传入的密钥；若为空则读取环境变量。

    返回：
    - 字符串形式的 API Key。

    异常：
    - ValueError: 当无法获取到密钥时抛出。
    """

    api_key = explicit_api_key or os.getenv("OPENROUTER_PROVISIONING_API_KEY")
    if not api_key:
        raise ValueError(
            "未找到 Provisioning API Key，请设置环境变量 OPENROUTER_PROVISIONING_API_KEY 或在函数调用时传入。"
        )
    return api_key


def _headers(api_key: str) -> dict:
    """构建请求头。

    参数：
    - api_key: Provisioning API Key。

    返回：
    - dict 类型的请求头，包含 `Authorization: Bearer <key>` 与 JSON 头。
    """

    return {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "Accept": "application/json",
    }


def list_keys(offset: int = 0, api_key: t.Optional[str] = None) -> t.List[ORKey]:
    """列出最近的最多 100 个密钥，可通过 offset 翻页。

    参数：
    - offset: 分页偏移量，默认 0。
    - api_key: 可选显式传入 Provisioning API Key。

    返回：
    - ORKey 列表。

    异常：
    - requests.HTTPError: 请求失败时抛出。
    - ValueError: 缺少 API Key 时抛出。
    """

    key = _get_api_key(api_key)
    resp = requests.get(BASE_URL, params={"offset": offset}, headers=_headers(key), timeout=15)
    resp.raise_for_status()
    data = resp.json()
    items = data.get("data", [])
    return [ORKey(**item) for item in items]


def create_key(name: str, limit: t.Optional[int] = None, api_key: t.Optional[str] = None) -> dict:
    """创建一个新的 API Key。

    参数：
    - name: 密钥名称。
    - limit: 可选配额上限（整数），不传则使用默认。
    - api_key: 可选显式传入 Provisioning API Key。

    返回：
    - dict：服务器返回的完整 JSON（其中包含新创建的密钥字符串）。

    异常：
    - requests.HTTPError: 请求失败时抛出。
    - ValueError: 缺少 API Key 或参数不合法时抛出。
    """

    if not name:
        raise ValueError("name 不能为空")
    key = _get_api_key(api_key)
    payload: dict = {"name": name}
    if limit is not None:
        payload["limit"] = int(limit)
    resp = requests.post(BASE_URL, headers=_headers(key), data=json.dumps(payload), timeout=20)
    resp.raise_for_status()
    return resp.json()


def get_key(key_hash: str, api_key: t.Optional[str] = None) -> ORKey:
    """获取指定哈希的密钥详情。

    参数：
    - key_hash: 密钥哈希标识。
    - api_key: 可选显式传入 Provisioning API Key。

    返回：
    - ORKey：密钥详情。

    异常：
    - requests.HTTPError: 请求失败时抛出。
    - ValueError: 缺少 API Key 或参数不合法时抛出。
    """

    if not key_hash:
        raise ValueError("key_hash 不能为空")
    key = _get_api_key(api_key)
    url = f"{BASE_URL}/{key_hash}"
    resp = requests.get(url, headers=_headers(key), timeout=15)
    resp.raise_for_status()
    return ORKey(**resp.json())


def update_key(
    key_hash: str,
    name: t.Optional[str] = None,
    disabled: t.Optional[bool] = None,
    include_byok_in_limit: t.Optional[bool] = None,
    limit_reset: t.Optional[str] = None,
    limit: t.Optional[int] = None,
    api_key: t.Optional[str] = None,
) -> dict:
    """更新指定哈希的密钥属性。

    参数：
    - key_hash: 密钥哈希标识。
    - name: 新名称（可选）。
    - disabled: 是否禁用（可选）。
    - include_byok_in_limit: 是否将 BYOK 计入配额（可选）。
    - limit_reset: 配额重置策略（daily/weekly/monthly/None），可选。
    - limit: 配额上限（整数，可选）。
    - api_key: 可选显式传入 Provisioning API Key。

    返回：
    - dict：服务器返回的完整 JSON。

    异常：
    - requests.HTTPError: 请求失败时抛出。
    - ValueError: 缺少 API Key 或参数不合法时抛出。
    """

    if not key_hash:
        raise ValueError("key_hash 不能为空")
    key = _get_api_key(api_key)
    url = f"{BASE_URL}/{key_hash}"
    payload: dict = {}
    if name is not None:
        payload["name"] = name
    if disabled is not None:
        payload["disabled"] = bool(disabled)
    if include_byok_in_limit is not None:
        payload["includeByokInLimit"] = bool(include_byok_in_limit)
    if limit_reset is not None:
        payload["limitReset"] = limit_reset
    if limit is not None:
        payload["limit"] = int(limit)
    if not payload:
        raise ValueError("未提供任何可更新字段")
    resp = requests.patch(url, headers=_headers(key), data=json.dumps(payload), timeout=20)
    resp.raise_for_status()
    return resp.json()


def delete_key(key_hash: str, api_key: t.Optional[str] = None) -> bool:
    """删除指定哈希的密钥。

    参数：
    - key_hash: 密钥哈希标识。
    - api_key: 可选显式传入 Provisioning API Key。

    返回：
    - bool：删除成功返回 True，否则根据异常处理。

    异常：
    - requests.HTTPError: 请求失败时抛出。
    - ValueError: 缺少 API Key 或参数不合法时抛出。
    """

    if not key_hash:
        raise ValueError("key_hash 不能为空")
    key = _get_api_key(api_key)
    url = f"{BASE_URL}/{key_hash}"
    resp = requests.delete(url, headers=_headers(key), timeout=15)
    resp.raise_for_status()
    return True


def _pretty_print(obj: t.Union[dict, list, ORKey]) -> None:
    """以人类可读方式打印对象内容。

    参数：
    - obj: dict/list/ORKey 类型对象。
    返回：
    - 无；直接打印到标准输出。
    """

    if isinstance(obj, ORKey):
        print(json.dumps(obj.__dict__, ensure_ascii=False, indent=2))
    else:
        print(json.dumps(obj, ensure_ascii=False, indent=2))


def demo_usage() -> None:
    """演示：从环境变量读取密钥并列出最近 100 个密钥。

    用法：
    - 先在 Shell 设置：
      `export OPENROUTER_PROVISIONING_API_KEY=你的预配密钥`
    - 然后运行：
      `python -m ai-config-manager.tools.openrouter_keys`
    """

    keys = list_keys()
    _pretty_print([k.__dict__ for k in keys])


if __name__ == "__main__":
    demo_usage()