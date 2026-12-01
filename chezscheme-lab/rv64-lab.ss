;; rv64-lab.ss -- 在任意宿主机上观察 Chez Scheme 为 RV64G 生成的代码
;;
;; 前提: 已在 Chez Scheme 源码树中执行过
;;   ./configure && make && make bootquick XM=trv64le
;; 由 run.sh 设置 CHEZ_XPATCH 指向 xc-trv64le/s/xpatch。

(load (or (getenv "CHEZ_XPATCH")
          (errorf 'rv64-lab "please set CHEZ_XPATCH to .../xc-trv64le/s/xpatch")))

;; (rv64 expr [passes] [asm?] [opt-level])
;;   passes : 要打印输出的 pass 名字列表, 如 '(np-convert-closures); #t 表示全部
;;   asm?   : 是否打印 RV64 汇编
(define rv64
  (case-lambda
    [(expr) (rv64 expr '() #t 3)]
    [(expr passes) (rv64 expr passes #t 3)]
    [(expr passes asm?) (rv64 expr passes asm? 3)]
    [(expr passes asm? level)
     (parameterize ([print-gensym #f]
                    [optimize-level level]
                    [debug-level 0]
                    [generate-inspector-information #f]
                    [generate-procedure-source-information #f]
                    [enable-arithmetic-left-associative #t]
                    [#%$assembly-output (and asm? (current-output-port))])
       (#%$np-tracer passes)
       (let-values ([(op get) (open-bytevector-output-port)])
         (compile-to-port (list expr) op))
       (#%$np-tracer '())
       (flush-output-port (current-output-port)))]))

;; 只看前端 (cp0/cptypes/cpletrec...) 优化后的源码级结果
(define (front expr level)
  (parameterize ([print-gensym #f]
                 [optimize-level level]
                 [expand/optimize-output (current-output-port)]
                 [#%$assembly-output #f])
    (let-values ([(op get) (open-bytevector-output-port)])
      (compile-to-port (list expr) op))))
