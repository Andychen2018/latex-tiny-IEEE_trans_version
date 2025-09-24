FROM debian:bullseye

# Build args with sane defaults
ARG IMAGE_ROOT=/app
ARG CONFIG_FROM=config.json

# Envs
ENV CONFIG_TO="${IMAGE_ROOT}/config.json"
ENV FONT_ROOT="/root/.fonts"

WORKDIR ${IMAGE_ROOT}

# Labels
LABEL maintainer="Andychen2018 <czqncepu@126.com>"
LABEL description="IEEE LaTeX compilation environment with TinyTeX"
LABEL version="1.0"
LABEL org.opencontainers.image.source="https://github.com/Andychen2018/latex-tiny-IEEE_trans_version"

# Use Tsinghua mirrors for faster downloads in China
RUN sed -i 's|deb.debian.org|mirrors.tuna.tsinghua.edu.cn|g' /etc/apt/sources.list && \
    sed -i 's|security.debian.org|mirrors.tuna.tsinghua.edu.cn|g' /etc/apt/sources.list

# System dependencies
RUN mkdir -p ${FONT_ROOT} && \
    apt-get update && \
    apt-get install -y \
        python3 \
        python3-pip \
        ghostscript \
        wget \
        fontconfig \
        curl \
        tar && \
    rm -rf /var/lib/apt/lists/*

# Install TinyTeX from included tar.gz file
COPY TinyTeX-1.tar.gz /root/TinyTeX-1.tar.gz
RUN mkdir -p /root/TinyTeX && \
    tar -xzf /root/TinyTeX-1.tar.gz -C /root/TinyTeX --strip-components=1 && \
    rm /root/TinyTeX-1.tar.gz

# Set PATH for TinyTeX
ENV PATH="/root/TinyTeX/bin/x86_64-linux:${PATH}"

# Copy Python tools
COPY ./src ${IMAGE_ROOT}
RUN pip install -i https://pypi.tuna.tsinghua.edu.cn/simple -r requirements.txt

# Copy configuration and initialize
COPY ${CONFIG_FROM} ${CONFIG_TO}
RUN tlmgr option repository https://mirrors.tuna.tsinghua.edu.cn/CTAN/systems/texlive/tlnet && \
    tlmgr update --self && \
    python3 cli.py config ${CONFIG_TO}

# Rebuild font cache
RUN fc-cache --force

# Create compilation script
RUN echo '#!/bin/bash\n\
set -e\n\
if [ $# -eq 0 ]; then\n\
    echo "Usage: compile-latex <tex-file>"\n\
    echo "Example: compile-latex paper.tex"\n\
    exit 1\n\
fi\n\
\n\
TEX_FILE="$1"\n\
BASE_NAME="${TEX_FILE%.tex}"\n\
\n\
if [ ! -f "$TEX_FILE" ]; then\n\
    echo "Error: File $TEX_FILE not found"\n\
    exit 1\n\
fi\n\
\n\
echo "🚀 Compiling $TEX_FILE..."\n\
pdflatex -interaction=nonstopmode "$TEX_FILE"\n\
\n\
if [ -f "${BASE_NAME}.aux" ]; then\n\
    echo "🔄 Second pass for references..."\n\
    pdflatex -interaction=nonstopmode "$TEX_FILE"\n\
fi\n\
\n\
if [ -f "${BASE_NAME}.pdf" ]; then\n\
    echo "✅ Compilation successful: ${BASE_NAME}.pdf"\n\
    ls -lh "${BASE_NAME}.pdf"\n\
else\n\
    echo "❌ Compilation failed"\n\
    exit 1\n\
fi' > /usr/local/bin/compile-latex && \
    chmod +x /usr/local/bin/compile-latex

# Set working directory for user files
WORKDIR /workspace

# Default command
CMD ["compile-latex"]
