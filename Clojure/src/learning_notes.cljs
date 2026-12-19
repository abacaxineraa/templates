;; Basic:
(+ 1 2)
(if condition a b)
(let [x value] body)
(defn f [x] ...)
(fn [x] ...)
#(+ % 1)

;; Collections:
(first xs)
(rest xs)
(get m k)
(:key m)
(conj xs x) ;; add an element to a collection, () at end, [] at beginning, {} at beginning
(assoc m k v)
(update m k f)

;; Sequence processing:
(map f xs)
(filter p xs)
(reduce f init xs)
(mapcat f xs)
(frequencies xs)
(group-by f xs)

;; NLP:
(re-seq #"\w+" text)
(str/lower-case text)
(partition 2 1 tokens)

;; Pipelines:
(-> x ...)
(->> xs ...)

;; Destructuring:
(let [{:keys [a b]} m] ...)
(let [[a b] xs] ...)

;; Recursion:
(loop [state ...]
  (if ...
    ...
    (recur ...)))

;; Java:
(Math/abs -1)
(.toUpperCase "hello")


;; Given a corpus, normalize it, tokenize it, calculate word frequencies,
;; extract the most frequent words, and calculate bigrams.

(def corpus-text
  "The dog runs. The dog runs fast. The cat runs.")

(defn normalize-text
  [text]
  (-> text
      clojure.string/lower-case
      clojure.string/trim))

(defn tokenize-text
  [text]
  (re-seq #"\w+" ;; \w = word character, + = one or more
          (normalize-text text)))
;; (re-seq regex string)
;; => ("the" "dog" "runs" "the" "dog" "runs" "fast" "the" "cat" "runs")



(def tokens
  (tokenize-text corpus-text))

(def word-counts
  (frequencies tokens))
;; frequencies returns a map of each unique token to its frequency in the collection
;; => {"the" 3, "dog" 2, "runs" 3, "fast" 1, "cat" 1}

(def top-words
  (take 5
        (sort-by val > word-counts)))

(def bigram-counts
  (frequencies
   (partition 2 1 tokens)))
;; frequencies of adjacent pairs of tokens
;; => (("the" "dog") 2
;; => ("dog" "runs") 2 ...

{:tokens tokens
 :word-counts word-counts
 :top-words top-words
 :bigram-counts bigram-counts}
