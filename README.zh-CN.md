# Kiln

[English](README.md) · **简体中文**

面向嵌入式系统的 Racket 原生编译器与开发工具。

**当前状态：实验性编译器，尚非经过验证的 MCU SDK。** Kiln 通过 LLVM 将普通 Racket 的受限子集编译为 Cortex-M4 原生机器码。安装后的 CLI 完整流程已通过 Linux 端到端 CI（[验收记录 49115133634](https://github.com/turlamai-labs/kiln/actions/runs/49115133634)）；macOS 和 Windows 也已通过软件包安装测试。M1 阶段审查尚未关闭，没有经过验证的实体板卡。

## 第一个工程

使用 Racket CS 9.3，在仓库检出目录安装链接软件包，并将 Racket 启动器目录加入 PATH。完整 Linux 实验需要安装 LLVM 20 工具（opt-20、clang-20、ld.lld-20、llvm-readobj-20、llvm-objdump-20）以及 qemu-system-arm。

```sh
raco pkg install --auto --name kiln --link .
kiln doctor --json
kiln new hello
kiln check-project hello
kiln build hello --target synthetic-cortex-m4 --output firmware.elf
kiln size firmware.elf --target synthetic-cortex-m4
kiln run hello --target qemu-mps2-an386 --expect 42
```

示例返回 42。Build 生成新的合成布局 ELF，不覆盖已有目标文件。Size 统计真实 ELF 加载及运行区域占用，不代表实测栈消耗。Run 独立构建临时模拟镜像，验证启动及期望整数结果，而非执行此前生成的 ELF。仅允许可信工程：Racket 展开可能执行宿主代码。

软件包尚未发布到 Racket catalog。参见 [CLI 指南](docs/kiln-cli.zh-CN.md)、[入门与恢复](docs/getting-started.zh-CN.md)及[英文文档导航](docs/README.md)。

## 范围与限制

| 领域 | 当前证据 | 边界 |
| --- | --- | --- |
| 主机 | 三平台软件包与启动器测试 | 原生端到端 CI 在 Linux |
| 语言 | 受限整数、布尔、直接调用与控制流实验 | 不支持完整 racket/base 或任意包 |
| 原生产物 | LLVM 验证、Cortex-M4 ELF、受限反汇编 | 合成目标，非板卡验证 |
| 资源 | Flash/静态 RAM 统计、条件栈分析 | 无完整固件栈证明 |
| 执行 | QEMU 启动、结果及负向测试 | 无 HIL、外设或时序验证 |
| 自动化 | 版本化 JSON 报告与能力发现 | 实验性契约，无 MCP 或硬件操作 |

## 技术方向

采用普通 `#lang racket/base`、官方展开器、Nanopass 编译 Pass、可验证语义及资源 IR、LLVM 原生 AOT 和 LLD。不支持的语义必须拒绝，不能静默改变。主机宏和目标运行时依赖具有不同的兼容性与信任边界。计划支持 C ABI 互操作与模块化设备运行时；不引入过渡 C 转译器、新方言或包管理器。参见英文[架构](docs/architecture.md)、[语言契约](docs/language-contract.md)和[路线图](docs/roadmap.md)。

## 参与和反馈

使用 [Issues](https://github.com/turlamai-labs/kiln/issues)、英文[贡献指南](CONTRIBUTING.md)及[安全政策](SECURITY.md)。分享诊断前请检查并脱敏；Kiln 不会自动上传诊断。[英文文档导航](docs/README.md)提供技术规范真源及双语用户指南。

采用 [MIT](LICENSE)。第三方授权独立适用，见[第三方政策](THIRD_PARTY_NOTICES.md)。当前无付费版本、支持 SLA 或认证承诺。
