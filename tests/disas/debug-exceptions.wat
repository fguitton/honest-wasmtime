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
;;       stp     x29, x30, [sp, #-0x10]!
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
;;       ldr     x0, [x2, #8]
;;       ldr     x1, [x0, #0x18]
;;       stur    x0, [sp, #0x18]
;;       mov     x0, sp
;;       cmp     x0, x1
;;       b.lo    #0x22c
;;   48: stur    x2, [sp]
;;       mov     x0, x2
;;       stur    x2, [sp, #0x10]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x35, slot at FP-0xb0, locals , stack 
;;       ╰─╼ breakpoint patch: wasm PC 0x35, patch bytes [72, 1, 0, 148]
;;       ldur    x0, [sp, #0x10]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x37, slot at FP-0xb0, locals , stack 
;;       ╰─╼ breakpoint patch: wasm PC 0x37, patch bytes [70, 1, 0, 148]
;;       ldur    x0, [sp, #0x10]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x3d, slot at FP-0xb0, locals , stack 
;;       ╰─╼ breakpoint patch: wasm PC 0x3d, patch bytes [68, 1, 0, 148]
;;       mov     w1, #0x2a
;;       stur    w1, [sp, #8]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x3f, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;       ╰─╼ breakpoint patch: wasm PC 0x3f, patch bytes [65, 1, 0, 148]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x40, slot at FP-0xb0, locals , stack 
;;       ╰─╼ breakpoint patch: wasm PC 0x40, patch bytes [64, 1, 0, 148]
;;       stur    w1, [sp, #8]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x42, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;       ╰─╼ breakpoint patch: wasm PC 0x42, patch bytes [62, 1, 0, 148]
;;       ldur    x2, [sp, #0x10]
;;       bl      #0x4dc
;;   88: ldur    x0, [sp, #0x10]
;;       mov     x19, x2
;;       ldr     x4, [x0, #0x20]
;;       ldr     w3, [x4]
;;       mov     w5, w3
;;       add     x5, x5, #0x20
;;       ldr     w6, [x4, #4]
;;       cmp     x5, x6
;;       b.hi    #0x1ac
;;   ac: ldur    x0, [sp, #0x18]
;;       add     w6, w3, #0x20
;;       str     w6, [x4]
;;       mov     w8, #2
;;       movk    w8, #0x400, lsl #16
;;       ldr     x7, [x0, #0x20]
;;       add     x1, x7, w3, uxtw
;;       str     w8, [x7, w3, uxtw]
;;       ldur    x0, [sp, #0x10]
;;       ldr     x8, [x0, #0x28]
;;       ldr     w8, [x8, #8]
;;       add     x9, x7, #4
;;       str     w8, [x9, w3, uxtw]
;;       mov     x9, #0x20
;;       add     x10, x7, #8
;;       str     w9, [x10, w3, uxtw]
;;       mov     w11, #0x2a
;;       str     w11, [x1, #0x18]
;;       mov     x2, x19
;;       str     w2, [x1, #0x10]
;;       mov     w13, #0
;;       str     w13, [x1, #0x14]
;;       ldur    x2, [sp, #0x10]
;;       bl      #0x514
;;       ├─╼ exception frame offset: SP = FP - 0xb0
;;       ╰─╼ exception handler: tag=0, context at [SP+0x10], handler=0x110
;;       b       #0x1e4
;;  110: mov     w1, w0
;;       mov     x2, #0x20
;;       adds    x1, x1, x2
;;       cset    x2, hs
;;       tst     w2, #0xff
;;       b.ne    #0x214
;;  128: ldur    x3, [sp, #0x18]
;;       ldr     x2, [x3, #0x28]
;;       cmp     x1, x2
;;       b.hi    #0x1fc
;;  138: mov     x4, #0
;;       ldr     x3, [x3, #0x20]
;;       add     x0, x3, w0, uxtw
;;       cmp     x1, x2
;;       csel    x0, x4, x0, hi
;;       ldr     w0, [x0, #0x18]
;;       stur    w0, [sp, #8]
;;       ldur    x0, [sp, #0x10]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x48, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;       ╰─╼ breakpoint patch: wasm PC 0x48, patch bytes [7, 1, 0, 148]
;;       ldur    x1, [sp, #0x10]
;;       ldr     x0, [x1, #0x38]
;;       ldr     x2, [x1, #0x48]
;;       ldur    x3, [sp, #0x10]
;;       blr     x0
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x4a, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;  170: ldur    x0, [sp, #0x10]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x4a, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;       ╰─╼ breakpoint patch: wasm PC 0x4a, patch bytes [0, 1, 0, 148]
;;       nop
;;       ├─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x4b, slot at FP-0xb0, locals , stack 
;;       ╰─╼ breakpoint patch: wasm PC 0x4b, patch bytes [255, 0, 0, 148]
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
;;  1ac: mov     w3, #2
;;  1b0: movk    w3, #0x400, lsl #16
;;  1b4: ldur    x0, [sp, #0x10]
;;  1b8: ldr     x5, [x0, #0x28]
;;  1bc: ldr     w4, [x5, #8]
;;  1c0: mov     w5, #0x20
;;  1c4: mov     w6, #0x10
;;  1c8: ldur    x2, [sp, #0x10]
;;  1cc: bl      #0x408
;;  1d0: ldur    x0, [sp, #0x18]
;;  1d4: ldr     x5, [x0, #0x20]
;;  1d8: add     x1, x5, w2, uxtw
;;  1dc: mov     x3, x2
;;  1e0: b       #0xec
;;  1e4: mov     w3, #9
;;  1e8: ldur    x2, [sp, #0x10]
;;  1ec: bl      #0x470
;;  1f0: ldur    x2, [sp, #0x10]
;;  1f4: bl      #0x4a8
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x42, slot at FP-0xb0, locals , stack I32 @ slot+0x8
;;  1f8: udf     #0xc11f
;;  1fc: mov     w3, #0xfe
;;  200: ldur    x2, [sp, #0x10]
;;  204: bl      #0x470
;;  208: ldur    x2, [sp, #0x10]
;;  20c: bl      #0x4a8
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x37, slot at FP-0xb0, locals , stack 
;;  210: udf     #0xc11f
;;  214: mov     w3, #0xfe
;;  218: ldur    x2, [sp, #0x10]
;;  21c: bl      #0x470
;;  220: ldur    x2, [sp, #0x10]
;;  224: bl      #0x4a8
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x37, slot at FP-0xb0, locals , stack 
;;  228: udf     #0xc11f
;;  22c: stur    x2, [sp, #0x10]
;;  230: mov     w3, #0
;;  234: bl      #0x470
;;  238: ldur    x2, [sp, #0x10]
;;  23c: bl      #0x4a8
;;       ╰─╼ debug frame state (after previous inst): func key DefinedWasmFunction(StaticModuleIndex(0), DefinedFuncIndex(0)), wasm PC 0x34, slot at FP-0xb0, locals , stack 
;;  240: udf     #0xc11f
