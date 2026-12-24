#lang scribble/manual
@title{Kiln: Experimental Embedded Racket Platform}
@author{TurLamAI}

Kiln is an experimental Racket-native MCU compiler and development tool.
Its initial native pipeline compiles a restricted, trusted subset of ordinary
@tt{racket/base} to LLVM IR and Cortex-M4 machine code. Package installation,
synthetic ELF builds, resource accounting and simulator experiments have
automated acceptance tests. No physical board, production firmware,
real-time bound or safety certification is claimed.

@section{Getting Started}

Use Racket 9.3 and the repository's linked package installation:

@verbatim|{
raco pkg install --auto --name kiln --link .
kiln capabilities --json
kiln doctor --json
kiln new hello
kiln check-project hello
kiln build hello --target synthetic-cortex-m4 --output firmware.elf
kiln size firmware.elf --target synthetic-cortex-m4
kiln run hello --target qemu-mps2-an386 --expect 42
}|

Ensure the Racket launcher directory is on PATH. Native experiments require
@tt{opt-20}, @tt{clang-20} and @tt{ld.lld-20}; the simulator additionally
requires @tt{qemu-system-arm}. The full native and simulator CI scope is
Linux; macOS and Windows package installation is tested separately.

The scaffold returns 42. Build writes a new ELF and never overwrites an
existing destination. Size uses the same synthetic memory accounting as
build. Run independently builds a temporary simulator image and checks the
explicit expected integer; it does not execute the previously built ELF.

@section{Machine Interface}

Operations except help return one JSON envelope with schema version 1.
Inspect status and diagnostics, not human terminal text. Exit zero means
the operation completed successfully; doctor success alone does not
qualify installed tools. Unknown or unverified native stack usage remains
JSON null. The 512-byte stack reservation is not measured consumption.

Only trusted source and projects may be supplied: official Racket expansion
can execute host code. Kiln is not a sandbox and has no flash or erase command.

@section{Direction}

Ordinary @tt{#lang racket/base} modules use the official host expander and
standard packages. Compatibility follows actual semantics and resource
constraints, not library membership. Unsupported semantics must be rejected
rather than silently changed. LLVM native AOT is the sole initial backend.

@section{Canonical Contracts}

The @hyperlink["https://github.com/turlamai-labs/kiln/blob/main/docs/README.md"]{documentation map}
routes canonical specifications. The
@hyperlink["https://github.com/turlamai-labs/kiln/blob/main/docs/kiln-cli.md"]{CLI guide}
and its
@hyperlink["https://github.com/turlamai-labs/kiln/blob/main/docs/kiln-cli.zh-CN.md"]{Chinese version}
describe experimental commands and limitations.

@section{Validation Boundary}

Compiler differential tests, LLVM verification, actual ELF accounting,
restricted machine-code analysis and QEMU startup/result tests are distinct
evidence layers. Simulator success is not board support, full-language
coverage, whole-firmware stack proof or production readiness.

@include-section["api-reference.scrbl"]

@section{License and Support}

Original repository contents are MIT licensed. Third-party dependencies retain
their own licenses. No paid edition, SLA, LTS or safety qualification is offered.
