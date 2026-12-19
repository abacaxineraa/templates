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


let my_thunk = fun () -> 3
let rec my_stream = {
  hd = 3;
  tl = fun () -> my_stream
}


(* Q1: Lazy programming *)

let a n = 4. *. (n *. n) /. (4. *. n *. n -. 1.)
let wallis : float gen = 
  let n = ref 0. in
  let w = ref 1. in
  {
    next = fun () ->
    n := !n +. 1.;
    w := !w *. (a !n);
    !w
  }