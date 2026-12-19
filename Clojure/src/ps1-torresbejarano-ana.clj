;; Problem 1
;; Define a variable `year`
(def year 2026)


;; Problem 5
;; Define a function `add-up`
(defn add-up [x y] (+ x y))

;; Problem 6
;; Define a function `is-it-four?` 
;;   (Note: Don't forget the question mark in the name!)
(defn is-it-four? [x] (= x 4))


;; Problem 7
; Add your code in the indicated space below
; (so that the symbol `problem-7` evaluates to `true`)

(def problem-7 ;<-- do not edit this
  (= (quote    ;<-- do not edit this

      platypus
		; ~~ your code here! ~~
      ) 'platypus) ;<-- do not edit this
)              ;<-- do not edit this


;; Problem 8
;; Define a function `func` and an expression `expr` 
;; s.t. (= 3 (apply func expr)) evaluates to true
(defn func [x y] (+ x y))
(def expr [1 2])



;; Problem 9
;; Define a function `both-same-type?`
;;   (Note: Don't forget the question mark in the name!)
(defn both-same-type? [x y] (= (type x) (type y)))

;; Problem 10
;; Define a function `list-longer-than?`
;;   (Note: Don't forget the question mark in the name!)
(defn list-longer-than? [n lst] (< n (count lst)))

;; Problem 11
;; Define a function `dot-product`
(defn dot-product [x y]
  (apply + (map * x y)))

;; Problem 12
;; Define a function `swap-arg-order`
(defn swap-arg-order [f]
  (fn [x y] (f y x)))
;; or 
;; #(f %2 %1)


;; Problem 13
;; Define a higher order function `g`
;; s.t. (= 100(g (fn [x] (* x x )))) evaluates to true
(defn g [f] (f 10))


;; Problem 14
;; Define a function `absval`
(defn absval [x]
  (-> (* x x)
      (Math/sqrt)))


;; Problem 15
;; Define expressions `exp-13-1`, `exp-13-2`, `exp-13-3`, and `exp-13-4`
(def exp-13-1 '(+ 10 3))
(def exp-13-2 '(+ 12 1))
(def exp-13-3 '(+ 5 8))
(def exp-13-4 '(+ 4 9))
;; for defn : we need [] even if empty


;; Problem 16
;; Define a function `third`
(defn third [lst] (nth lst 2))
;; nth = for vectors, lists, and sequences
;; get = for maps and vectors (at key)


;; Problem 17
;; [let's import and define `sqrt` and `abs` from Java.lang.Math for the example]
(defn sqrt [x] (Math/sqrt x))
(defn abs [x] (Math/abs x))

;; Define a function `compose`
(defn compose [f g]
  (fn [x] (f (g x))))

;; Problem 18
;; Define a function `first-two`
(defn first-two [lst]
  (cons (nth lst 0)
        (list (nth lst 1))))
;; or simpler:
;; take 2 lst



;; Problem 19
;; Define a function `remove-second`
(defn remove-second [lst]
  (cons (nth lst 0)
        (-> (rest lst) (rest))))
;; or simpler:
;; (concat [(nth lst 0)] (drop 2 lst))
;; drop = the opposite of take


;; Problem 20
;; Define a function `add-to-end`
(defn add-to-end [lst x]
 (if (empty? lst)
	(list x)
	(cons (first lst) (add-to-end (rest lst) x))))


;; Problem 21
;; Define a function `reverse-list`
;;            (Note that this function will overwrite a built in function.
;;             This is okay.)
(defn reverse-list [lst]
  (if (empty? lst)
    '()
    (add-to-end (reverse-list (rest lst)) (first lst))))

;; Problem 22
;; Define a function `count-to-1`
(defn count-to-1 [n]
  (if (= n 0)
    '()
    (cons n (count-to-1 (dec n)))))

;; (cons 1 (cons 2 '())) => (1 2)
;; conj collection e : at the end
;; cons e lst : at the beginning
;; the argument order is different

;; Problem 23
;; Define a function `count-to-n`d
(defn count-to-n [n]
  ;; to define helper function locally: (letfn [f] (...))
(reverse-list (count-to-1 n)))


;; Problem 24
;; Define a function `get-max`
(defn get-max [lst]
  (letfn [(max-helper [lst winner]
            (if (empty? lst)
              winner
              (max-helper (rest lst) (if (> (first lst) winner) (first lst) winner))))]
    (max-helper lst (first lst))))
;; letfn [()] ;; accepts list
;; let [] ;; accepts bindings,  fn can be directly defined in let, but not recursive

;; (let my_var '())
;; (first my_var) ; => nil

;; Problem 25
;; Define a function `greater-than-five?`
(defn greater-than-five? [lst] 
  (map (fn [x] (> x 5)) lst))

;; Problem 26
;; Define a function `concat-three`
(defn concat-three [x y z]
  (if (empty? x)
    (if (empty? y)
      z
      (cons (first y) (concat-three x (rest y) z)))
    (cons (first x) (concat-three (rest x) y z))))

;; Problem 27
;; Define a function `sequence-to-power`
(defn sequence-to-power [lst n]
  (if (= n 0)
    '()
    (concat lst (sequence-to-power lst (dec n)))))

;; (def my_var '(1 2 3))
;; ;; (let [my_var '(1 2 3)]
;; ;;   (...)) ;; only inside
;; (sequence-to-power my_var 3) ; => ((1 2 3) (1 2 3) (1 2 3)))

;; Problem 28
;; Define a function `in-L-star?`
(def L #{'(a)})
(defn in-L-star? [lst]
  (if (empty? lst)
    true
    (and (= (first lst) 'a)
         (in-L-star? (rest lst)))))
