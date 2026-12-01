;; 例 3: 命名 let 循环 -> label/goto
(define src
  '(lambda (n)
     (let loop ([i 0] [acc 0])
       (if (fx= i n) acc (loop (fx+ i 1) (fx+ acc i))))))
(front src 3)
(rv64 src '(np-recognize-let np-convert-loops np-finalize-loops np-impose-calling-conventions) #t 3)
(exit)
