;; 例 7: Scheme 内部调用约定 (5 个参数的非尾调用)
(rv64 '(lambda (f) (fx+ 1 (f 10 20 30 40 50))) '(np-impose-calling-conventions) #t 3)
(rv64 '(lambda (x y) (if (fx< x y) 'lt 'ge)) '() #t 3)
(exit)
