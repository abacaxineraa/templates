(* Q1: Lazy programming *)
type 'a thunk = unit -> 'a
type 'a stream = {
hd : 'a;
tl : 'a stream thunk;
}
let rec unfold (f : 's -> 's * 'a) (s : 's) =
let (s', x) = f s in {
hd = x;
tl = fun () -> unfold f s'
}
let nats_from n = unfold (fun n -> (n+1, n)) n
exception StopIteration
type 'a gen = {
next : unit -> 'a
}


(* 1 *)
let a n = 4. *. (n *. n) /. (4. *. n *. n -. 1.)
let wallis : float gen = 
  let n = ref 0. in
  let w = ref 1. in
  {
    next = fun () ->
    let x = !w in (* must start at w1=1 *)
    n := !n +. 1.;
    w := !w *. (a !n);
    x
  }

(* 2 *)
let wallis : float stream = (* had no inputs in question, thus helper *)
  let rec helper w n : float stream = (* dont forget the rec *)
  {
    hd = w ;
    tl = fun () -> helper (w*. a n) (n+.1.);
  } in
  helper 1. 1.

(* 3 *)
let wallis : float stream = 
  unfold 
  (fun (n,w) -> ((n +. 1., (w *. a n)), w)) 
  (1.,1.) (* depensd on both n and w *)

(* 4 *)
let rec stream_acc (f : float -> float -> float) (s : int stream) (acc : float) : float stream =
  {
    hd = acc;
    tl = fun () -> stream_acc f (s.tl ()) (f (Float.of_int s.hd) acc)
  }

let wallis : float stream = 
  stream_acc (fun n w -> (a n) *. w) (nats_from 1) 1.


(* Q2: OOP *)
exception Invalid_state
type state = Open | Finished
type item = {
  price : int;
  name : string;
}
type pay_info = {
  address : string;
  card_no : string;
}
type car = {
  add : int -> item -> unit;
  total : unit -> int;
  checkout : pay_info -> unit;
  get_address : unit -> string;
}

let make_car () : car =
  let sr = ref Open in
  let ilr = ref [] in
  let pir = ref 
  { address = "";
    card_no = "";  } 
  in

  let rec add (n : int) (i : item) : unit = 
    if !sr = Finished then raise Invalid_state 
    else if n > 1 then 
      (ilr := i::!ilr;
      add (n-1) i; ())
    else if n = 0 then ()
    else raise Invalid_state
  in
  let total () = 
    List.fold_left (fun acc i -> i.price + acc) 0 !ilr
  in
  let checkout pi =
    if !sr = Open then 
      (sr := Finished;
      pir := pi; ())
    else raise Invalid_state
  in
  let get_address () =
    !pir.address
  in
  {
    add;
    total;
    checkout;
    get_address;
  }


(* Q3: Backtracking *)

exception Nope
(* 1 *)
let rec changek coins k amt ret fail =
  match coins , amt , k with
  | _, 0, 0 -> ret []
  | _, _, 0 -> fail ()
  | [], _, _ -> fail ()
  | c::cs, amt , k ->
    if c > amt
      then changek cs amt k ret fail
  else changek (c::cs) (amt-c) (k-1)
  (fun soln -> ret (c:: soln))
  (fun () -> changek cs amt k ret fail)


let rec changek coins k amt =
  match coins , amt , k with
  | _, 0, 0 -> []
  | _, _, 0 -> raise Nope
  | [], _, _ -> raise Nope
  | c::cs, amt , k ->
    if c > amt then changek cs amt k
  else 
    try c::(changek (c::cs) (amt-c) (k-1)) 
  with
    Nope -> raise Nope
    


let rec changek coins k amt : 'a list option =
  match coins , amt , k with
  | _, 0, 0 -> Some []
  | _, _, 0 -> None
  | [], _, _ -> None
  | (c::cs), amt, k ->
    if c > amt then changek cs amt k
    else 
      let next = (changek (c::cs) (amt-c) (k-1)) in
      match next with
      | None -> None
      | Some next -> Some (c::next)



(* 2 *)
type 'a ntree = End | Node of 'a * 'a ntree list
let rec find_path p t = 
  match t with
  | End -> None
  | Node (x, ts) ->
    if p x then Some (x, []) else
      find_path_list p 0 ts and find_path_list p i ts =
        match ts with
        | [] -> None
        | t::ts -> 
          match find_path p t with
          | Some (x, is) -> Some (x, i::is)
          | None -> find_path_list p (i+1) ts


let rec find_path p t = 
  match t with
  | End -> raise Nope
  | Node (x, ts) ->
    if p x then (x, []) else
      find_path_list p 0 ts and find_path_list p i ts =
        match ts with
        | [] -> raise Nope
        | t::ts -> 
          try let (x, is) = find_path p t in (x, i::is)
        with Nope -> find_path_list p (i+1) ts


let rec find_path p t ret fail = 
  match t with
  | End -> fail ()
  | Node (x, ts) ->
    if p x then ret (x, []) else
      find_path_list p 0 ts ret fail and find_path_list p i ts ret fail =
        match ts with
        | [] -> fail ()
        | t::ts -> find_path p t 
        (fun (x, is) -> ret (x, i::is)) 
        (fun () -> find_path_list p (i+1) ts ret fail)


(* Q4: Induction *)

(* 1 *)
type tree = Leaf of int | Node of tree * tree
let rec sum t = 
  match t with
  | Leaf n -> n
  | Node (l, r) -> sum l + sum r
  
let rec sum' t acc = match t with
  | Leaf n -> (n + acc)
  | Node (l, r) -> sum' l (sum' r acc)

(*
WTS:
for any t : tree and acc : int,
sum t + acc = sum' t acc

BS:
let t = Leaf a in
let acc = b in
sum t + acc = (a) + b     by 1
sum' t acc = (a + b)      by 2

IH: sum t + acc = sum' t acc
let t = Node (l*r) in
sum t + acc = (sum l + sum r) + acc   by 1
            = sum l + sum 'r acc      by IH
            = sum' l (sum 'r acc)     by 2
            = sum' t acc              by 2
Q.E.D

*)

(* 2 *)
let rec sum_cps t ret = 
  match t with 
  | Leaf n -> ret n
  | Node (l, r) ->
    sum_cps l (fun x ->
      sum_cps r (fun y ->
        ret (x + y)))

(*
WTS:
for any t : tree and acc : int,
ret (sum t) = sum_cps t ret

BS:
let t = Leaf a in
ret (sum t) = ret (n)        by 1
sum_cps t ret = (ret n)      by 2

IH: ret (sum t) = sum_cps t ret
let t = Node (l*r) in
ret sum t = ret (sum l + sum r)     by 1
          = sum_cps l (fun x -> 
              sum_cps r (fun y -> 
                ret (x+y)))         by IH
          = sum_cpr t ret           by 2
Q.E.D

*)

