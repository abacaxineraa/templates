
(* LESSON 1 *)
let my_var = -1

let a_float = 2.
let an_int = 5/2
             
             
(* plus + only works on ints, +. works on floats *)

let f1 = 5.0 /. 3.
let s1 = "comp " ^ "str concat";;




(* LESSON 2 *)
let rec sqrt (i:int) (n:int) : int =
  if (i*i) <= n then sqrt (i+1) n else
    i-1;;
  
sqrt 0 9;;
  
let rec is_prime (i:int) (n:int) : bool = 
  if i = n then true 
  else if n mod i = 0 then false 
  else is_prime (i+1) n;;

is_prime 2 8;;
is_prime 2 7;;



  
(* LESSON 3 *)
(* Rewriting sum to be tail-recursive. *)
(* non-tail-recursive implementation. *)

let rec sum n =
  if n = 0 then 0 else n + sum (n-1)

let sum n =
  (* Concept: inner helper function = non-tail recursive version
     locally (with let-in), so as not to expose to the user the extra
     
     partial_sum = la valeur accumulative, passed as arg *)
  let rec sum_tr n partial_sum =
    if n = 0 then partial_sum else
      sum_tr (n-1) (partial_sum + n)
  in
  sum_tr n 0

    (* recursive = the last operation performed before returning. *)


(* time: exponential
   space: linear *)
let rec fib n =
  if n = 0 then 0 else
  if n = 1 then 1 else
    fib (n-1) + fib (n-2)

      (* time: linear
   space: constant! (due to tail-call optimization) *)
let rec fib n a b =
  if n = 0 then a else
    fib (n-1) b (a + b)

(* a and b are the initial values, so a=b=1 *)


(* LESSON 4 *)

type name = string
let my_name : name = "jake"
type height_cm = int

(* TUPLES *)
let jake : name * height_cm = (my_name, 42)

type person = name * height_cm

(* Using tuples: *)
let is_tall (p : person) : bool = snd p > 178
(* For 2-tuple only, snd extracts the second component, fst the first.*)

(* To extract from larger tuples we can use _pattern matching_. *)
let is_tall ( (n, h) : person) : bool = h > 178

(* Or alternatively using let-in. *)
let is_tall (p : person) : bool =
  let (n, h) = p in
  h > 178


(* constructors*)
type hand = Rock | Paper | Scissors
    (*
       OCaml distinguishes constructors from variables by a case convention.
        - Constructors must begin with an uppercase letter.
        - Variables must begin with a lowercase letter. *)

let my_hand = Rock
let your_hand = Paper

(* if h1 beats h2 : bool *)
let beats (h1 : hand) (h2 : hand) : bool =
  match h1 with
  | Rock -> h2 = Scissors
  | Paper -> h2 = Rock
  | Scissors -> h2 = Paper

  (* to take into acount draws *)
type outcome = Win | Lose | Draw

