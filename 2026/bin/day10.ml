let find_coords pred matrix =
  let rows = Array.length matrix in
  let rec loop r c acc =
    if r >= rows then List.rev acc
    else if c >= Array.length matrix.(r) then loop (r + 1) 0 acc
    else
      let acc = if pred matrix.(r).(c) then (r, c) :: acc else acc in
      loop r (c + 1) acc
  in
  loop 0 0 []


let ( +: ) (x,y) (x', y') = (x + x', y + y')

let dirs = [
  (-1, 0);
  (1, 0);
  (0, 1);
  (0, -1)
]

module CoordSet = Set.Make (struct
  type t = int * int
  let compare = compare
end)

let bfs grid start =
  let queue = Queue.create () in
  let n = Array.length grid in
  let m = Array.length grid.(0) in

  Queue.add start queue;
  let seen = ref (CoordSet.add start CoordSet.empty) in
  let level = ref 0 in
  let answer = ref 0 in

  while not (Queue.is_empty queue) do
    let k = Queue.length queue in
    for _ = 0 to k - 1 do
      let node = Queue.pop queue in
      let (r, c) = node in
      if grid.(r).(c) = 'S' then
        answer := !level;
        
      dirs |> List.iter (fun d ->
        let (nr, nc) = node +: d in
        if nr >= 0 && nr < n && nc >= 0 && nc < m then
          if grid.(nr).(nc) = '.' || grid.(nr).(nc) = 'S' then
            if not (CoordSet.mem (nr, nc) !seen) then begin
              seen := CoordSet.add (nr, nc) !seen;
              Queue.add (nr, nc) queue
            end
      )
      
    done;
    incr level;
  done;
  !answer
  
let instructions_required grid =
  grid
  |> find_coords (fun x -> x = '@')
  |> List.map (fun l -> bfs grid l)
  |> List.fold_left ( + ) 0

let pt1 =
  let grids =
    let lines = In_channel.with_open_text "inputs/day10.txt" In_channel.input_lines in
    let split_by_blank lines =
      let rec aux curr acc = function
        | [] -> List.rev (if curr = [] then acc else List.rev curr :: acc)
        | "" :: rest -> aux [] (if curr = [] then acc else List.rev curr :: acc) rest
        | line :: rest -> aux (line :: curr) acc rest
      in
      aux [] [] lines
    in
    lines
    |> split_by_blank
    |> List.map (fun grid_lines ->
        grid_lines
        |> List.map (fun l -> String.to_seq l |> Array.of_seq)
        |> Array.of_list)
  in

  grids |> List.map instructions_required
  |> List.fold_left ( * ) 1
  |> string_of_int

module Node = struct
  type t = int * int
  let compare = compare
end

module Nodes = struct
  type t = (int * int) list
  let compare = compare
end

module CoordMap = Map.Make (Node)

let bfs_dist grid starts =
  let queue = Queue.create () in
  let n = Array.length grid in
  let m = Array.length grid.(0) in
  let dist = ref (List.fold_left (fun acc start ->
    Queue.add start queue;
    CoordMap.add start 0 acc
  ) CoordMap.empty starts) in

  while not (Queue.is_empty queue) do
    let node = Queue.pop queue in
    let next_dist = CoordMap.find node !dist + 1 in
    List.iter (fun d ->
      let ((nr, nc) as next) = node +: d in
      if nr >= 0 && nr < n && nc >= 0 && nc < m
        && grid.(nr).(nc) <> '#' && not (CoordMap.mem next !dist)
      then begin
        dist := CoordMap.add next next_dist !dist;
        Queue.add next queue
      end
    ) dirs
  done;
  !dist

module HeapNode = struct
  type t = int * (int * int) list
  let compare = compare
end

module HeapNodeSet = Set.Make (HeapNode)
module NodesMap = Map.Make (Nodes)

let a_star grid =
  let n = Array.length grid in
  let m = Array.length grid.(0) in
  let robots = find_coords (fun x -> x = '@') grid in
  let shelters = find_coords (fun x -> x = 'S') grid in
  let dist = bfs_dist grid shelters in

  let goals =
    NodesMap.singleton robots 0
  in

  let heuristic state =
    List.fold_left (fun farthest pos -> max farthest (CoordMap.find pos dist)) 0 state
  in
  
  let rec loop open_set goals =
    match HeapNodeSet.min_elt_opt open_set with
    | None -> None
    | Some (f, state) ->
      let g = NodesMap.find state goals in
      if List.for_all (fun (r, c) -> grid.(r).(c) = 'S') state then
        Some g
      else
        let open_set = HeapNodeSet.remove (f, state) open_set in
        if f > g + heuristic state then
          loop open_set goals
        else
          let next_open, next_goals =
            List.fold_left (fun (acc_open, acc_g) d -> 
              let next =
                List.map (fun pos ->
                  let nr, nc = pos +: d in
                  if nr >= 0 && nr < n && nc >= 0 && nc < m
                    && grid.(nr).(nc) <> '#'
                  then (nr, nc)
                  else pos
                ) state
              in

              let acc_g = if not (NodesMap.mem next acc_g) then
                 NodesMap.add next Int.max_int acc_g
              else acc_g in

              if g + 1 < NodesMap.find next acc_g then
                let next_f = g + 1 + heuristic next in
                (HeapNodeSet.add (next_f, next) acc_open, NodesMap.add next (g + 1) acc_g)
              else
                (acc_open, acc_g)
              ) (open_set, goals) dirs
          in
          loop next_open next_goals
  in
  if List.for_all (fun robot -> CoordMap.mem robot dist) robots then
    loop (HeapNodeSet.singleton (heuristic robots, robots)) goals
  else None

let pt2 =
  let grids =
    let lines = In_channel.with_open_text "inputs/day10.txt" In_channel.input_lines in
    let split_by_blank lines =
      let rec aux curr acc = function
        | [] -> List.rev (if curr = [] then acc else List.rev curr :: acc)
        | "" :: rest -> aux [] (if curr = [] then acc else List.rev curr :: acc) rest
        | line :: rest -> aux (line :: curr) acc rest
      in
      aux [] [] lines
    in
    lines
    |> split_by_blank
    |> List.map (fun grid_lines ->
        grid_lines
        |> List.map (fun l -> String.to_seq l |> Array.of_seq)
        |> Array.of_list)
  in

  grids |> List.map (fun x -> a_star x)
    |> List.map Option.get
    |> List.fold_left ( * ) 1
    |> string_of_int

let () =
  Printf.printf "Part 1: %s\n" pt1;
  Printf.printf "Part 2: %s\n" pt2
