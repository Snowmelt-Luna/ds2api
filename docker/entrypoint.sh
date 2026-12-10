#!/bin/sh
# 没有配置就先用示例顶上，别让容器一开始就退出。
set -e

if [ ! -f "$DS_CONFIG_PATH" ]; then
  cp /app/config.example.toml "$DS_CONFIG_PATH"
  echo "[ds2api] 未找到配置，已从示例复制到 $DS_CONFIG_PATH —— 记得改 server.host 和账号"
fi

exec ds2api -c "$DS_CONFIG_PATH"
