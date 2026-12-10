# syntax=docker/dockerfile:1
# ds2api —— 把 DeepSeek 网页版包成 OpenAI 兼容 API 的纯 Python 实现
#
# 构建：docker build -t ds2api .
# 运行：
#   docker run -d --name ds2api -p 22217:22217 \
#     -v $PWD/config.toml:/app/config.toml \
#     -v ds2api-data:/app/data \
#     ds2api
#
# 注意：配置里的 server.host 默认是 127.0.0.1，要让容器外访问，
#       挂载的那份 config.toml 里必须改成 0.0.0.0。
#       config.toml 会被程序写回（token 缓存），别挂成 :ro。

FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    DS_CONFIG_PATH=/app/config.toml \
    DS_DATA_DIR=/app/data

WORKDIR /app

# 依赖与代码分开拷：只改代码时这一层不重装
COPY pyproject.toml ./
COPY src ./src
RUN pip install .

COPY config.example.toml ./
COPY docker/entrypoint.sh /usr/local/bin/ds2api-entrypoint
RUN chmod +x /usr/local/bin/ds2api-entrypoint && mkdir -p /app/data

EXPOSE 22217
VOLUME ["/app/data"]

ENTRYPOINT ["/usr/local/bin/ds2api-entrypoint"]
