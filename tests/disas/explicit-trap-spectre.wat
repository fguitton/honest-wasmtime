;;! target = "x86_64"
;;! test = "optimize"
;;! flags = "-Osignals-based-traps=n -Wmemory64 -Omemory-reservation=0x400000 -Omemory-guard-size=0x10000"

;; Without signals-based traps every linear-memory and table bounds check is an
;; explicit conditional trap, and the address used after it is still forced to
;; zero with `select_spectre_guard` when the check fails, so a mispredicted branch past the
;; trap cannot read outside the memory or table.

(module
  (memory i64 1)
  (table 4 funcref)
  (func (export "load") (param i64) (result i32)
    local.get 0
    i32.load offset=8)
  (func (export "store") (param i64 i32)
    local.get 0
    local.get 1
    i32.store)
  (func (export "get") (param i32) (result funcref)
    local.get 0
    table.get 0))
;; function u0:0(i64 vmctx, i64, i64) -> i32 tail {
;;     region0 = 123 ""
;;     region1 = 25 ""
;;     region2 = 215 ""
;;     region3 = 105 ""
;;     region4 = 171 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+16
;;     sig0 = (i64 vmctx) -> i8 tail
;;     sig1 = (i64 vmctx, i8) tail
;;     sig2 = (i64 vmctx) tail
;;     fn0 = colocated u805306368:41 sig0
;;     fn1 = colocated u805306368:39 sig1
;;     fn2 = colocated u805306368:40 sig2
;;     stack_limit = gv2, handler = fn0
;;
;;                                 block0(v0: i64, v1: i64, v2: i64):
;; @004a                               v3 = load.i64 notrap aligned region3 v0+64
;; @004a                               v4 = iconst.i64 12
;; @004a                               v5 = isub v3, v4  ; v4 = 12
;; @004a                               v6 = icmp ugt v2, v5
;; @004a                               brif v6, block2, block3
;;
;;                                 block2 cold:
;; @004a                               v9 = iconst.i8 1
;; @004a                               call fn1(v0, v9)  ; v9 = 1
;; @004a                               call fn2(v0)
;; @004a                               trap user1
;;
;;                                 block3:
;; @004a                               v10 = load.i64 notrap aligned can_move region2 v0+56
;; @004a                               v14 = iconst.i64 0
;; @004a                               v11 = iadd v10, v2
;; @004a                               v12 = iconst.i64 8
;; @004a                               v13 = iadd v11, v12  ; v12 = 8
;; @004a                               v15 = select_spectre_guard v6, v14, v13  ; v14 = 0
;; @004a                               v16 = load.i32 little region4 v15
;; @004d                               jump block1
;;
;;                                 block1:
;; @004d                               return v16
;; }
;;
;; function u0:1(i64 vmctx, i64, i64, i32) tail {
;;     region0 = 123 ""
;;     region1 = 25 ""
;;     region2 = 215 ""
;;     region3 = 105 ""
;;     region4 = 171 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+16
;;     sig0 = (i64 vmctx) -> i8 tail
;;     sig1 = (i64 vmctx, i8) tail
;;     sig2 = (i64 vmctx) tail
;;     fn0 = colocated u805306368:41 sig0
;;     fn1 = colocated u805306368:39 sig1
;;     fn2 = colocated u805306368:40 sig2
;;     stack_limit = gv2, handler = fn0
;;
;;                                 block0(v0: i64, v1: i64, v2: i64, v3: i32):
;; @0054                               v4 = load.i64 notrap aligned region3 v0+64
;; @0054                               v5 = iconst.i64 4
;; @0054                               v6 = isub v4, v5  ; v5 = 4
;; @0054                               v7 = icmp ugt v2, v6
;; @0054                               brif v7, block2, block3
;;
;;                                 block2 cold:
;; @0054                               v10 = iconst.i8 1
;; @0054                               call fn1(v0, v10)  ; v10 = 1
;; @0054                               call fn2(v0)
;; @0054                               trap user1
;;
;;                                 block3:
;; @0054                               v11 = load.i64 notrap aligned can_move region2 v0+56
;; @0054                               v13 = iconst.i64 0
;; @0054                               v12 = iadd v11, v2
;; @0054                               v14 = select_spectre_guard v7, v13, v12  ; v13 = 0
;; @0054                               store.i32 little region4 v3, v14
;; @0057                               jump block1
;;
;;                                 block1:
;; @0057                               return
;; }
;;
;; function u0:2(i64 vmctx, i64, i32) -> i64 tail {
;;     region0 = 123 ""
;;     region1 = 25 ""
;;     region2 = 93 ""
;;     region3 = 211 ""
;;     region4 = 117 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+16
;;     sig0 = (i64 vmctx) -> i8 tail
;;     sig1 = (i64 vmctx, i8) tail
;;     sig2 = (i64 vmctx) tail
;;     sig3 = (i64 vmctx, i32, i64) -> i64 tail
;;     fn0 = colocated u805306368:41 sig0
;;     fn1 = colocated u805306368:39 sig1
;;     fn2 = colocated u805306368:40 sig2
;;     fn3 = colocated u805306368:6 sig3
;;     stack_limit = gv2, handler = fn0
;;
;;                                 block0(v0: i64, v1: i64, v2: i32):
;; @005c                               v3 = load.i64 notrap aligned region3 v0+80
;; @005c                               v4 = ireduce.i32 v3
;; @005c                               v5 = icmp uge v2, v4
;; @005c                               brif v5, block2, block3
;;
;;                                 block2 cold:
;; @005c                               v8 = iconst.i8 3
;; @005c                               call fn1(v0, v8)  ; v8 = 3
;; @005c                               call fn2(v0)
;; @005c                               trap user1
;;
;;                                 block3:
;; @005c                               v10 = load.i64 notrap aligned region2 v0+72
;; @005c                               v14 = iconst.i64 0
;; @005c                               v9 = uextend.i64 v2
;; @005c                               v11 = iconst.i64 3
;; @005c                               v12 = ishl v9, v11  ; v11 = 3
;; @005c                               v13 = iadd v10, v12
;; @005c                               v15 = select_spectre_guard v5, v14, v13  ; v14 = 0
;; @005c                               v16 = load.i64 notrap aligned region4 v15
;; @005c                               v17 = iconst.i64 -2
;; @005c                               v18 = band v16, v17  ; v17 = -2
;; @005c                               brif v16, block5(v18), block4
;;
;;                                 block4 cold:
;; @005c                               v20 = iconst.i32 0
;; @005c                               v22 = call fn3(v0, v20, v9)  ; v20 = 0
;; @005c                               jump block5(v22)
;;
;;                                 block5(v19: i64):
;; @005e                               jump block1
;;
;;                                 block1:
;; @005e                               return v19
;; }
