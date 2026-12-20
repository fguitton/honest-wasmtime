;;! target = "aarch64"
;;! test = "compile"
;;! flags = ["-Wexceptions=yes", "-Wgc=yes", "-Dguest-debug=yes"]

(module
  (tag $t (param i32))
  (import "" "host" (func))
  (func (export "main")
    (block $b (result i32)
      (try_table (catch $t $b)
        (drop (i32.const 42))
        (throw $t (i32.const 42)))
      i32.const 0)
    (call 0)
    (drop)))
;; wasm[0]::function[1]:
;;       ldur    x16, [x2, #8]
;;       ldur    x16, [x16, #0x10]
;;       add     x16, x16, #0xd0
;;       cmp     sp, x16
;;       b.hs    #0x18
;;       b       #0x4b8
;;   18: stp     x29, x30, [sp, #-0x10]!
;;       mov     x29, sp
;;       stp     x27, x28, [sp, #-0x10]!
;;       stp     x25, x26, [sp, #-0x10]!
;;       stp     x23, x24, [sp, #-0x10]!
;;       stp     x21, x22, [sp, #-0x10]!
;;       stp     x19, x20, [sp, #-0x10]!
;;       stp     d14, d15, [sp, #-0x10]!
;;       stp     d12, d13, [sp, #-0x10]!
;;       stp     d10, d11, [sp, #-0x10]!
;;       stp     d8, d9, [sp, #-0x10]!
;;       sub     sp, sp, #0x20
;;       stur    x2, [sp]
;;       mov     x0, x2
;;       stur    x2, [sp, #0x10]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x35, slot at FP-0xb0, locals , stack 
;;       ╰─╼ breakpoint patch: wasm PC 0x35, patch bytes [86, 1, 0, 148]
;;       ldur    x0, [sp, #0x10]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x37, slot at FP-0xb0, locals , stack 
;;       ╰─╼ breakpoint patch: wasm PC 0x37, patch bytes [84, 1, 0, 148]
;;       ldur    x0, [sp, #0x10]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x3d, slot at FP-0xb0, locals , stack 
;;       ╰─╼ breakpoint patch: wasm PC 0x3d, patch bytes [82, 1, 0, 148]
;;       mov     w1, #0x2a
;;       stur    w1, [sp, #8]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x3f, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;       ╰─╼ breakpoint patch: wasm PC 0x3f, patch bytes [79, 1, 0, 148]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x40, slot at FP-0xb0, locals , stack 
;;       ╰─╼ breakpoint patch: wasm PC 0x40, patch bytes [78, 1, 0, 148]
;;       stur    w1, [sp, #8]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x42, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;       ╰─╼ breakpoint patch: wasm PC 0x42, patch bytes [76, 1, 0, 148]
;;       ldur    x2, [sp, #0x10]
;;       bl      #0x514
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x42, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;   88: ldur    x0, [sp, #0x10]
;;       ldr     x0, [x0, #0x20]
;;       ldr     w3, [x0]
;;       mov     w1, w3
;;       add     x1, x1, #0x20
;;       ldr     w4, [x0, #4]
;;       cmp     x1, x4
;;       b.hi    #0x19c
;;   a8: add     w1, w3, #0x20
;;       str     w1, [x0]
;;       mov     w1, #2
;;       movk    w1, #0x400, lsl #16
;;       ldur    x0, [sp, #0x10]
;;       ldr     x4, [x0, #8]
;;       ldr     x4, [x4, #0x18]
;;       add     x0, x4, w3, uxtw
;;       str     w1, [x4, w3, uxtw]
;;       ldur    x1, [sp, #0x10]
;;       ldr     x4, [x1, #0x28]
;;       ldr     w4, [x4, #8]
;;       str     w4, [x0, #4]
;;       mov     x4, #0x20
;;       str     w4, [x0, #8]
;;       mov     w5, #0x2a
;;       str     w5, [x0, #0x18]
;;       str     w2, [x0, #0x10]
;;       mov     w7, #0
;;       str     w7, [x0, #0x14]
;;       ldur    x2, [sp, #0x10]
;;       bl      #0x54c
;;       ├─╼ exception frame offset: SP = FP - 0xb0
;;       ├─╼ exception handler: tag=0, context at [SP+0x10], handler=0x104
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x42, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;       b       #0x1e0
;;  104: mov     w12, w0
;;       mov     x13, #0x20
;;       adds    x12, x12, x13
;;       b.hs    #0x210
;;  114: ldur    x1, [sp, #0x10]
;;       ldr     x14, [x1, #8]
;;       ldr     x13, [x14, #0x20]
;;       cmp     x12, x13
;;       b.hi    #0x1f8
;;  128: mov     x15, #0
;;       ldr     x1, [x14, #0x18]
;;       add     x0, x1, w0, uxtw
;;       cmp     x12, x13
;;       csel    x0, x15, x0, hi
;;       ldr     w0, [x0, #0x18]
;;       stur    w0, [sp, #8]
;;       ldur    x0, [sp, #0x10]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x48, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;       ╰─╼ breakpoint patch: wasm PC 0x48, patch bytes [25, 1, 0, 148]
;;       ldur    x1, [sp, #0x10]
;;       ldr     x0, [x1, #0x38]
;;       ldr     x2, [x1, #0x48]
;;       ldur    x3, [sp, #0x10]
;;       blr     x0
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x4a, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;  160: ldur    x0, [sp, #0x10]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x4a, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;       ╰─╼ breakpoint patch: wasm PC 0x4a, patch bytes [18, 1, 0, 148]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x4b, slot at FP-0xb0, locals , stack 
;;       ╰─╼ breakpoint patch: wasm PC 0x4b, patch bytes [17, 1, 0, 148]
;;       add     sp, sp, #0x20
;;       ldp     d8, d9, [sp], #0x10
;;       ldp     d10, d11, [sp], #0x10
;;       ldp     d12, d13, [sp], #0x10
;;       ldp     d14, d15, [sp], #0x10
;;       ldp     x19, x20, [sp], #0x10
;;       ldp     x21, x22, [sp], #0x10
;;       ldp     x23, x24, [sp], #0x10
;;       ldp     x25, x26, [sp], #0x10
;;       ldp     x27, x28, [sp], #0x10
;;       ldp     x29, x30, [sp], #0x10
;;       ret
;;  19c: mov     x19, x2
;;  1a0: mov     w3, #2
;;  1a4: movk    w3, #0x400, lsl #16
;;  1a8: ldur    x0, [sp, #0x10]
;;  1ac: ldr     x0, [x0, #0x28]
;;  1b0: ldr     w4, [x0, #8]
;;  1b4: mov     w5, #0x20
;;  1b8: mov     w6, #0x10
;;  1bc: ldur    x2, [sp, #0x10]
;;  1c0: bl      #0x3e4
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x42, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;  1c4: ldur    x0, [sp, #0x10]
;;  1c8: ldr     x0, [x0, #8]
;;  1cc: ldr     x0, [x0, #0x18]
;;  1d0: add     x0, x0, w2, uxtw
;;  1d4: mov     x3, x2
;;  1d8: mov     x2, x19
;;  1dc: b       #0xe4
;;  1e0: mov     w3, #9
;;  1e4: ldur    x2, [sp, #0x10]
;;  1e8: bl      #0x44c
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x42, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;  1ec: ldur    x2, [sp, #0x10]
;;  1f0: bl      #0x484
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x42, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;  1f4: udf     #0xc11f
;;  1f8: mov     w3, #0xfe
;;  1fc: ldur    x2, [sp, #0x10]
;;  200: bl      #0x44c
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x37, slot at FP-0xb0, locals , stack 
;;  204: ldur    x2, [sp, #0x10]
;;  208: bl      #0x484
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x37, slot at FP-0xb0, locals , stack 
;;  20c: udf     #0xc11f
;;  210: mov     w3, #0xfe
;;  214: ldur    x2, [sp, #0x10]
;;  218: bl      #0x44c
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x37, slot at FP-0xb0, locals , stack 
;;  21c: ldur    x2, [sp, #0x10]
;;  220: bl      #0x484
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x37, slot at FP-0xb0, locals , stack 
;;  224: udf     #0xc11f
