# 实验性统一 CLI

[English](kiln-cli.md)

在仓库根目录运行 `racket kiln-tools/kiln-cli.rkt --help` 查看帮助，`racket kiln-tools/kiln-cli.rkt capabilities --json` 查询能力，`racket kiln-tools/kiln-cli.rkt check main.rkt` 检查可信源码，或 `racket kiln-tools/kiln-cli.rkt elf-resources firmware.elf flash 0x08000000 16384 ram 0x20000000 3584` 分析 ELF。地址与容量为实验示例。统一入口复用已有接口，保留报告与退出码；除帮助外输出单个 JSON 对象。可信源码展开可能执行宿主代码，不是沙箱；不刷写硬件、不执行固件、不生成产物。软件包现已声明名为 kiln 的 Racket 启动器，安装验收尚待 CI。

运行 `racket kiln-tools/kiln-cli.rkt doctor --json` 检查 PATH 中 LLVM 20 实验工具和可选 QEMU。退出码 0 表示成功生成报告，不代表环境就绪。查看 native_tools_present 及各工具 available 字段；版本与目标兼容性尚未验证。报告包含本地路径。

在仓库根目录执行 `raco pkg install --auto --name kiln --link .`。将 Racket 启动器目录加入 PATH 后，执行 `kiln capabilities --json`、`kiln doctor --json` 或 `kiln check main.rkt`。原有仓库内调用方式仍可使用，不代表已经正式发布。

运行 `kiln new hello` 创建实验工程，然后运行 `kiln check hello/main.rkt`。目标目录必须不存在且父目录必须存在。生成 main.rkt 和信息性 kiln.json，目标平台尚未配置。不覆盖已有文件；若创建后写入失败，保留部分产物以供检查。尚未接入 build 或板卡选择。

`kiln check-project hello` 读取 v1 工程配置进行源码检查。仅接受固定 main.rkt 路径与 unconfigured 目标，entry 和 integer_width 实际参与编译；拒绝未知字段、版本和目标。工程配置不再只是信息文件。工程及其文件、链接必须可信，本功能并非文件系统沙箱。尚不生成原生固件。

如果安装后 PATH 中找不到 kiln，可通过 `racket -l setup/dirs -e '(list (find-user-console-bin-dir) (find-console-bin-dir))'` 查看 Racket 用户级与系统级命令目录，将对应目录加入 PATH。CI 直接检查这些目录中的已安装启动器。

实验性原生编译：`kiln build hello --target synthetic-cortex-m4 --output firmware.elf`。要求 PATH 中 opt-20、clang-20、ld.lld-20，32 位整数，O0，合成目标布局。禁止覆盖输出，仅可信源码。报告 Flash/静态 RAM 和 512 字节预留栈，非实际栈用量。不代表真实板卡或执行验收，CI 待验证。

运行 `kiln size firmware.elf --target synthetic-cortex-m4` 查看 ELF 资源统计，与 build 复用同一内存布局。目标参数选择统计布局，不证明板卡兼容性。实际栈用量仍为 null，512 字节仅为预留量。只读 JSON 输出，CI 待验收。

模拟执行：`kiln run hello --target qemu-mps2-an386 --expect 42`。Linux CI 范围、可信源码、LLVM 20 与 QEMU；重新构建临时模拟器观测镜像，并非运行先前的硬件布局 ELF。显式有符号 32 位期望值，检查启动及结果；不操作硬件。外部进程有超时，CI 待验收。

新增 Linux 安装后端到端验收：实际调用 capabilities、doctor、new、check-project、build、size、run，检查退出码、JSON、资源一致性、错误期望值拒绝和 ELF 保持不变。综合验收尚待 CI。
