;; 例 9: 调试工具与优化开关（对应“编译器调试方法”一节）
(define (section title) (printf "\n===== ~a =====\n" title))
(define (compile-quietly expr)
  (let-values ([(op get) (open-bytevector-output-port)])
    (compile-to-port (list expr) op)))

;;; ---------- 观察工具 ----------
(section "expand-output: do 循环展开成 letrec")
(parameterize ([print-gensym #f] [expand-output (current-output-port)] [#%$assembly-output #f])
  (compile-quietly '(lambda (n) (do ([i 0 (+ i 1)]) ((= i n)) (display i)))))

(section "expand/optimize-output: cp0 内联 + 常量折叠")
(parameterize ([print-gensym #f] [expand/optimize-output (current-output-port)] [#%$assembly-output #f])
  (compile-quietly '(lambda (v) (let ([double (lambda (x) (* x 2))]) (+ (double 21) (double v))))))

(section "print-gensym #t")
(parameterize ([print-gensym #t] [expand-output (current-output-port)] [#%$assembly-output #f])
  (compile-quietly '(lambda (x) (let ([y (car x)]) (cons y y)))))
(section "print-gensym #f")
(parameterize ([print-gensym #f] [expand-output (current-output-port)] [#%$assembly-output #f])
  (compile-quietly '(lambda (x) (let ([y (car x)]) (cons y y)))))

(section "$np-tracer: 名字写错时的报错")
(guard (c [#t (display-condition c) (newline)])
  (#%$np-tracer '(np-expand-primitives)))
(section "$np-tracer: $np-expand-primitives 把 car 变成 mref")
(rv64 '(lambda (p) (car p)) '($np-expand-primitives) #f 3)

(section "$assembly-output: compile-to-port")
(rv64 '(lambda (p) (car p)) '() #t 3)

(section "$assembly-output: compile-file 写到 .asm 文件")
(with-output-to-file "/tmp/ex9-first.ss"
  (lambda () (pretty-print '(define (first p) (car p))))
  'replace)
(parameterize ([optimize-level 3] [compile-file-message #f] [print-gensym #f]
               [#%$assembly-output (open-output-file "/tmp/ex9-first.asm" 'replace)])
  (compile-file "/tmp/ex9-first.ss" "/tmp/ex9-first.so")
  (close-output-port (#%$assembly-output)))
(printf "已写入 /tmp/ex9-first.asm\n")

;;; ---------- 优化开关 ----------
(define double-expr '(lambda (v) (let ([double (lambda (x) (* x 2))]) (+ (double 21) (double v)))))
(section "run-cp0 关闭")
(parameterize ([run-cp0 (lambda (cp0 x) x)]) (front double-expr 3))

(define inline-expr '(lambda (v)
                       (define (f x) (list (+ x 1) (+ x 2) (+ x 3)))
                       (list (f v) (f (* v 2)))))
(section "cp0-score-limit 默认 20")
(front inline-expr 3)
(section "cp0-score-limit 0")
(parameterize ([cp0-score-limit 0]) (front inline-expr 3))

(define tr-expr '(lambda (x) (if (pair? x) (car x) (vector-ref x 0))))
(section "enable-type-recovery #t（optimize-level 2）")
(front tr-expr 2)
(section "enable-type-recovery #f（optimize-level 2）")
(parameterize ([enable-type-recovery #f]) (front tr-expr 2))

(section "$suppress-primitive-inlining #t")
(parameterize ([#%$suppress-primitive-inlining #t]) (rv64 '(lambda (p) (car p)) '() #t 3))

(define loop-expr '(lambda (n) (let loop ([i 0] [acc 0]) (if (fx= i n) acc (loop (fx+ i 1) (fx+ acc i))))))
(section "generate-interrupt-trap #f")
(parameterize ([generate-interrupt-trap #f]) (rv64 loop-expr '() #t 3))

(section "$loop-unroll-limit 3（没有 profile 数据时不展开）")
(parameterize ([#%$loop-unroll-limit 3]) (rv64 loop-expr '() #t 3))

(define common-expr '(lambda (a)
                       (letrec ([f (lambda (x) (list (car x) (cdr x) (cadr x) (+ a 3)))]
                                [g (lambda (x) (list (car x) (cdr x) (cadr x) (+ a 4)))])
                         (list f g))))
(section "commonization-level 0")
(front common-expr 3)
(section "commonization-level 9")
(parameterize ([commonization-level 9]) (front common-expr 3))

(section "primdata.ss 的元数据: mifoldable 让常量下标的 vector-ref 被折叠")
(front '(lambda () (vector-ref '#(a b c) 1)) 3)
(section "primdata.ss 的签名: vector-ref 成功返回后 x 一定是 vector")
(front '(lambda (x) (vector-ref x 0) (vector? x)) 2)

(section "陷阱: 类型矛盾的代码在 optimize-level 3 下被当作不可达")
(front '(lambda (v) (define (f x) (list (+ x 1))) (list (f v) (f (car v)))) 3)
(exit)
