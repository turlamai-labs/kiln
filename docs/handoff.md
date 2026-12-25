# Implementation handoff

## Current bounded outcome

M0 is complete. At `5e7303f38af65a6d4ec411c2f8b7e53a80713e78`, the experimental restricted source-to-ELF pipeline and installed CLI workflow have merged, including [#42](https://github.com/turlamai-labs/kiln/pull/42) and [successful Linux end-to-end CI](https://github.com/turlamai-labs/kiln/actions/runs/49115133634). Three-host package installation is tested. This does not close M1 under the [roadmap](roadmap.md): physical-board selection, toolchain/license review, ABI/evidence contract review and broader semantic evidence remain open. No physical board, timing bound or whole-firmware stack proof is qualified.

Central policy revision reread: `77a4abef7cc18cfb512eff365b3680b66c705f36`. [ADR 0005](adr/0005-llvm-native-aot.md) remains the backend decision. Quality-first development; no commercialization changes.

## Next bounded slice

Review the remaining M1 criteria in [#5](https://github.com/turlamai-labs/kiln/issues/5), [#6](https://github.com/turlamai-labs/kiln/issues/6) and [#7](https://github.com/turlamai-labs/kiln/issues/7). Record actual evidence and gaps before the maintainer go/no-go. F446RE and F767ZI are candidates, not selected boards. [#8](https://github.com/turlamai-labs/kiln/issues/8) remains the source-to-physical-board task. Keep the accepted low-voltage ADC/PWM/CAN scenario, no hazardous load or motor control. Do not freeze board layouts or widen support on simulator evidence alone.

Improve public API reference with Scribble and tested examples in a bounded slice. Use the [CLI guide](kiln-cli.md) for current commands. At every slice follow AGENTS, record source and policy SHAs, isolate writes, preserve existing tests, and require the Foundation gate. Issues own task state; the roadmap owns phase exits.

No release publication, physical measurement or independent reviewer is implied.
