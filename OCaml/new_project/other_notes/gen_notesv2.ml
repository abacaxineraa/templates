(* OCaml is a functional programming language with: *   - modules/functors *)

let result =
  let x = 10 in
  let y = 20 in
  x + y

(* function with arguments:*)

let add x y =
  x + y

 (* and with type annotation:*)

let add (x : int) (y : int) : int =
  x + y




let counter = ref 0
(* 
 * ref creates a mutable reference.
 * counter is the reference to 0.
 * := changes the contents of a reference.
 * ! reads/dereferences it., so !counter = value of counter
*)
let () =
  counter := 10

let value_of_counter = !counter





1:: [2; 3; 4] (* cons operator :: adds an element to the front of a list *)
[1; 2; 3] @ [4; 5] (* concatenates two lists with @ *)
(* add at the end of a list is inefficient because it traverses the first list, so prefer :: when building lists recursively.
example:*)

let rec sum lst = match lst with | [] -> 0 | x :: xs -> x + sum xs


(* Conventions:

 * - use lowercase for variable names and function names
 * - use uppercase for type names and constructors
      - Some, built-in option type constructor
      - None, built-in option type constructor
      - Red
      - Circle
*)


(* new:

 * unit, () 
 - equivalent to void in other languages
 - used for functions that don't return meaningful values

 * option, 
 - represents a value that may or may not be present
 - example: int option = Some 5 or None, useful for functions that may fail or return nothing
 - in a function:
 *)
    let rec find_first_even lst = (* there may not even be even numbers, hence the option *)
      match lst with
      | [] -> None
      | x :: _ when x mod 2 = 0 -> Some x
      | _ :: xs -> find_first_even xs (* recursion!!
      
      also the type of find_first_even is: int list -> int option *)



let get_first_element lst =
  match lst with
  | [] -> None
  | x :: _ -> Some x

  (* _ can be used to ignore the value, means rest of the list in this case *)











      (* definition of option type *)

type 'a option = None | Some of 'a

