# Experimental unified CLI

[中文](kiln-cli.zh-CN.md)

From the repository root, run `racket kiln-tools/kiln-cli.rkt --help`, `racket kiln-tools/kiln-cli.rkt capabilities --json`, `racket kiln-tools/kiln-cli.rkt check main.rkt`, or `racket kiln-tools/kiln-cli.rkt elf-resources firmware.elf flash 0x08000000 16384 ram 0x20000000 3584`. The example layout is synthetic. The shared dispatcher delegates to the existing source and ELF interfaces without rewriting their reports or exit codes. All operations except help emit one JSON envelope. Trusted-source expansion may execute host code; no sandbox, flash, target execution, or artifact generation. The package now declares a Racket launcher named `kiln`; installation smoke tests are pending.

Use `racket kiln-tools/kiln-cli.rkt doctor --json` for read-only PATH discovery of the LLVM 20 experiment tools and optional QEMU. Exit 0 means the report was produced, not that the environment is ready. Inspect native_tools_present and per-tool available; versions and target compatibility remain unverified. Paths are local environment details.

Install from the repository root with `raco pkg install --auto --name kiln --link .`. Ensure the Racket launcher directory is on PATH, then run `kiln capabilities --json`, `kiln doctor --json`, or `kiln check main.rkt`. The repository-relative commands remain available. No public release is implied.

Create an experimental project with `kiln new hello`, then `kiln check hello/main.rkt`. The explicit destination must not exist; its parent must exist. The command writes main.rkt and an informational kiln.json manifest, with target unconfigured. It never overwrites existing files. If a write fails after directory creation, partial output remains for inspection. No build integration or board selection yet.

`kiln check-project hello` now reads the v1 manifest for source checking. Only the fixed main.rkt path and unconfigured target are admitted; entry and integer_width drive compilation. Unknown fields, unsupported versions and target selections are rejected. The manifest is no longer solely informational for source checking. Projects must be trusted, including their files and links; this is not a filesystem sandbox. No native build yet.

If `kiln` is not on PATH after installation, inspect the Racket user/system console directories using `racket -l setup/dirs -e '(list (find-user-console-bin-dir) (find-console-bin-dir))'` and add the appropriate directory to PATH. CI verifies the installed executable directly in those directories.

Experimental native build: `kiln build hello --target synthetic-cortex-m4 --output firmware.elf`. Requires opt-20, clang-20 and ld.lld-20 on PATH, 32-bit integer width, O0, synthetic layout. Never overwrites output. Trusted source only. Reports flash/static RAM accounting and 512 bytes reserved stack, not actual stack consumption. No board or execution qualification. CI pending.

Inspect a built ELF with `kiln size firmware.elf --target synthetic-cortex-m4`. Uses the same region accounting as build. The explicit target selects an accounting layout, not proof of board compatibility. Native stack use remains null; 512 bytes is the layout reservation. Read-only, JSON output. CI pending.

Simulator-only project execution: `kiln run hello --target qemu-mps2-an386 --expect 42`. Linux CI scope, trusted source, LLVM 20 and QEMU required. Compiles a separate temporary observer image, not the previously built hardware-layout ELF. Explicit signed i32 expectation checks startup and result; no device operations. External processes have bounded waits. CI pending.

The installed CLI integration gate exercises capabilities, doctor, new, check-project, build, size and run on Linux. It checks exit codes, JSON envelopes, build/size equality and rejection of an incorrect expected result while preserving the built ELF. This new combined gate is pending CI.
