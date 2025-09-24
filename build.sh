#!/bin/bash

# IEEE LaTeX Docker 镜像构建脚本

set -e

# 配置
IMAGE_NAME="ieee-latex"
TAG="latest"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}🏗️  构建 IEEE LaTeX Docker 镜像${NC}"
echo "镜像名称: $IMAGE_NAME:$TAG"
echo ""

# 检查Docker是否可用
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker 未安装或不可用${NC}"
    exit 1
fi

# 检查必要文件
echo -e "${YELLOW}📋 检查必要文件:${NC}"
required_files=("Dockerfile" "TinyTeX-1.tar.gz" "config.json" "src")
for file in "${required_files[@]}"; do
    if [ ! -e "$file" ]; then
        echo -e "${RED}❌ 缺少文件: $file${NC}"
        exit 1
    else
        echo -e "${GREEN}✅ $file${NC}"
    fi
done

# 显示构建信息
echo ""
echo -e "${YELLOW}📋 构建信息:${NC}"
echo "  - 基础镜像: debian:bullseye"
echo "  - TinyTeX: 包含完整离线安装包"
echo "  - IEEE包: ieeetran, amsmath, cite, hyperref 等"
echo "  - 镜像大小: 预计 ~1.2GB"
echo ""

# 开始构建
echo -e "${BLUE}🚀 开始构建镜像...${NC}"
start_time=$(date +%s)

if docker build -t "$IMAGE_NAME:$TAG" .; then
    end_time=$(date +%s)
    duration=$((end_time - start_time))
    
    echo ""
    echo -e "${GREEN}✅ 镜像构建成功！${NC}"
    echo -e "${GREEN}⏱️  构建时间: ${duration}秒${NC}"
    
    # 显示镜像信息
    echo ""
    echo -e "${BLUE}📊 镜像信息:${NC}"
    docker images "$IMAGE_NAME:$TAG" --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}\t{{.CreatedAt}}"
    
    echo ""
    echo -e "${GREEN}🎉 构建完成！现在可以使用以下命令编译LaTeX文档:${NC}"
    echo -e "${YELLOW}  ./compile.sh your-paper.tex${NC}"
    echo ""
    echo -e "${BLUE}💡 提示:${NC}"
    echo "  - 使用 './compile.sh --help' 查看更多选项"
    echo "  - 示例文档在 examples/ 目录中"
    
else
    echo ""
    echo -e "${RED}❌ 镜像构建失败${NC}"
    exit 1
fi
