# IEEE LaTeX Docker Environment

[![Build Status](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/Andychen2018/latex-tiny-IEEE_trans_version)
[![Docker](https://img.shields.io/badge/docker-ready-blue)](https://www.docker.com/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

一个完全离线的IEEE LaTeX编译环境，基于Docker容器技术，包含完整的TinyTeX发行版和所有IEEE论文所需的LaTeX包。

## ✨ 特性

- 🐳 **完全离线**: 包含完整的TinyTeX-1.tar.gz，无需网络下载
- 📄 **IEEE模板**: 完整支持IEEE会议和期刊格式
- 🔢 **数学公式**: 包含AMS数学包，支持复杂公式和矩阵
- 🖼️ **图表支持**: 完整的图片插入和专业表格制作
- 📚 **引用管理**: 完整的引用和参考文献支持
- 🔗 **超链接**: 支持PDF内部和外部链接
- ⚡ **快速编译**: 优化的编译流程，自动处理多次编译
- 🌍 **跨平台**: 支持Linux、macOS、Windows

## 📦 包含内容

### 核心组件
- **TinyTeX-1.tar.gz** (68MB) - 完整的TeX Live轻量级发行版
- **完整的Python工具链** - 自动化编译和配置管理
- **IEEE专用配置** - 预配置所有IEEE论文所需包

### LaTeX包
- `ieeetran` - IEEE论文模板
- `amsmath`, `amsfonts`, `amssymb` - 数学公式支持
- `graphicx`, `booktabs`, `multirow` - 图表支持
- `cite`, `url`, `hyperref` - 引用和链接
- `algorithm`, `algorithmic`, `listings` - 算法和代码
- 更多专业包...

## 🚀 快速开始

### 前提条件
- Docker (版本 20.0 或更高)
- Git

### 安装和使用

1. **克隆仓库**
   ```bash
   git clone https://github.com/Andychen2018/latex-tiny-IEEE_trans_version.git
   cd latex-tiny-IEEE_trans_version
   ```

2. **构建Docker镜像**
   ```bash
   chmod +x build.sh compile.sh
   ./build.sh
   ```

3. **编译示例文档**
   ```bash
   # 编译IEEE会议论文模板
   ./compile.sh examples/ieee_conference.tex
   
   # 编译IEEE期刊论文模板
   ./compile.sh examples/ieee_journal.tex
   ```

4. **编译您的文档**
   ```bash
   ./compile.sh your-paper.tex
   ```

## 🛠️ 使用说明

### 基本编译
```bash
./compile.sh paper.tex
```

### 高级选项
```bash
# 重新构建镜像并编译
./compile.sh paper.tex --build

# 编译后清理辅助文件
./compile.sh paper.tex --clean

# 重新构建、编译并清理
./compile.sh paper.tex --build --clean
```

### 交互式模式
```bash
# 进入容器进行手动操作
./compile.sh --interactive

# 在容器内可以使用：
pdflatex your-file.tex
compile-latex your-file.tex
```

### 直接使用Docker
```bash
# 基本编译
docker run --rm -v $(pwd):/workspace ieee-latex:latest compile-latex paper.tex

# 交互式使用
docker run --rm -it -v $(pwd):/workspace ieee-latex:latest /bin/bash
```

## 📁 项目结构

```
latex-tiny-IEEE_trans_version/
├── Dockerfile                    # Docker镜像定义
├── README.md                     # 项目说明文档
├── LICENSE                       # MIT许可证
├── build.sh                     # 镜像构建脚本
├── compile.sh                   # 编译脚本
├── config.json                  # LaTeX包配置
├── TinyTeX-1.tar.gz            # 完整TinyTeX发行版 (68MB)
├── src/                        # Python工具源码
│   ├── cli.py                  # 命令行接口
│   ├── requirements.txt        # Python依赖
│   └── ...                     # 其他工具文件
└── examples/                   # 示例模板
    ├── ieee_conference.tex     # IEEE会议论文模板
    └── ieee_journal.tex        # IEEE期刊论文模板
```

## 📋 模板说明

### IEEE会议论文 (`ieee_conference.tex`)
- 标准IEEE会议格式
- 双栏布局
- 包含摘要、关键词、引用
- 数学公式和表格示例

### IEEE期刊论文 (`ieee_journal.tex`)
- IEEE Transactions格式
- 完整的期刊论文结构
- 作者简介和致谢
- 高级数学公式和专业表格

## 🔧 自定义配置

### 添加新的LaTeX包

1. 编辑 `config.json` 文件：
   ```json
   {
     "packages": [
       "existing-packages",
       "your-new-package"
     ]
   }
   ```

2. 重新构建镜像：
   ```bash
   ./build.sh
   ```

### 修改编译选项

编辑 `Dockerfile` 中的编译脚本部分，或直接修改 `compile.sh` 脚本。

## 📊 性能信息

- **镜像大小**: ~1.2GB (包含完整TinyTeX)
- **构建时间**: 3-5分钟 (首次构建)
- **编译时间**: 2-5秒 (取决于文档复杂度)
- **支持平台**: linux/amd64, linux/arm64
- **内存需求**: 最少512MB RAM

## 🐛 故障排除

### 常见问题

1. **Docker权限问题**
   ```bash
   sudo usermod -aG docker $USER
   newgrp docker
   ```

2. **镜像构建失败**
   - 检查Docker是否正常运行
   - 确保有足够的磁盘空间 (至少2GB)
   - 检查网络连接 (仅构建时需要)

3. **编译错误**
   - 使用 `--interactive` 模式进入容器调试
   - 检查LaTeX语法错误
   - 查看详细错误日志

4. **文件权限问题**
   ```bash
   chmod +x build.sh compile.sh
   ```

### 获取帮助
```bash
./compile.sh --help
```

## 🤝 贡献

欢迎提交Issue和Pull Request！

1. Fork 这个仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启Pull Request

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## 🙏 致谢

- [TinyTeX](https://yihui.org/tinytex/) - 轻量级TeX发行版
- [IEEE](https://www.ieee.org/) - 提供LaTeX模板
- [Docker](https://www.docker.com/) - 容器化技术
- 开源社区的所有贡献者

## 📞 支持

如果遇到问题，请：

1. 查看 [Issues](https://github.com/Andychen2018/latex-tiny-IEEE_trans_version/issues) 中的已知问题
2. 创建新的 [Issue](https://github.com/Andychen2018/latex-tiny-IEEE_trans_version/issues/new) 描述问题
3. 发送邮件至: czqncepu@126.com

---

⭐ 如果这个项目对您有帮助，请给个Star！