let play h1 h2 : outcome =
  match h1 with
  | Rock ->
      (match h2 with
       | Rock -> Draw
       | Paper -> Lose
       | Scissors -> Win)
  | Paper ->
  (* alternative to parens begin-end syntax. *)
      begin match h2 with
        | Rock -> Win
        | Paper -> Draw
        | Scissors -> Lose
      end
  | Scissors ->
      (* Here the parens would be unnecessary since there aren't more branches below: *)
      match h2 with
      | Rock -> Lose
      | Paper -> Win
      | Scissors -> Draw

(* even better h1 = h2 at the beginning *)
let play h1 h2 =
  if h1 = h2 then Draw else
    match (h1, h2) with
    | (Scissors, Paper) -> Win
    | (Rock, Scissors) -> Win
    | (Paper, Rock) -> Win
    (* wildcard *)
    | _ -> Lose

(* The match-expression also allows embedding _side-conditions_ on patterns.  *)
let play (hs : hand * hand) : outcome =
  match hs with
  | (h1, h2) when h1 = h2 -> Draw (* must be new different variable names h1 <> h2 *)
  | (Scissors, Paper) -> Win
  | (Rock, Scissors) -> Win
  | (Paper, Rock) -> Win
  | _ -> Lose

(* let play (hs : hand * hand) : outcome =
  match hs with
  | (h, h) (* Same name twice! Forbidden. *) -> Draw
    ...
       let play (h1 : hand) (h2 : hand) : outcome =
         match h1, h2 with
         | _, h1 -> Draw
    (*   ^ this is introducing a new `h1` variable,
     bound to val `h2`, and _shadowing_ the outer `h1`. *) *)




(* constructors with fields *)


type color = Yellow | Blue | Green | Red
type symbol =
  | Number of int (* <- this is a field. The constructor `Number` carries with it an `int`. *)
  | Skip
  | Reverse
  | Plus2

type card = color * symbol
let green3 : card = (Green, Number 3)

let can_follow (c1 : card) (c2 : card) : bool =
  match (c1, c2) with (* simultaneous matching again *)
  | ( (color1, symbol1), (color2, symbol2) ) -> (* nested pattern matching: a tuple of tuples! *)
      color1 = color2 || symbol1 = symbol2

type number_of_result =
  | NotANumberCard (* Return this if the card isn't a Number card. *)
  | HereIsTheNumber of int (* Return this with the number if it is a Number card. *)

let number_of (c : card) : number_of_result =
  match c with
  | (_, Number n) -> HereIsTheNumber n
  | _ -> NotANumberCard




(* recursive types *)
type pile =
  | Empty (* needed!! in other languages its null *)
  | Extend of card * pile (* Recursive as it refers to itself in its definition *)

let my_hand = (* example hand with three cards in it. *)
  Extend (green3, Extend (green3, Extend ((Blue, Skip), Empty )))

let rec len (p : pile) : int =
  match p with
  | Empty -> 0
  | Extend (_, p) -> (* Shadowing the outer `p` *)
      1 + len p
      


      (* LESSON 5 *)
(* POLYMORPHISM aka generics *)

let f x = x
let g y x = y
let h x y =
  let _ = x + 1 in
  y


type 'a option =
  | None (* Return this in case of failure *)
  | Some of 'a (* Return this is case of success, together with the 'successful result'. *)
let make_number_card color n : card option (* <- returning a 'card option' *) =
  if 0 <= n && n <= 9 (* bounds-check `n` *)
  then Some (color, Number n)
  else None


let ex = 1 :: 2 :: 3 :: [] (* the list 1, 2, 3 *)
let ex = [1;2;3] (* same as before! *)



let rec len (l : 'a list) : int =
  match l with
  | [] -> 0
  | x :: xs -> (* since :: is an operator, the variables in the pattern go around it *)
      1 + len xs

let rec take n l = match n, l with
  | _, [] -> []
  | 0, _ -> []
  | n, x::xs -> x :: take (n-1) xs


let rec last n l =
  match n, l with
  | _, [] -> []
  | n, l when n = len l -> l
  | n, x::xs -> last n xs 
  


let rec append1 (y : 'a) (l : 'a list) =
  match l with
  | [] -> [y] (* alternatively: y :: [] *)
  | x  :: xs ->
      x :: append1 y xs


(* reversing a list: naive implementation *)
let rec rev (l : 'a list) : 'a list =
  match l with
  | [] -> []
  | x :: xs -> append1 x (rev xs)
  (* 1. reverse the rest of the list, then 2. stick `x` onto the end of that. *)

(* rev: optimized implementation, tail-recursive too. *)
let rev l =
  let rec rev_tr (l : 'a list) (acc : 'a list) : 'a list =
    match l with
    | [] -> acc
    | x :: xs -> rev_tr xs (x :: acc)
  in
  rev_tr l []


(* THEORY: function applications; partial applications.

   general principle of function application: If `f : A -> B` and `a : A`, then `f a : B`.
   Function application is _left-associative,_ so in the absence of explicit parentheses,
   `f a b` is really `(f a) b`.

   All functions of 'multiple inputs' are in reality functions that return functions.
   To see this, assume `f : A -> B -> C`, `a : A`, and `b : B`.
   Recall that arrow-type is right-associative, so `f : A -> (B -> C)`.
   Next, apply the general principle of function application above to the innermost application
   `f a`. Since `f : A -> (B -> C)` and `a : A`, we have `f a : B -> C`.
   Then, zooming out to `(f a) b`, we are applying the function computed from `f a` to the value
   `b`, so `(f a) b : C`. *)


(* An essential higher-order function: composition *)
let compose f g = fun x -> f (g x)
(* compose : ('b -> 'c) -> ('a -> 'b) -> ('a -> 'c) *)
let compose = fun f -> fun g -> fun x -> f (g x)
let compose = fun f g x -> f (g x)

let h = compose (fun x -> x + 1) (fun x -> x * 2)
  (*fun x -> (x * 2) + 1*)

(* Generalizing `twice` to a HOF that applies a function N times. *)
let rec times n f x =
  if n = 0 then x else f (times (n-1) f x)

let fib n = times n (fun (a, b) -> (b, a+b)) (0, 1)


let rec filter p l = match l with
  | [] -> []
  | x::xs ->
      let ys = filter p xs in
      if p x then x::ys else ys

let rec map f l = match l with
  | [] -> []
  | x::xs ->
      let ys = map f xs in
      f x :: ys


let rec fold_right (f : 'a -> 'b -> 'b) (l : 'a list) (e : 'b) : 'b =
  match l with
  | [] -> e
  | x::xs -> f x (fold_right f xs e)

(* We can think of `fold_right` as 'collapsing' the list down into some other type `'b` (of our
   choosing!). In the case of `map` and `filter`, the type `'b` will be some kind of list, but you
   can see from its type that `fold_right` is more general. *)

(* We recover `map` in terms of `fold_right` like this. *)

let map f l = fold_right (fun x ys -> f x :: ys) l []

(* We recover `filter` in terms of `fold_right` like this. *)

let filter p l = fold_right (fun x ys -> if p x then x :: ys else ys) l []

(* To illustrate the generality of `fold_right`, let's also implement `sum : int list -> int`, to
   add up all the elements of a list. *)

let sum l = fold_right (fun x y -> x + y) l 0

(* Of course, `sum` follows the exact same pattern, which we can see by writing it like this: *)

let rec sum l = match l with
  | [] -> 0 (* return a fixed value in the base case *)
  | x::xs ->
      let y = sum xs in
      x + y

(* EXAMPLES: working with lists and options together *)

(* Recall the type of 'optional values' that we use especially to represent failures. *)

(* type 'a option =
    | None
    | Some of 'a

In a comment, because it's already defined in the OCaml standard library and imported by default.*)

(* Now we can implement all kinds of searching procedures on lists. *)

(* Finds the first element of `l` satisfying `p` *)
let rec find (p : 'a -> bool) (l : 'a list) : 'a option =
  match l with
  | [] -> None
  | x::xs -> if p x then Some x else find p xs


(* In general, we can think of the function type `'a -> 'b option` as being a 'transformation from
   'a to 'b that might fail.' In light of this understanding, we can implement a variation on
   `find`, which, rather than find the first item in the list _satisfying_ `p`, finds the first
   item in the list that can be successfully transformed into something of type `'b`. *)

let rec first_transformable (f : 'a -> 'b option) (l : 'a list): 'b option =
  match l with
  | [] -> None
  | x::xs -> match f x with (* check if `f x` by pattern matching on its output *)
    | None -> first_transformable f xs
    | Some y -> Some y



      (* LESSON 6 *)

    (* CONTINUATION-PASSING STYLE (CPS): rewriting any function to be tail-recursive. *)
(* Key idea: introduce a higher-order accumulator, to store pending operations to be done after the recursive call. *)

(* rev but not TR  *)
let rec append l1 l2 = match l1 with
  | [] -> l2
  | x :: xs -> x :: append xs l2


let rec append_cps l1 l2 return = (* 1. Introduce the accumulator, called `return` ... *)
  match l1 with
  | [] -> return l2
    (* 2. ^ Call the `return` function in any position where the original function returned smth *)
  | x :: xs -> append_cps xs l2 (fun ys -> return (x::ys))
  (* the result of the rec call is represented as the input, `ys`, of the new accumulator *)
  
  (* kinda like adding to a future to do list to 

  A. x1::xs
      B. x2:xs
          ...
              xs...recurse
          ...
      B' return (x2::previous result)
  A' return (x1::previous result)

  so the info of the steps when returning is not kept in the stack
  *)

(* TERMINOLOGY: this higher-order accumulator, named 'return', is called a _continuation._ *)



(* - CPS programs are necessarily tail-recursive, and hence operate in O(1) _stack_ space.
   - However, they do need to allocate memory to store these function-objects that _represent_ a
     call stack. It's not enough to just store a pointer to the _code_ of the function, because the
     function also refers to variables that are not its parameters.

    DEFINITION. A bundle consisting of a code pointer together with the values of the variables at
    the time a function is defined is called a _closure._

   It's extremely useful to be able to bundle code together with some values that that code
   operates on. In fact, that's a central idea in object-oriented programming. In OOP, there are
   closures too, but we call them _objects._

   Therefore, the memory usage of a CPS program, in a big-O sense, is equal to the
   memory usage of the original program.
   The difference is in the _kind_ of memory!

   - The original program uses _stack memory_ which is fixed and generally small, ~8 MiB.
   - The CPS program uses _heap memory_ which is dynamic and can grow to entirely fill your
     computer's RAM, ~16~32~64 GiB.
   - The CPS translation does not affect time complexity either, in a big-O sense.
   - Practically speaking, there is constant-factor time penalty for using CPS, because of the heap
     memory allocations that are required for storing the function-objects. *)


(*
A function that was initially:
'a list -> 'a list -> 'a list
becomes:
'a list -> 'a list -> ('a list -> 'b) -> 'b 
*)
let rec append_cps (l1 : 'a list) (l2 : 'a list) return = match l1 with
  | [] -> return l2 (* (1) *)
  | x :: xs -> append_cps xs l2 (fun ys -> return (x :: ys)) (* (2) *)

(* I could have used 'b instead of 'r, but it is common to use 'r for the return type of a CPS
   program, standing for "return" or "result", and to distinguish it from generic type variables
   used for genuine data. *)


(* SPECIAL USES OF CPS: jumping over unecessary sections *)
(* With the ability to explicitly manipulate control flow using continuations, we can express
   certain forms of control flow that were previously _impossible!_ *)

   (* example that DOESNT optimize that much *)
let rec product l = match l with
  | [] -> 1
  | x :: xs -> if x = 0 then 0 else x * product xs

(* To begin, we simply translate into CPS, DOESNT change anything from above *)
let rec product l return =
  match l with
  | [] -> return 1
  | x :: xs -> if x = 0 then return 0 else product xs (fun y -> return (y * x))


(* solution: remember the initial continuation *)
let product l return_outside = (* give a distinct name to the outer continuation *)
  let rec go l return =
    match l with
    | [] -> return 1
    | x :: xs ->
        if x = 0 (* when we see a zero... *)
        then return_outside 0 (* directly call the outer continuation! *)
        else go xs (fun y -> return (y * x))
  in
  go l return_outside (* initial continuation of our loop is the outer continuation *)


type 'a tree =
  | Empty
  | Node of 'a tree * 'a * 'a tree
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
     

          (* with accumulator: you do the transformation to acc (the return value) *)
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


let rec even (n : int) = (n = 0) || (n > 0) && not (even (n-1))


(* In OCaml, the expression a || b && c is parsed with && having higher precedence than ||, making it equivalent to 
a || (b && c). *)
let rec even_tr n cont = 
if n = 0  then cont true
else if n > 0 then 
  even_tr (n-1) (fun x-> cont (not x))
else cont false (* toca incluir los escenarios!! *)


let rec sum n = if n = 0 then 0 
else n + sum (n-1) 

(* TO CPS: *)
let rec sum_v2 n return = if n = 0 then return 0
else sum_v2 (n-1) (fun x -> return n+x) (* dont forget the nested resturns!! *)


(* An example of non-CPS function to preorder traverse a tree *)
let rec tree_traverse (t : 'a tree) = 
  match t with
  | Empty -> []
  | Node (l, x, r) -> x :: tree_traverse l @ tree_traverse r

                
(* TODO: Implement a CPS style preorder traversal function. *)
let rec traverse_cps (t : 'a tree) (return : 'a list -> 'r) : 'r =
  match t with
  | Empty -> return []
  | Node (l, x, r) -> 
      traverse_cps r (* gathering the results in any order, but if rs is needed to calculate ls then the order matters *)
        (* FIRST *)
        (
          fun rs -> 
            (* SECOND *)
            (traverse_cps l 
               (fun ls ->
                  return (x::ls@rs)) (* here is where the order matters for the preorder traversal *)
                  (* same thing as x::(ls@rs) because of precedence order *)
            )
        )
    

(* LESSON 10-14 *)

(* References and OOP *)
let v = ref 0;;
v := !v + 1;;

(* e = element, A = eg. of type *)

(* Allocation: *) 
type a = Card | Box | Delay of int
let e : a = Delay 1
(* the ref has type has tipe (ref e) : (a ref) *)

(* Update: 
r is the reference *)
(r:=a) : unit


(* Backtracking *)
exception AccessForbidden
try .. with (* the type of the whole expression is the result *)


(* Lazy programming *)

(* Delaying evaluation *)
let f = fun () -> print_string "2nd" in
let () = print_string "1st" in f ()

(* delayed computation = thunk in programming theory *)
type 'a thunk = Delay of (unit -> 'a)
let force (Delay f) = f ()

type 'a stream =
{ hd : 'a 
; tl : 'a stream thunk }
























