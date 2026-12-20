;;! target = 'x86_64'
;;! test = 'optimize'
;;! flags = '-Wgc -Wfuel=0 -Ccollector=copying'

(module
  (type $a (array (mut anyref)))

  (func $copy (param (ref $a) i32 (ref $a) i32 i32)
    (array.copy $a $a (local.get 0) (local.get 1) (local.get 2) (local.get 3) (local.get 4))
  )
)
;; function u0:0(i64 vmctx, i64, i32, i32, i32, i32, i32) tail {
;;     ss0 = explicit_slot 4, align = 4
;;     ss1 = explicit_slot 4, align = 4
;;     region0 = 112 ""
;;     region1 = 90 ""
;;     region2 = 239 ""
;;     region3 = 248 ""
;;     region4 = 109 ""
;;     region5 = 184 ""
;;     region6 = 65 ""
;;     region7 = 204 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+24
;;     sig0 = (i64 vmctx) -> i8 tail
;;     fn0 = colocated u805306368:12 sig0
;;     stack_limit = gv2
;;
;;                                 block0(v0: i64, v1: i64, v2: i32, v3: i32, v4: i32, v5: i32, v6: i32):
;;                                     v168 = stack_addr.i64 ss0
;;                                     store notrap aligned region6 v2, v168
;;                                     v169 = stack_addr.i64 ss1
;;                                     store notrap aligned region7 v4, v169
;; @0020                               v7 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0020                               v8 = load.i64 notrap aligned region2 v7
;; @0020                               v9 = iconst.i64 1
;; @0020                               v10 = iadd v8, v9  ; v9 = 1
;; @0020                               v11 = iconst.i64 0
;; @0020                               v12 = icmp sge v10, v11  ; v11 = 0
;; @0020                               brif v12, block2, block3(v10)
;;
;;                                 block2 cold:
;;                                     v178 = iadd.i64 v8, v9  ; v9 = 1
;; @0020                               store notrap aligned region2 v178, v7
;; @0020                               v14 = call fn0(v0), stack_map=[i32 @ ss0+0, i32 @ ss1+0]
;; @0020                               v16 = load.i64 notrap aligned region2 v7
;; @0020                               jump block3(v16)
;;
;;                                 block3(v23: i64):
;; @002b                               v24 = iconst.i64 6
;; @002b                               v25 = iadd v23, v24  ; v24 = 6
;; @002b                               v22 = uextend.i64 v6
;; @002b                               v26 = iadd v25, v22
;;                                     v179 = iconst.i64 0
;;                                     v180 = icmp sge v26, v179  ; v179 = 0
;; @002b                               brif v180, block4, block5(v26)
;;
;;                                 block4 cold:
;; @002b                               store.i64 notrap aligned region2 v26, v7
;; @002b                               v30 = call fn0(v0), stack_map=[i32 @ ss0+0, i32 @ ss1+0]
;; @002b                               v32 = load.i64 notrap aligned region2 v7
;; @002b                               jump block5(v32)
;;
;;                                 block5(v145: i64):
;;                                     v167 = load.i32 notrap aligned region6 v168
;; @002b                               trapz v167, user16
;; @002b                               v35 = load.i64 notrap aligned readonly can_move region3 v7+32
;; @002b                               v33 = uextend.i64 v167
;; @002b                               v36 = iadd v35, v33
;; @002b                               v37 = iconst.i64 16
;; @002b                               v38 = iadd v36, v37  ; v37 = 16
;; @002b                               v39 = load.i32 user2 readonly region5 v38
;; @002b                               v41 = uextend.i64 v3
;; @002b                               v45 = iadd v41, v22
;; @002b                               v40 = uextend.i64 v39
;; @002b                               v46 = icmp ugt v45, v40
;; @002b                               trapnz v46, user17
;;                                     v161 = load.i32 notrap aligned region7 v169
;; @002b                               trapz v161, user16
;; @002b                               v59 = uextend.i64 v161
;; @002b                               v62 = iadd v35, v59
;; @002b                               v64 = iadd v62, v37  ; v37 = 16
;; @002b                               v65 = load.i32 user2 readonly region5 v64
;; @002b                               v67 = uextend.i64 v5
;; @002b                               v71 = iadd v67, v22
;; @002b                               v66 = uextend.i64 v65
;; @002b                               v72 = icmp ugt v71, v66
;; @002b                               trapnz v72, user17
;; @002b                               v97 = load.i64 notrap aligned region4 v7+40
;; @002b                               v51 = iconst.i64 20
;; @002b                               v52 = iadd v36, v51  ; v51 = 20
;;                                     v171 = iconst.i64 2
;;                                     v172 = ishl v41, v171  ; v171 = 2
;; @002b                               v56 = iadd v52, v172
;;                                     v181 = iconst.i64 0
;;                                     v182 = select_spectre_guard v46, v181, v56  ; v181 = 0
;;                                     v183 = select_spectre_guard v46, v181, v22  ; v181 = 0
;;                                     v184 = select_spectre_guard v72, v181, v183  ; v181 = 0
;;                                     v176 = ishl v184, v171  ; v171 = 2
;; @002b                               v99 = uadd_overflow_trap v182, v176, user2
;; @002b                               v98 = iadd v35, v97
;; @002b                               v100 = icmp ugt v99, v98
;; @002b                               trapnz v100, user2
;; @002b                               v78 = iadd v62, v51  ; v51 = 20
;;                                     v174 = ishl v67, v171  ; v171 = 2
;; @002b                               v82 = iadd v78, v174
;;                                     v185 = select_spectre_guard v72, v181, v82  ; v181 = 0
;; @002b                               v106 = uadd_overflow_trap v185, v176, user2
;; @002b                               v107 = icmp ugt v106, v98
;; @002b                               trapnz v107, user2
;; @002b                               brif v184, block6, block9
;;
;;                                 block6:
;;                                     v149 = load.i32 notrap aligned region6 v168
;;                                     v151 = load.i32 notrap aligned region7 v169
;; @002b                               v108 = icmp.i64 ult v182, v185
;; @002b                               v113 = iadd.i64 v182, v176
;; @002b                               v114 = iadd.i64 v185, v176
;; @002b                               v115 = ireduce.i32 v184
;; @002b                               v116 = iadd.i32 v5, v115
;; @002b                               brif v108, block7(v182, v185, v5), block8(v113, v114, v116)
;;
;;                                 block7(v117: i64, v118: i64, v119: i32):
;; @002b                               v122 = load.i32 user2 little region5 v118
;; @002b                               store user2 little region5 v122, v117
;;                                     v186 = iconst.i64 4
;; @002b                               v126 = iadd v118, v186  ; v186 = 4
;; @002b                               v129 = icmp eq v126, v114
;; @002b                               v124 = iadd v117, v186  ; v186 = 4
;;                                     v187 = iconst.i32 1
;; @002b                               v128 = iadd v119, v187  ; v187 = 1
;; @002b                               brif v129, block9, block7(v124, v126, v128)
;;
;;                                 block8(v130: i64, v131: i64, v132: i32):
;; @002b                               v54 = iconst.i64 4
;; @002b                               v138 = isub v131, v54  ; v54 = 4
;; @002b                               v141 = load.i32 user2 little region5 v138
;; @002b                               v136 = isub v130, v54  ; v54 = 4
;; @002b                               store user2 little region5 v141, v136
;; @002b                               v142 = icmp eq v138, v185
;; @002b                               v139 = iconst.i32 1
;; @002b                               v140 = isub v132, v139  ; v139 = 1
;; @002b                               brif v142, block9, block8(v136, v138, v140)
;;
;;                                 block9:
;; @002f                               jump block1
;;
;;                                 block1:
;; @002f                               store.i64 notrap aligned region2 v145, v7
;; @002f                               return
;; }
