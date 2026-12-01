;; 例 1: 同一个 fx+ 在 optimize-level 3 与 2 下的代码
(printf "\n===== optimize-level 3 =====\n")
(rv64 '(lambda (x y) (fx+ x y)))
(printf "\n===== optimize-level 2 (safe) =====\n")
(rv64 '(lambda (x y) (fx+ x y)) '() #t 2)
(exit)
