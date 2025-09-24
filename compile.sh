#!/bin/bash

# IEEE LaTeX 编译脚本
# 使用本地构建的Docker镜像编译LaTeX文档

set -e

# 配置
LOCAL_IMAGE="ieee-latex:latest"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 帮助信息
show_help() {
    echo "IEEE LaTeX 编译工具"
    echo ""
    echo "用法:"
    echo "  $0 <tex文件> [选项]"
    echo ""
    echo "选项:"
    echo "  -h, --help     显示帮助信息"
    echo "  -b, --build    先构建镜像再编译"
    echo "  -c, --clean    编译后清理辅助文件"
    echo "  -i, --interactive  交互式模式"
    echo ""
    echo "示例:"
    echo "  $0 paper.tex"
    echo "  $0 paper.tex --build --clean"
    echo "  $0 paper.tex --interactive"
}

# 检查Docker是否安装
check_docker() {
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}错误: Docker未安装或不在PATH中${NC}"
        echo "请先安装Docker: https://docs.docker.com/get-docker/"
        exit 1
    fi
}

# 构建镜像
build_image() {
    echo -e "${BLUE}🏗️  构建Docker镜像...${NC}"
    if [ -f "build.sh" ]; then
        ./build.sh
    else
        docker build -t "$LOCAL_IMAGE" .
    fi
    echo -e "${GREEN}✅ 镜像构建完成${NC}"
}

# 编译LaTeX文档
compile_latex() {
    local tex_file="$1"
    local current_dir=$(pwd)
    
    echo -e "${BLUE}🚀 编译 $tex_file...${NC}"
    
    # 运行Docker容器编译
    docker run --rm \
        -v "$current_dir:/workspace" \
        -w /workspace \
        "$LOCAL_IMAGE" \
        compile-latex "$tex_file"
}

# 交互式模式
interactive_mode() {
    local current_dir=$(pwd)
    
    echo -e "${BLUE}🔧 进入交互式模式...${NC}"
    echo "在容器内可以使用以下命令:"
    echo "  - pdflatex your-file.tex"
    echo "  - compile-latex your-file.tex"
    echo "  - exit (退出容器)"
    
    docker run --rm -it \
        -v "$current_dir:/workspace" \
        -w /workspace \
        "$LOCAL_IMAGE" \
        /bin/bash
}

# 清理辅助文件
clean_aux_files() {
    local tex_file="$1"
    local base_name="${tex_file%.tex}"
    
    echo -e "${BLUE}🧹 清理辅助文件...${NC}"
    
    # 删除常见的LaTeX辅助文件
    for ext in aux log out toc lof lot bbl blg fls fdb_latexmk synctex.gz; do
        if [ -f "${base_name}.${ext}" ]; then
            rm "${base_name}.${ext}"
            echo "删除: ${base_name}.${ext}"
        fi
    done
    
    echo -e "${GREEN}✅ 清理完成${NC}"
}

# 主函数
main() {
    local tex_file=""
    local build_first=false
    local clean_after=false
    local interactive=false
    
    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -b|--build)
                build_first=true
                shift
                ;;
            -c|--clean)
                clean_after=true
                shift
                ;;
            -i|--interactive)
                interactive=true
                shift
                ;;
            -*)
                echo -e "${RED}错误: 未知选项 $1${NC}"
                show_help
                exit 1
                ;;
            *)
                if [ -z "$tex_file" ]; then
                    tex_file="$1"
                else
                    echo -e "${RED}错误: 只能指定一个tex文件${NC}"
                    exit 1
                fi
                shift
                ;;
        esac
    done
    
    # 检查Docker
    check_docker
    
    # 构建镜像
    if [ "$build_first" = true ]; then
        build_image
    fi
    
    # 交互式模式
    if [ "$interactive" = true ]; then
        interactive_mode
        exit 0
    fi
    
    # 检查参数
    if [ -z "$tex_file" ]; then
        echo -e "${RED}错误: 请指定要编译的tex文件${NC}"
        show_help
        exit 1
    fi
    
    if [ ! -f "$tex_file" ]; then
        echo -e "${RED}错误: 文件 $tex_file 不存在${NC}"
        exit 1
    fi
    
    # 检查镜像是否存在
    if ! docker image inspect "$LOCAL_IMAGE" >/dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  镜像不存在，开始构建...${NC}"
        build_image
    fi
    
    # 编译文档
    compile_latex "$tex_file"
    
    # 清理文件
    if [ "$clean_after" = true ]; then
        clean_aux_files "$tex_file"
    fi
    
    echo -e "${GREEN}🎉 编译完成！${NC}"
}

# 运行主函数
main "$@"
