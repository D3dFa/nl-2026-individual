let neighbors = function
  | "A" -> ["B"; "C"]
  | "B" -> ["A"; "D"]
  | "C" -> ["A"; "E"]
  | "D" -> ["B"; "F"]
  | "E" -> ["C"; "F"]
  | "F" -> ["D"; "E"]
  | _ -> []

let bfs source target =
  let queue = Queue.create () in
  let visited = Hashtbl.create 16 in
  Queue.add [source] queue;
  Hashtbl.add visited source ();
  let answer = ref None in
  while not (Queue.is_empty queue) && !answer = None do
    let path = Queue.take queue in
    let node = List.hd path in
    if node = target then answer := Some (List.rev path)
    else List.iter (fun next ->
      if not (Hashtbl.mem visited next) then (
        Hashtbl.add visited next ();
        Queue.add (next :: path) queue
      )) (neighbors node)
  done;
  !answer

let () =
  assert (bfs "A" "X" = None);
  match bfs "A" "F" with
  | Some path ->
      assert (List.length path = 4);
      print_endline (String.concat " -> " path)
  | None -> failwith "No path"
