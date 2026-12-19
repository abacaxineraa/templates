

(* OOP *)

type hand = R | P | S
type outcome = W | D | L
let beats h1 h2 = 
  match h1, h2 with
  | h1, h2 when h1 = h2 -> D
  | P, R | R, S | S, P -> W
  | _ -> L

type tournament = {
  current_lead: unit -> string option;
  play: hand -> hand -> outcome 
}

let make_tournamnet name1 name2 :tournament =
 let p1_pts = ref 0 in
 let p2_pts = ref 0 in
 let current_lead () =
  if !p1_pts > !p2_pts then Some name1
  else if !p1_pts < !p2_pts then Some name2
  else None
in
let play h1 h2 = 
  let result = beats h1 h2 in
 (
  match result with 
  | W -> p1_pts := !p1_pts + 2
  | L -> p2_pts := !p2_pts + 2
  | D -> p1_pts := !p1_pts + 1;
  p2_pts := !p2_pts + 1
 ); result
in
{ current_lead
; play }

let t = make_tournamnet "P1" "P2" ;;
t.current_lead () ;; (* None *)



(* LAZY *)

exception StopIteration
type 'a gen = { next : unit -> 'a }

type 'a thunk = unit -> 'a
type 'a stream =
{ hd : 'a
; tl : 'a stream thunk
}

type 'a llist = Done | Next of 'a * 'a llist thunk

let rec llappend (xs : 'a llist) (ys : 'a llist thunk) : 'a llist =
  match xs with 
  | Done -> ys () 
  (* evalutate ys = forcing it = thunk takes () -> 'a *)
  | Next (x, restf) -> 
      Next (x, fun () -> llappend (restf ()) ys) 
      (* Next (x, llappend (restf ()) ys) but we want to delay it 
       * See analogy with:
       *  
       *)

let rec llconcat (ll: 'a llist llist) : 'a llist =
  match ll with 
  | Done -> Done
  | Next (xs, restf) -> 
    llappend xs (fun () -> llconcat (restf ()))


let rec fold_right (f : 'a -> 'b thunk -> 'b) (xs : 'a llist) (z : 'b) : 'b =
  match xs with 
  | Done -> z
  | Next (x, restf) ->
    f x (fun () -> fold_right f (restf ()) z)

let llconcat (ll : 'a llist llist) : 'a llist =
  fold_right llappend ll Done

let rec unfold (f : 'seed -> ('a * 'seed)) (seed : 'seed) : 'a stream =
  let (x, s') = f seed in
  { hd = x
  ; tl = fun () -> unfold f s' }

let catalan_step (n : int) (prev : int) =
  prev * (2 * (2*n -1)) / (n + 1)

let cataln_stream : int stream =
  let f (n, prev) = ( prev, (n+1, catalan_step n prev) ) in
  unfold f (1 , 1)



(* BACKTRACKING *)

type 'a ntree = Empty | Node of 'a * 'a ntree list

let rec find p (t : 'a ntree) : 'a option =
  match t with 
  | Empty -> None
  | Node (x, children) ->
    if p x then Some x else
      let rec go ts =
        match ts with
        | [] -> None
        | t::ts -> 
          match find p t with
          | None -> go ts
          | Some v -> Some v
      in go children

let rec find_cps p (t : 'a ntree) : 'a option =
  let rec go_tree t succeed fail =
    match t with
    | Empty -> fail ()
    | Node (x, children) -> 
      if p x then succeed x
      else
        go_forest children succeed fail

  and go_forest ts succeed fail =
      match ts with
        | [] -> fail ()
        | t::ts -> go_tree t succeed (fun () -> go_forest ts succeed fail)
  in go_tree t (fun x -> Some x) (fun () -> None)

  





























