(ns first) ;; folder.filename

(println "Hello world.")

(+ 1 3)
(cons 1 2)



(first (cons (rest (first '((1 2 (3 4) 5 6 7 (8 9 10) 11))))))
(rest (first '((1 2 (3 4) 5 6 7 (8 9 10) 11))))

(if true 0 1)