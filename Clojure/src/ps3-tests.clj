; Source - https://stackoverflow.com/a/32240331
; Posted by Tim X
; Retrieved 2026-11-25, License - CC BY-SA 3.0

(def debug-level 30)

(defn debug [lvl prefix val]
  (if (>= lvl debug-level)
    (println (str prefix ": " val))))
(defn debug1 [prefix v]
  (debug 10 prefix v))

(defn debug2 [prefix v]
  (debug 20 prefix v))






;for this HMM, the hidden states are just the categories Start, N, and V.
(def hidden-states '(Start N V))
;the observations are the words Call, me, and Ishmael.
(def vocabulary '(Call me Ishmael))

;we are given the transition and observation distributions
(def theta-transition-Start '(0 0.9 0.1))
(def theta-transition-N '(0 0.3 0.7))
(def theta-transition-V '(0 0.8 0.2) )

(def theta-transition-dists-1
  (list
    theta-transition-Start
    theta-transition-N
    theta-transition-V))


;there is no theta-observation-Start

(def theta-observation-N '(0.1 0.5 0.4))
(def theta-observation-V '(0.8 0.1 0.1))

(def theta-observation-dists-1
  (list
    theta-observation-N
    theta-observation-V))


(defn dist-lookup
  "gets the distribution over states for a given state
   from the list of dists"
  [state states dists]
  (if (= state (first states)) (first dists) 
    (dist-lookup state (rest states) (rest dists))))

(defn log2 [n] (/ (Math/log n) (Math/log 2)))

(defn logsumexp
  "given a list of log-vals: exponentiates, sums, and re-logs them"
  [log-vals]
  (let [mx (apply max log-vals)]
    (+ mx
      (log2
        (apply +
          (map (fn [z] (Math/pow 2 z))
            (map (fn [x] (- x mx)) log-vals)))))))

(defn logscore-categorical
  "log probability of word 'outcome' given the vocabulary 'outcomes'
   and the list of categorical outcome probabilities 'params'"
  [outcome outcomes params]
  (if (= outcome (first outcomes))
    (let [prob (first params)
          log-prob (log2 prob)] 
      (debug1 :outcome outcome)
      (debug1 :prob prob)
      log-prob)
    (logscore-categorical outcome (rest outcomes) (rest params))))

;Problem 1  - score-next-state-word

(defn score-next-state-word 
  [curr-state next-state next-word t-dists o-dists]
  (debug1 :score-next-state-word-input {:curr-state curr-state :next-state next-state :next-word next-word})
  (let [t-dist (dist-lookup curr-state hidden-states t-dists)
        o-dist (dist-lookup next-state (rest hidden-states) o-dists)
        log-t-prob (logscore-categorical next-state hidden-states t-dist)
        log-o-prob (logscore-categorical next-word vocabulary o-dist)
        result (+ log-t-prob log-o-prob)
        result_in_p (Math/pow 2 result)]
    (debug1 :score-next-state-word-output {:log2-probability result :probability result_in_p})
    result))
  

;Problem 2  - compute-next-observation-marginal

(defn compute-next-observation-marginal
  "get log marginal probability of next word being 
    'next-observation' given 'curr-state'"
  [curr-state next-observation t-dists o-dists]
  (debug1 :compute-next-observation-marginal-input {:curr-state curr-state :next-observation next-observation})
  (let [log-probs
        (map (fn [next-state]
               (score-next-state-word curr-state next-state next-observation t-dists o-dists))
             (rest hidden-states))
    result (logsumexp log-probs)]
      (debug1 :compute-next-observation-marginal-output result)
      result))
   

;Problem 3  - score-next-states-words

(defn score-next-states-words
  "compute log prob of going from 'curr-state'
    to sequence of states 'next-states'
    and emmitting sequence of words 'next-words'"
  [curr-state next-states next-words t-dists o-dists]
  (debug1 :score-next-states-words-input {:curr-state curr-state :next-states next-states :next-words next-words})
  ;use recursion to compute the log prob of the sequence of states and words
  (if (empty? next-states)
    0
    (+ (score-next-state-word curr-state (first next-states) (first next-words) t-dists o-dists)
       (score-next-states-words (first next-states) (rest next-states) (rest next-words) t-dists o-dists))))
  



;Problem 4  - compute-next-words-marginal

(defn compute-next-words-marginal
  "get the log marginal prob of sequence 'next-words' given 'curr-state'"
  [curr-state next-words t-dists o-dists]
  (debug1 :compute-next-words-marginal-input {:curr-state curr-state :next-words next-words})
  ;use recursion to compute the log marginal probability of the sequence of words
  (if (empty? next-words)
    0
    (let [log-probs
          (map (fn [next-state]
                 (+ (score-next-state-word curr-state next-state (first next-words) t-dists o-dists)
                    (compute-next-words-marginal next-state (rest next-words) t-dists o-dists)))
               
               (rest hidden-states))
          result (logsumexp log-probs)]
        (debug1 :compute-next-words-marginal-output result)
        result)))
  


;Problem 6  - compute-hidden-prior
(defn compute-hidden-prior 
  "get log prior probability 'list-of-states' given transition 
    distributions 't-dists'"
  [list-of-states t-dists]
  (debug1 :compute-hidden-prior-input {:states list-of-states})
  (let [states (if (= 'Start (first list-of-states)) (rest list-of-states) list-of-states)
        result (loop [previous-state 'Start
                      remaining-states states
                      log-prior 0]
                 (if (empty? remaining-states)
                   log-prior
                   (let [next-state (first remaining-states)
                         transition-dist (dist-lookup previous-state hidden-states t-dists)
                         transition-log-prob (logscore-categorical next-state hidden-states transition-dist)]
                     (recur next-state (rest remaining-states) (+ log-prior transition-log-prob)))))]
    (debug1 :compute-hidden-prior-output result)
    result))



;Problem 7  - compute-likelihood-of-words

(defn compute-likelihood-of-words
  "Likelihood (of hidden states) = conditional probability
  of the words in the list-of-words given the list-of-states"
  [list-of-states list-of-words o-dists]
  (debug1 :compute-likelihood-of-words-input {:states list-of-states :words list-of-words})
  (let [states (if (= 'Start (first list-of-states)) (rest list-of-states) list-of-states)
        result (loop [remaining-states states
                      remaining-words list-of-words
                      log-likelihood 0]
                 (cond
                   (empty? remaining-states) log-likelihood
                   (empty? remaining-words) log-likelihood
                   :else
                   (let [state (first remaining-states)
                         word (first remaining-words)
                         observation-dist (dist-lookup state (rest hidden-states) o-dists)
                         word-log-prob (logscore-categorical word vocabulary observation-dist)]
                     (recur (rest remaining-states) (rest remaining-words)
                            (+ log-likelihood word-log-prob)))))]
    (debug1 :compute-likelihood-of-words-output result)
    result))
  

;Problem 8  - compute-hidden-posterior

(defn compute-hidden-posterior
  "computes log posterior probability of the 'list-of-states' 
   given the observed 'list-of-words'"
  [list-of-states list-of-words t-dists o-dists]
  (debug1 :compute-hidden-posterior-input {:states list-of-states :words list-of-words})
  (let [states (if (= 'Start (first list-of-states)) (rest list-of-states) list-of-states)
        prior (compute-hidden-prior states t-dists)
        likelihood (compute-likelihood-of-words states list-of-words o-dists)
        result (+ prior likelihood)]
    (debug1 :compute-hidden-posterior-output {:log2-prior prior :log2-likelihood likelihood :log2-posterior result})
    result))
  

;Problem 10 - compute-next-words-marginal-mem
;same as prob 4 but with memoization
(def compute-next-words-marginal-mem
  "(like compute-next-words-marginal, but with memoization)
  gets the log marginal prob of sequence 'next-words' given 'curr-state'"
  (memoize
    compute-next-words-marginal))
     

