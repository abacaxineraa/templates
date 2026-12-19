
(* 

(* EXERCISE 1: translate the recursive algorithms below into CPS to make them TR. *)

type 'a tree =
  | Empty
  | Node of 'a tree * 'a * 'a tree

let random_tree h =
  let rec aux h =
    if h = 0 then Empty
    else Node (aux (h-1), Random.int 100, aux (h-1))
  in aux h

let t = random_tree 2

(** Finds all the elements in the tree satisfying a given predicate, collecting them into a list.
    This is like `filter`, but generalized to a tree. *)
let rec find_all (p : 'a -> bool) (t : 'a tree) (cont : 'a list -> 'r) : 'r =
  match t with
  | Empty ->
      cont []
  | Node (l, x, r) ->
      find_all p l (fun ls ->
        find_all p r (fun rs ->
          let result =
            if p x then ls @ (x :: rs)
            else ls @ rs
          in
          cont result))
(* 1.2 *)

(* Same idea, but it uses an accumulator to avoid an asymptotic time penalty arising from the
   repeated use of (@). 
      append at beginning of right branch is faster
      rs = the accumulator and the right branch *)
      
let rec find_all_v2 (p : 'a -> bool) (t : 'a tree)
    (acc : 'a list) (cont : 'a list -> 'r) : 'r =
  match t with
  | Empty ->
      cont acc
  | Node (l, x, r) ->
      find_all_v2 p r acc (fun acc ->
        let acc =
          if p x then x :: acc
          else acc
        in
        find_all_v2 p l acc cont)


type exp =
  | Var
  | Lit of float
  | Add of exp * exp
  | Mul of exp * exp

let rec eval (v : float) (e : exp) : float = match e with
  | Var -> v
  | Lit a -> a
  | Add (e1, e2) -> eval v e1 +. eval v e2
  | Mul (e1, e2) -> eval v e1 *. eval v e2
(* stack + RPN if we want to make it TR and higher level *)


(* EXERCISE 3: translate this recursive function to CPS to make it TR *)
let rec even (n : int) = (n = 0) || (n > 0) && not (even (n-1))

(* HINT: first rewrite the function to use if-then-else and let-in to make the control flow
   explicit. *)

let rec even_tr n cont = 
if n = 0  || n > 0 then 
  even_tr (n-1) (fun x-> cont (not x))
else cont false (* toca incluir los escenarios!! *)


(* EXERCISE 3.5 *)

(* Can you find a way to rewrite `even` to be TR, using the same idea, without using
   CPS? *)

let rec even_tr2 n =
  if n = 0 then true
  else if n = 1 then false
  else even_tr2 (n-2)




(* EXERCISE 4: translate these recursive functions to CPS *)

let rec sum n = if n = 0 then 0 
else n + sum (n-1) (* remember the first class? *)

let rec sum_v2 n return = if n = 0 then return 0
else sum_v2 (n-1) (fun x -> return n+x) (* dont forget the nested resturns!! *)


let rec sum_tr n acc = if n = 0 then acc 
else sum_tr (n-1) (acc+n) (* remember the second class? *)
(* ^ This algorithm is _already_ TR!
   Yes, we can still translate it to CPS. Something interesting happens (or rather, doesn't happen)
   to the continuation in this case. *)

(* return ends up being the identity bc nothing happens after the recursive call *)

*)


(* EXERCISE: translate the following programs to be TR using CPS. *)
let rec map f l = match l with
  | [] -> []
  | x :: xs -> f x :: map f xs
    (* ^ On this line you have a choice: does `f x` happen before, or after, `map f xs`?
       (The OCaml specification does not fix a particular evaluation order on the arguments to
       constructors.)
       When you translate to CPS you have to decide exactly what order these happen in.
       Do the translation twice, once for each possible order. *)

let rec filter p l = match l with
  | [] -> []
  | x :: xs -> if p x then x :: filter p xs else filter p xs

    (* ^ Here, there is no choice: `filter p xs` definitely happens _after_ `p x`, due to the
       semantics of `if-then-else.
       However, we can consider this alternative implementation of `filter`, which does things in a
       different order, but is equivalent: *)

let rec filter p l = match l with
  | [] -> []
  | x :: xs ->
      let ys = filter p xs in
      if p x then x :: ys else ys

(* You should translate both such implementations of `filter` to see the difference. *)
