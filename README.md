# Kiln

**English** · [简体中文](README.zh-CN.md)

A Racket-native compiler and development toolkit for embedded systems.

**Status: experimental compiler, not a qualified MCU SDK.** Kiln compiles a restricted subset of ordinary Racket to native Cortex-M4 code via LLVM. The installed CLI workflow has passed Linux end-to-end CI ([run 49115133634](https://github.com/turlamai-labs/kiln/actions/runs/49115133634)). Package installation is also tested on macOS and Windows. M1 review remains open; no physical board is qualified.

## First project

Use Racket CS 9.3. From a checkout of this repository, install the linked package and ensure the Racket launcher directory is on PATH. For the complete Linux experiment, install LLVM 20 tools (opt-20, clang-20, ld.lld-20, llvm-readobj-20, llvm-objdump-20) and qemu-system-arm.

```sh
raco pkg install --auto --name kiln --link .
kiln doctor --json
kiln new hello
kiln check-project hello
kiln build hello --target synthetic-cortex-m4 --output firmware.elf
kiln size firmware.elf --target synthetic-cortex-m4
kiln run hello --target qemu-mps2-an386 --expect 42
```

The example returns 42. Build generates a new synthetic-layout ELF without overwriting an existing destination. Size reports actual ELF load/runtime region accounting, not measured stack consumption. Run builds a separate temporary simulator image and verifies startup and the expected integer. It does not execute the earlier ELF. Only trusted projects may be compiled: Racket expansion can execute host code.

The package is not published to the Racket catalog. See the [CLI guide](docs/kiln-cli.md), [getting started and recovery](docs/getting-started.md) and [documentation map](docs/README.md).

## Scope and limits

| Area | Current evidence | Boundary |
| --- | --- | --- |
| Host | Three-host package/launcher checks | Native end-to-end CI on Linux |
| Language | Restricted integer, boolean, direct-call and control-flow experiments | Not full racket/base or arbitrary packages |
| Native output | LLVM verification, Cortex-M4 ELF and restricted disassembly | Synthetic target, not board-qualified |
| Resources | Flash/static RAM accounting, conditional stack analysis | No whole-firmware stack proof |
| Execution | QEMU startup and result checks, negative controls | No HIL, peripheral or timing qualification |
| Automation | Versioned JSON reports and capability discovery | Experimental contracts, no MCP or hardware mutation |

## Direction

Use ordinary `#lang racket/base`, official expansion, Nanopass-based compiler passes, verified semantic/resource IR, LLVM native AOT and LLD. Unsupported semantics must be rejected, not silently changed. Host macros and target runtime dependencies have distinct compatibility and trust requirements. C ABI interoperability and modular device runtime are planned; no transitional C transpiler, new dialect or package manager. See [architecture](docs/architecture.md), [language contract](docs/language-contract.md) and [roadmap](docs/roadmap.md).

## Contribute and report

Use [Issues](https://github.com/turlamai-labs/kiln/issues), [Contributing](CONTRIBUTING.md) and [Security](SECURITY.md). Review and redact diagnostics before sharing; Kiln does not automatically upload them. The [documentation map](docs/README.md) links canonical English technical contracts and bilingual user guides.

[MIT](LICENSE). Third-party licenses remain independent; see [third-party policy](THIRD_PARTY_NOTICES.md). No paid edition, support SLA or certification is offered.