Some 5 (* int option
Some can also have a tuple! *)
None (* 'a option *)



      (*
- match does pattern matching, allowing you to destructure data types like lists and options


 * tuple
 - example: (1, "hello", true)
 can also be shadowed with different types and different lengths
 - in a function:
    let f (x, y) = x + y
    f (3, 4) = 7

 * list
 - example: [1; 2; 3]
 - lists are homogeneous, all elements must be of the same type
 *)



let identity x = x

(* OCaml infers:
 * identity : 'a -> 'a
 * This is polymorphism. No assumption about the type, the function works for any type.
 *)


(* Function types:
 *     int -> int -> int

    takes an int
    returns a function
      that takes an int
      and returns an int
*)


let result =
  f 10 + 5


(* Means:
 *     (f 10) + 5
 *)




fun x -> x * 2
(* This creates a function without giving it a name.
 *)

(fun x -> x * 2) 5



(* Functions can be:
 *   - passed as arguments
 *   - returned from functions
 *   - stored in variables
 *)

let apply_twice f x =
  f (f x)

apply_twice (fun x -> x + 1) 10
(* Higher-order functions are fundamental to functional programming. *)

(* Functions returning functions. *)
let make_adder x =
  fun y -> x + y

let add_10 =
  make_adder 10

add_10 5


(* add_10 remembers x = 10.
 *
 * This is a closure, a function together with the environment needed
 * to evaluate it, ie. it remembers the environemnt (add the value 10).
 *)



let add x y =
  x + y


(* Type:
 *
 *     int -> int -> int
 * one argument at a time, this is always the case in OCaml

 * Conceptually:
 *     add x y
 * is:
 *     (add x) y
 *
 * First give add x,
 * producing a function,
 * then give that function y.
 *)


let add_five =
  add 5 (* we can pass one arg at a time, and keep the resulting function 
  
  but if the function takes a tuple, we have to pass the whole tuple at once, because it is one argument.

    Currying is the idea that a function taking multiple arguments is represented as a sequence of functions taking one argument each.
  *)

add_five 10


(* This is partial application.
 *)

let multiply x y =
  x * y

let double =
  multiply 2

double 10


(* LIST.PARTITION                                                        *)

List.partition
  (fun x -> x mod 2 = 0)
  [1; 2; 3; 4; 5]


(* Returns two lists:
 * matching elements
 * non-matching elements
 *)


(* PIPELINES                                                             *)

let process numbers =
  numbers
  |> List.filter (fun x -> x > 0)
  |> List.map (fun x -> x * x)
  |> List.fold_left (+) 0


let s =  "hello"

String.length s

String.get s 0

String.lowercase_ascii s

String.uppercase_ascii s

(* EXCEPTIONS                                                             *)

exception Invalid_word

let validate_word word =
  if word = "" then
    raise Invalid_word
  else
    word


(* Catching:
 *)

try
  validate_word ""
with
| Invalid_word ->
    "invalid"


let counter =
  ref 0

for i = 1 to 10 do
  counter := !counter + 1
done


(* List:
 *
 *     [1; 2; 3]
 *
 * - immutable
 * - recursive structure
 * - efficient prepend
 * - sequential access
 *
 *
 * Array:
 *
 *     [|1; 2; 3|]
 *
 * - mutable
 * - indexed access
 * - useful for imperative algorithms
 *)

(* SEQUENCES                                                              *)

(* Seq.t represents potentially lazy sequences.
 *)

let nums =
  Seq.init 10 (fun i -> i)


(* You can transform them:
 *)

nums
|> Seq.map (fun x -> x * 2)
|> Seq.filter (fun x -> x > 5)


(* Sequences are useful when you don't want to eagerly build the entire
 * collection.
 *)


module MathUtils = struct
  let square x =
    x * x

  let cube x =
    x * x * x

end


MathUtils.square 5

MathUtils.cube 3


(* Modules organize code and control namespaces.  *)


(* MODULE SIGNATURES                                                     *)

module type COUNTER = sig
  val create : unit -> int ref
  val increment : int ref -> unit
  val get : int ref -> int
end
(* A signature describes what a module exposes.  *)


module Counter : COUNTER = struct

  let create () =
    ref 0

  let increment counter =
    counter := !counter + 1

  let get counter =
    !counter

end



module type STACK = sig

  type 'a t

  val empty : 'a t
  val push : 'a -> 'a t -> 'a t
  val pop : 'a t -> ('a * 'a t) option

end

(* FUNCTORS                                                              *)

(* A functor is a module that takes another module as input
 * and produces a module.
 *
 * Conceptually:
 *
 *     module -> module
 *
 * This is one of the distinctive advanced features of ML-style
 * programming languages.
 *)


(* Example shape:
 *
 * module MakeThing (X : SOME_SIGNATURE) = struct
 *     ...
 * end
 *
 *
 * Functors are roughly analogous to parameterized modules.
 *)


(* OBJECT-ORIENTED FEATURES                                             *)
class counter =
  object
    val mutable count = 0

    method increment =
      count <- count + 1

    method get =
      count
  end


let c =
  new counter


c#increment

c#get


(* Important concepts:
 * EAGER / STRICT:
 * evaluate arguments before function execution.
 *
 * LAZY:
 * delay evaluation until the value is needed.
 *
 * CALL-BY-VALUE:
 * evaluate an argument to a value before passing it.
 *
 * CALL-BY-NAME:
 * substitute/delay expression rather than evaluating immediately.
 *
 * CALL-BY-NEED:
 * lazy evaluation + memoization.
 *
 * OCaml is primarily strict/eager.
 *)


(* COMPUTATIONAL LINGUISTICS EXAMPLE                                    *)

let words =
  ["The"; "dog"; "runs"; "the"; "cat"]


let normalized =
  List.map String.lowercase_ascii words
(* .map applies f to each element of the list*)

(* Frequencies can be represented with association lists or maps.
 * Simple association-list version:
 *)

let rec count_word word words =
  match words with
  | [] ->
      0
  | x :: xs ->
      (if x = word then 1 else 0)
      + count_word word xs


count_word "the" normalized


(* ASSOCIATION LISTS                           just use maps instead of lists                         *)

let counts =
  [
    ("dog", 3);
    ("cat", 2);
    ("mouse", 1);
  ]
(* Lookup: *)
List.assoc "dog" counts
(* Safer: *)
List.assoc_opt "dog" counts
(* For serious applications, Map is generally preferable for efficient * key/value operations.  *)


(* ========================================================================= *)
(* 151. MAP MODULE                                                             *)
(* ========================================================================= *)

module StringMap =
  Map.Make(String)


let counts =
  StringMap.empty
  |> StringMap.add "dog" 3
  |> StringMap.add "cat" 2


StringMap.find "dog" counts


(* Map is an immutable balanced-tree-based dictionary.
 *)


(* SET MODULE                                                            *)

module StringSet =
  Set.Make(String)


let vocabulary =
  StringSet.empty
  |> StringSet.add "dog"
  |> StringSet.add "cat"


StringSet.mem "dog" vocabulary
(* mem = is it a member of the set?, analogous to exists in lists*)

(* Useful for vocabulary representations.  *)
let distance_from_origin (x, y) =
  sqrt (float_of_int (x * x + y * y))
;;

(* rappel: sqrt only exists natively for floats

Other important built-in functions: *)
List.length [1; 2; 3]       (* 3 *)
List.hd [1; 2; 3]           (* 1 *)
List.tl [1; 2; 3]           (* [2; 3] *)
List.rev [1; 2; 3]          (* [3; 2; 1] *)

List.map
List.filter
List.fold_left
List.fold_right


[]

(* The empty list is polymorphic.
 *     'a list
 * depending on context.
 *)


(* Using List.hd directly can raise an exception on [].
 * Pattern matching is usually safer.
 *)



let rec length lst =
  match lst with
  | [] -> 0
  | _ :: xs -> 1 + length xs

let rec sum lst =
  match lst with
  | [] -> 0
  | x :: xs -> x + sum xs


List.map (fun x -> x * 2)
  [1; 2; 3]

(* List.map (function) [the list, apply to each] *)

(* Result:
 * [2; 4; 6]
 *)

(* NLP:
 *)

let lowercase_words words =
  List.map String.lowercase_ascii words


List.filter
  (fun x -> x > 3)
  [1; 2; 3; 4; 5]

(* Result:
 * [4; 5]
 *)


List.fold_left
  (fun acc x -> acc + x)
  0
  [1; 2; 3; 4]


(* Result:
 * 10
  1+[2;3;4]
  3+[3;4]
  6+4 =10, es como rodar la lista START FROM 0 to LEFT

 * Python:
 *     functools.reduce(...)


from functools import reduce
a = ["Geeks", "for", "Geeks"]
r = reduce(lambda x, y: x + " " + y, a)
print(r)

Geeks for Geeks
 *)



List.fold_right
  (fun x acc -> x + acc)
  [1; 2; 3; 4]
  0


(* Important:
 *
 * fold_left:
 *
 *     ((0 + 1) + 2) + 3 ...
 *
 * fold_right:
 *
 *     1 + (2 + (3 + ...))
 *
 *)


(* MAP + FILTER + FOLD                                                   *)

let sum_even_squares numbers =
  numbers
  |> List.filter (fun x -> x mod 2 = 0)
  |> List.map (fun x -> x * x)
  |> List.fold_left (+) 0


(* PIPE OPERATOR |>                                                      *)

10
|> (fun x -> x + 1)
|> (fun x -> x * 2)





let result =
  if true then
    10
  else
    20

(* result : int
 * Both branches must have the same type.
 *)



(* It is used when a function is conceptually about side effects
 * rather than returning meaningful data.
 *)
let print_hello () =
  print_endline "hello"


(* Type:
 *     unit -> unit
 *)

print_hello ()



let f () =
  print_endline "first";
  print_endline "second"


(* ; means:
 *
 * evaluate the first expression,
 * then evaluate the second.
 *
 * This is commonly used with unit-returning side effects.
 *)



let describe_point point =
  match point with
  | (0, 0) -> "origin"
  | (x, 0) -> "x-axis"
  | (0, y) -> "y-axis"
  | (x, y) -> "general point"


let describe_list lst =
  match lst with
  | [] -> "empty"
  | [x] -> "one element"
  | x :: xs -> "multiple elements"
(* matches top to bottom and stops at first match
both [x] and x:: xs match [42]
*)



(* = means same value
   == means refer to the same object in memory *)



let absolute_value x =
  match x with
  | x when x >= 0 -> x
  | _ -> -x



let find_first_even numbers =
  List.find_opt (* returns Some value or None 
  built-in function, finds first value for which f is true
  *)
    (fun x -> x mod 2 = 0)
    numbers


(* Result type:
 * int option
 *)


(* 53. CUSTOM ALGEBRAIC DATA TYPES                                          *)

type color =
  | Red
  | Green
  | Blue


let color_name c =
  match c with
  | Red -> "red"
  | Green -> "green"
  | Blue -> "blue"


(* This is an algebraic data type.  *)

type shape =
  | Circle of float
  | Rectangle of float * float


let area shape =
  match shape with
  | Circle radius ->
      Float.pi *. radius *. radius
  | Rectangle (width, height) ->
      width *. height



(* RECORDS                                                                *)

type person = {
  name : string;
  age : int;
}


let alice =
  {
    name = "Alice";
    age = 25;
  }


alice.name

alice.age


(* RECORD UPDATE                                                         *)

let older_alice =
  {
    alice with
    age = 26;
  }


(* RECURSIVE DATA TYPES                                                  *)

type tree =
  | Leaf of int
  | Node of tree * tree


let example_tree =
  Node (
    Leaf 1,
    Node (Leaf 2, Leaf 3)
  )



let rec tree_sum tree =
  match tree with
  | Leaf x ->
      x
  | Node (left, right) ->
      tree_sum left + tree_sum right


tree_sum example_tree


(* TREE MAP                                                               *)

let rec tree_map f tree =
  match tree with
  | Leaf x ->
      Leaf (f x)
  | Node (left, right) ->
      Node (
        tree_map f left,
        tree_map f right
      )


(* ABSTRACT SYNTAX TREES                                                  *)


type expr =
  | Int of int
  | Add of expr * expr
  | Mul of expr * expr
  | Neg of expr


let example =
  Add (
    Int 2,
    Mul (Int 3, Int 4)
  )


(* EVALUATING AN AST  ( abstract syntax tree )                                          *)

let rec eval expr =
  match expr with
  | Int x ->
      x
  | Add (a, b) ->
      eval a + eval b
  | Mul (a, b) ->
      eval a * eval b
  | Neg x ->
      -(eval x)


eval example

(* COMPILER-STYLE THINKING                                               *)

(* A language implementation often has:
 *
 *     source code
 *          |
 *          v
 *       lexer
 *          |
 *          v
 *       parser
 *          |
 *          v
 *         AST
 *          |
 *          v
 *     type checking
 *          |
 *          v
 *     evaluation / compilation
 *)


(* Non-tail recursive: *)
(* After recursive call returns, multiplication still needs to happen.  *)

let rec factorial n =
  if n = 0 then
    1
  else
    n * factorial (n - 1)

(*  from n to tail and back to n *)



(* Tail-recursive version: *)
let factorial n =
  let rec aux n acc =
    if n = 0 then
      acc
    else
      aux (n - 1) (acc * n)
  in
  aux n 1 (* The recursive call is the final operation. *)


let reverse lst =
  let rec aux remaining acc =
    match remaining with
    | [] ->
        acc
    | x :: xs ->
        aux xs (x :: acc)
  in
  aux lst []
;;

(* Accumulator pattern:
 *
 * original problem
 *     ->
 * helper function
 *     ->
 * accumulator stores partial result
 *)



List.exists
  (fun x -> x > 10)
  [1; 5; 20]
 ;;

(* "Does at least one element satisfy the predicate?" *)


(* ========================================================================= *)
(* 74. LIST.FOR_ALL                                                          *)
(* ========================================================================= *)

List.for_all
  (fun x -> x > 0)
  [1; 2; 3]
;;

(* "Do all elements satisfy the predicate?" *)


(* ========================================================================= *)
(* 75. LIST.FIND_OPT                                                         *)
(* ========================================================================= *)

List.find_opt
  (fun x -> x > 5)
  [1; 2; 6; 8]

;;





List.combine
  ["dog"; "cat"; "bird"]
  ["NOUN"; "NOUN"; "NOUN"]
;;

(* Result: [("dog","NOUN"); ...] *)