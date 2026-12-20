# Honest Wasmtime fork guide

The [workspace](Cargo.toml) is based on upstream
[52.0.0-rc.1](https://github.com/bytecodealliance/wasmtime/releases/tag/v52.0.0-rc.1)
(`452fe4fd5fcc01f8a7b8e5338cebea1d573c82b0`). Identify a build by the fork
revision, lockfile, compiler, target and Cargo features. The upstream version
alone cannot identify the ABI or establish deployment status.

## Host and enclave

Compile the component ahead of time on the host for the agreed x86-64 Linux
CPU baseline. The host enables Cranelift and the parallel compilation feature.
Mini disables parallel compilation in its engine configuration. The enclave
executes authenticated artifacts with the `sgx` feature. Both roles use
`std`, `runtime`, `gc-drc` and `component-model-memory64-only` with defaults
disabled. Keep execution synchronous, with fuel, epoch interruption and
explicit traps. See the [feature definitions](crates/wasmtime/Cargo.toml).

[Build configuration](crates/wasmtime/build.rs) excludes Teaclave from
native OS support. [VM dispatch](crates/wasmtime/src/runtime/vm/sys/mod.rs)
selects the custom backend before Unix when `target_vendor = "teaclave"`.
The embedding supplies the custom virtual-memory and trap hooks. A Linux
build with `sgx` enabled cannot establish this target selection. In builds
without native signals the [module registry](crates/wasmtime/src/runtime/module/registry.rs)
uses store-local metadata for backtraces. Native signal builds retain the
process registry.

The [loader](crates/wasmtime/src/engine/serialization.rs) checks architecture,
shared compiler settings, tunables and features. Teaclave skips OS equality
and ISA flag checks because the AOT target differs and CPUID may be filtered.
The embedder must establish the artifact's authenticity, CPU compatibility
and provenance before unsafe deserialization. The engine section uses
revision 4, with bit 6 set for the memory64-only ABI (68). The cache key
includes this byte. Rebuild artifacts when changing versions. Disabling
package version checks cannot make earlier layouts loadable.

## Component and compiler contracts

- [Translation](crates/environ/src/component/translate.rs) requires
  unshared memory64 in component core modules and synchronous linear-memory
  canonical options. [Reallocation](crates/wasmtime/src/runtime/component/func/options.rs)
  uses four i64 arguments and an i64 result. Typed and dynamic calls share
  [pointer and length handling](crates/wasmtime/src/runtime/component/func.rs).
  Absolute field offsets must survive crossing 4 GiB. The store-owned limiter
  bounds guest memory independently of application state.
- The explicit stack check precedes frame allocation. Keep the overflow
  builtin and [prologue expectations](tests/disas/stack-overflow-without-signals-based-traps-x86_64.wat)
  in sync. Native images require [heap and table Spectre guards](tests/disas/explicit-trap-spectre.wat).
  Fuelled images require loop-invariant code motion disabled.
- [Alias regions](crates/cranelift/src/alias_region.rs) use at most 256
  IDs per function. When VM layouts change, reconcile the hot keys with the
  compiler output, check collisions and regenerate disassembly expectations.

## Consumer migration

The [memory64 regressions](crates/wasmtime/tests/memory64_backports.rs)
use wasmparser 0.264.0. The matching Mini candidate uses the upstream
wit-component memory width detection. Its wit-bindgen 0.64.0 patch skips
the wasm32 archive on wasm64 and exports the wasm64 realloc function. Verify
identical, subtype and supertype tag imports against the locked parser.

Use a distinct fuel schedule. In `dynamic_growth_fuel_boundary` a successful
one-page request consumes five units. At a budget of five, the fuel trap
occurs after the memory grows. A refused request avoids the deferred page
charge. A caller must discard trapped execution state before replay.
Keep epoch cancellation separate from deterministic accounting.

Update the consumer's source digest, mirror, locks, feature profile and AOT
provenance together. Compare results, transcripts, fuel and replay on the
same admitted inputs. Qualify the actual Teaclave build, measured enclave
and restoration separately before deployment.
