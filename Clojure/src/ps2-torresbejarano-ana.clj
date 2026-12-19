(comment "Make sure that you follow the instructions carefully
          and use the right procedure names, inputs, and outputs.")

;; Problem 1: define a function `get-vocabulary`
(def moby-word-tokens '(CALL me Ishmael . Some years ago never mind
     how long precisely having little or no money in my purse , and
     nothing particular to interest me on shore , I thought I would
     sail about a little and see the watery part of the world .  It is
     a way I have of driving off the spleen , and regulating the
     circulation . Whenever I find myself growing grim about the mouth
     whenever it is a damp , drizzly November in my soul whenever I
     find myself involuntarily pausing before coffin warehouses , and
     bringing up the rear of every funeral I meet and especially
     whenever my hypos get such an upper hand of me , that it requires
     a strong moral principle to prevent me from deliberately stepping
     into the street , and methodically knocking people's hats off
     then , I account it high time to get to sea as soon as I can .
     This is my substitute for pistol and ball . With a philosophical
     flourish Cato throws himself upon his sword I quietly take to the
     ship .  There is nothing surprising in this . If they but knew it
     , almost all men in their degree , some time or other , cherish
     very nearly the same feelings toward the ocean with me .))

;see if w is in l
(defn member-of-list? [w l]
  (if (empty? l)
    false
    (if (= w (first l))
      true
      (member-of-list? w (rest l)))))

;; return list of all unique words in word-tokens
(defn get-vocabulary [word-tokens vocab]
 (if (empty? word-tokens)
     vocab
     (if (member-of-list? (first word-tokens) vocab)
      (get-vocabulary (rest word-tokens) vocab)
      (get-vocabulary (rest word-tokens)
                      (concat vocab (list (first word-tokens)))))))
                      ;; cons would add it at the beginning

(def moby-vocab (get-vocabulary moby-word-tokens '()))
;; (println '(moby-vocab))

;; Problem 02: define a function `get-count-of-word`

(defn get-count-of-word [w word-tokens count]
  (if (empty? word-tokens)
    count
    (if (= w (first word-tokens))
      (get-count-of-word w (rest word-tokens) (+ count 1))
      (get-count-of-word w (rest word-tokens) count))))


;; Problem 03: define a variable `moby-word-frequencies`

(defn get-word-counts [vocab word-tokens]
  (let [count-word (fn [w] 
                     (get-count-of-word w word-tokens 0))]
    (map count-word vocab)))


(def moby-word-frequencies
  (get-word-counts moby-vocab moby-word-tokens))


;; Problem 04: write a function `sample-uniform-BOW-sentence`

(defn flip [p]
  (if (< (rand 1) p)
    true
    false))

(defn normalize [params]
  (let [sum (apply + params)]
    (map (fn [x] (/ x sum)) params)))

(defn sample-categorical [outcomes params]
  (if (flip (first params))
    (first outcomes)
    (sample-categorical (rest outcomes) (normalize (rest params)))))

(defn create-uniform-distribution [outcomes]
  (let [num-outcomes (count outcomes)]
    (map (fn [x] (/ 1 num-outcomes))
	 outcomes))) ;; outputs the number list (params) only
     ;; maps x-> 1/total,, doesnt use x...
;; simpler: 
;; (defn create-uniform-distribution [outcomes]
;;   (let [num-outcomes (count outcomes)]
;;     (repeat num-outcomes (/ 1 num-outcomes)))

;; assume words are generated indpendently := uniform BOW model 
(defn sample-uniform-BOW-sentence [n vocab]
  (if (= n 0)
    '()
    (cons (sample-categorical
           vocab
           (create-uniform-distribution vocab))
          (sample-uniform-BOW-sentence (- n 1) vocab))))



;; Problem 5: Define a function `compute-uniform-BOW-prob`
(defn compute-uniform-BOW-prob [vocab sentence]
;; because it's uniform, it'll be (1/|V|)^n where n is the length of the sentence and |V| is the size of the vocabulary
  (reduce * 1
  ;; repeat (times) (what to repeat)
          (repeat (count sentence) (/ 1 (count vocab)))))



;; Problem 7: Define a variable `moby-word-probabilities`
(defn sample-BOW-sentence [len vocabulary probabilities]
  (if (= len 0)
    '()
    (cons (sample-categorical vocabulary probabilities)
	  (sample-BOW-sentence (- len 1) vocabulary probabilities))))

(def moby-word-probabilities
  (normalize moby-word-frequencies))



;; Problem 9: Define a function lookup-probability
(defn lookup-probability [w outcomes probs]
  (if (empty? outcomes)
    0
    (if (= w (first outcomes))
      (first probs)
      (lookup-probability w (rest outcomes) (rest probs)))))

;; Problem 10: Define a function compute-BOW-prob
(defn compute-BOW-prob [sentence vocabulary probabilities]
  (reduce * 1
          (map (fn [w]
                 (lookup-probability w vocabulary probabilities))
               sentence)))



;; ;; 6
;; (println "Uniform sample:" (sample-uniform-BOW-sentence 3 moby-vocab))
;; (println "Uniform sample:" (sample-uniform-BOW-sentence 3 moby-vocab))
;; (println "Uniform sample:" (sample-uniform-BOW-sentence 3 moby-vocab))

;; (println "Uniform probability:"
;;          (compute-uniform-BOW-prob moby-vocab '(sample-uniform-BOW-sentence 3 moby-vocab)))

;; ;; 8
;; (println "Weighted sample:"
;;          (sample-BOW-sentence 3 moby-vocab moby-word-probabilities))
;; (println "Weighted sample:"
;;          (sample-BOW-sentence 3 moby-vocab moby-word-probabilities))
;; (println "Weighted sample:"
;;          (sample-BOW-sentence 3 moby-vocab moby-word-probabilities))


(println "BOW probability:"
         (compute-BOW-prob '(especially sail I) moby-vocab moby-word-probabilities))

(println "BOW probability:"
         (compute-BOW-prob '(as the about) moby-vocab moby-word-probabilities))

(println "BOW probability:"
         (compute-BOW-prob '(It flourish in) moby-vocab moby-word-probabilities))

(println "BOW probability:"
         (compute-BOW-prob '(I sail especially) moby-vocab moby-word-probabilities))