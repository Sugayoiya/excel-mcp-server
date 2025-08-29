FROM python:3.10-slim

# 配置apt使用清华源
RUN echo "deb https://mirrors.tuna.tsinghua.edu.cn/debian/ bullseye main contrib non-free" > /etc/apt/sources.list && \
    echo "deb https://mirrors.tuna.tsinghua.edu.cn/debian/ bullseye-updates main contrib non-free" >> /etc/apt/sources.list && \
    echo "deb https://mirrors.tuna.tsinghua.edu.cn/debian-security bullseye-security main contrib non-free" >> /etc/apt/sources.list

# 更新apt缓存
RUN apt-get update && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# 安装 uv（使用清华源）
RUN pip install --no-cache-dir -i https://pypi.tuna.tsinghua.edu.cn/simple uv

# 复制项目文件
COPY pyproject.toml uv.lock README.md ./
COPY src ./src

# 使用 uv sync 安装依赖（使用清华源）
ENV PIP_INDEX_URL=https://pypi.tuna.tsinghua.edu.cn/simple
RUN uv sync

# 创建 excel_files 目录
RUN mkdir -p excel_files

# 暴露默认端口
EXPOSE 8017

# 设置默认环境变量
ENV EXCEL_FILES_PATH=/app/excel_files \
    HOST=0.0.0.0 \
    PORT=8017

# 启动服务（使用 SSE 模式）
CMD ["uv", "run", "python", "-m", "src.excel_mcp", "sse"]