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
;;     region0 = 112 ""
;;     region1 = 90 ""
;;     region2 = 215 ""
;;     region3 = 193 ""
;;     region4 = 234 ""
;;     sig0 = (i64 vmctx, i8) tail
;;     sig1 = (i64 vmctx) tail
;;     fn0 = colocated u805306368:40 sig0
;;     fn1 = colocated u805306368:41 sig1
;;
;;                                 block0(v0: i64, v1: i64, v2: i64):
;; @0047                               v3 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0047                               v4 = load.i64 notrap aligned region1 v3+24
;; @0047                               v5 = get_stack_pointer.i64 
;; @0047                               v6 = icmp ult v5, v4
;; @0047                               brif v6, block2, block3
;;
;;                                 block2 cold:
;; @004a                               v12 = iconst.i8 0
;; @0047                               call fn0(v0, v12)  ; v12 = 0
;; @0047                               call fn1(v0)
;; @0047                               trap user1
;;
;;                                 block3:
;; @004a                               v8 = load.i64 notrap aligned region3 v0+64
;; @004a                               v9 = iconst.i64 12
;; @004a                               v10 = isub v8, v9  ; v9 = 12
;; @004a                               v11 = icmp.i64 ugt v2, v10
;; @004a                               brif v11, block4, block5
;;
;;                                 block4 cold:
;; @004a                               v14 = iconst.i8 1
;; @004a                               call fn0(v0, v14)  ; v14 = 1
;; @004a                               call fn1(v0)
;; @004a                               trap user1
;;
;;                                 block5:
;; @004a                               v15 = load.i64 notrap aligned can_move region2 v0+56
;; @004a                               v19 = iconst.i64 0
;; @004a                               v16 = iadd v15, v2
;; @004a                               v17 = iconst.i64 8
;; @004a                               v18 = iadd v16, v17  ; v17 = 8
;; @004a                               v20 = select_spectre_guard v11, v19, v18  ; v19 = 0
;; @004a                               v21 = load.i32 little region4 v20
;; @004d                               jump block1
;;
;;                                 block1:
;; @004d                               return v21
;; }
;;
;; function u0:1(i64 vmctx, i64, i64, i32) tail {
;;     region0 = 112 ""
;;     region1 = 90 ""
;;     region2 = 215 ""
;;     region3 = 193 ""
;;     region4 = 234 ""
;;     sig0 = (i64 vmctx, i8) tail
;;     sig1 = (i64 vmctx) tail
;;     fn0 = colocated u805306368:40 sig0
;;     fn1 = colocated u805306368:41 sig1
;;
;;                                 block0(v0: i64, v1: i64, v2: i64, v3: i32):
;; @004f                               v4 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @004f                               v5 = load.i64 notrap aligned region1 v4+24
;; @004f                               v6 = get_stack_pointer.i64 
;; @004f                               v7 = icmp ult v6, v5
;; @004f                               brif v7, block2, block3
;;
;;                                 block2 cold:
;; @0054                               v13 = iconst.i8 0
;; @004f                               call fn0(v0, v13)  ; v13 = 0
;; @004f                               call fn1(v0)
;; @004f                               trap user1
;;
;;                                 block3:
;; @0054                               v9 = load.i64 notrap aligned region3 v0+64
;; @0054                               v10 = iconst.i64 4
;; @0054                               v11 = isub v9, v10  ; v10 = 4
;; @0054                               v12 = icmp.i64 ugt v2, v11
;; @0054                               brif v12, block4, block5
;;
;;                                 block4 cold:
;; @0054                               v15 = iconst.i8 1
;; @0054                               call fn0(v0, v15)  ; v15 = 1
;; @0054                               call fn1(v0)
;; @0054                               trap user1
;;
;;                                 block5:
;; @0054                               v16 = load.i64 notrap aligned can_move region2 v0+56
;; @0054                               v18 = iconst.i64 0
;; @0054                               v17 = iadd v16, v2
;; @0054                               v19 = select_spectre_guard v12, v18, v17  ; v18 = 0
;; @0054                               store.i32 little region4 v3, v19
;; @0057                               jump block1
;;
;;                                 block1:
;; @0057                               return
;; }
;;
;; function u0:2(i64 vmctx, i64, i32) -> i64 tail {
;;     region0 = 112 ""
;;     region1 = 90 ""
;;     region2 = 123 ""
;;     region3 = 34 ""
;;     region4 = 10 ""
;;     sig0 = (i64 vmctx, i8) tail
;;     sig1 = (i64 vmctx) tail
;;     sig2 = (i64 vmctx, i32, i64) -> i64 tail
;;     fn0 = colocated u805306368:40 sig0
;;     fn1 = colocated u805306368:41 sig1
;;     fn2 = colocated u805306368:7 sig2
;;
;;                                 block0(v0: i64, v1: i64, v2: i32):
;; @0059                               v3 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0059                               v4 = load.i64 notrap aligned region1 v3+24
;; @0059                               v5 = get_stack_pointer.i64 
;; @0059                               v6 = icmp ult v5, v4
;; @0059                               brif v6, block2, block3
;;
;;                                 block2 cold:
;; @005c                               v11 = iconst.i8 0
;; @0059                               call fn0(v0, v11)  ; v11 = 0
;; @0059                               call fn1(v0)
;; @0059                               trap user1
;;
;;                                 block3:
;; @005c                               v8 = load.i64 notrap aligned region3 v0+80
;; @005c                               v9 = ireduce.i32 v8
;; @005c                               v10 = icmp.i32 uge v2, v9
;; @005c                               brif v10, block4, block5
;;
;;                                 block4 cold:
;; @005c                               v13 = iconst.i8 3
;; @005c                               call fn0(v0, v13)  ; v13 = 3
;; @005c                               call fn1(v0)
;; @005c                               trap user1
;;
;;                                 block5:
;; @005c                               v15 = load.i64 notrap aligned region2 v0+72
;; @005c                               v19 = iconst.i64 0
;; @005c                               v14 = uextend.i64 v2
;; @005c                               v16 = iconst.i64 3
;; @005c                               v17 = ishl v14, v16  ; v16 = 3
;; @005c                               v18 = iadd v15, v17
;; @005c                               v20 = select_spectre_guard v10, v19, v18  ; v19 = 0
;; @005c                               v21 = load.i64 notrap aligned region4 v20
;; @005c                               v22 = iconst.i64 -2
;; @005c                               v23 = band v21, v22  ; v22 = -2
;; @005c                               brif v21, block7(v23), block6
;;
;;                                 block6 cold:
;; @005c                               v25 = iconst.i32 0
;; @005c                               v27 = call fn2(v0, v25, v14)  ; v25 = 0
;; @005c                               jump block7(v27)
;;
;;                                 block7(v24: i64):
;; @005e                               jump block1
;;
;;                                 block1:
;; @005e                               return v24
;; }
