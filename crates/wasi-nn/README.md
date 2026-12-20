# wasmtime-wasi-nn

The experimental [wasi-nn](https://github.com/WebAssembly/wasi-nn) API
lets Wasm programs run inference through a host backend. Check the
[crate features](Cargo.toml) for OpenVINO, WinML, ONNX and PyTorch support.
Availability depends on the platform and installed libraries.

### Use

Select the ABI that matches the guest. Both expose a `WasiNnCtx::new`
constructor that takes backends and a graph registry. The crate's
[`preload` helper](src/lib.rs) builds that pair from named graph directories.

- For a core module, use [the WITX bindings](src/witx.rs) and
  `wasmtime_wasi_nn::witx::add_to_linker`.
- For a component, use [the WIT bindings](src/wit.rs) and
  `wasmtime_wasi_nn::wit::add_to_linker`. The host view pairs a mutable
  resource table with the context.

[examples]: examples
[wasi-nn]: https://github.com/WebAssembly/wasi-nn
[bindings]: https://crates.io/crates/wasi-nn

### Example

An end-to-end example demonstrating ML classification is included in [examples]:
`examples/classification-example` contains a standalone Rust project that uses
the [wasi-nn] APIs and is compiled to the `wasm32-wasip1` target using the
high-level `wasi-nn` [bindings].
