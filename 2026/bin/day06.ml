module IntMap = Map.Make (Int)
module IntSet = Set.Make (Int)

let process map line =
  let comma_count =
    String.fold_left (fun acc c -> if c = ',' then (acc + 1) else acc) 0 line
  in
  let add acc a b =
    let new_map = IntMap.update a (function | None -> Some (IntSet.add b IntSet.empty) | Some x -> Some (IntSet.add b x)) acc in
    IntMap.update b (function | None -> Some (IntSet.add a IntSet.empty) | Some x -> Some (IntSet.add a x)) new_map
  in
  match comma_count with
  | 0 -> Scanf.sscanf line "%d-%d" (fun a b -> add map a b)
  | 1 -> Scanf.sscanf line "%d-%d,%d" (fun a b c -> List.fold_left (fun acc x -> add acc a x) map [b; c])
  | 2 -> Scanf.sscanf line "%d-%d,%d,%d" (fun a b c d -> List.fold_left (fun acc x -> add acc a x) map [b; c; d])
  | 3 -> Scanf.sscanf line "%d-%d,%d,%d,%d" (fun a b c d e -> List.fold_left (fun acc x -> add acc a x) map [b; c; d; e])
  | _ -> failwith "bad shit"

let find_centre map =
  let corners = map
    |> IntMap.bindings
    |> List.filter (fun x -> IntSet.cardinal (snd x) = 2)
    |> List.map fst
  in

  let visited = Array.make 10_000 false in
  let queue = Queue.create () in

  List.iter (fun s -> visited.(s) <- true; Queue.add s queue) corners;
  let levels = ref [] in  
  while not (Queue.is_empty queue) do
    let n = Queue.length queue in
    let current = ref [] in
    for _ = 1 to n do
      let node = Queue.take queue in
      current := node :: !current;
      let neighbours = IntMap.find node map |> IntSet.to_list in
      List.iter (fun x -> if not visited.(x) then begin visited.(x) <- true; Queue.add x queue end)
        neighbours
    done;
    levels := (List.rev !current) :: !levels
  done;
  let last = List.nth (List.rev !levels) ((List.length !levels) - 1) in
  List.nth last 0

module CoordSet = Set.Make(struct
  type t = int * int
  let compare = compare
end)
let find_coordinates i map =
  let anchors = [(47, 30); (29, 59); (56, 35)] in
  let coordinates = ref (anchors
    |> List.mapi (fun k x -> (k + 1, x))
    |> List.fold_left (fun acc (k, x) -> IntMap.update k (
      function
        | None -> Some x
        | Some x -> Some x
    ) acc) IntMap.empty)
  in

  let p1 = List.nth anchors 0 in
  let p2 = List.nth anchors 1 in
  let p3 = List.nth anchors 2 in

  let bfs start =
    let dist = Array.make 10000 Int.max_int in
    dist.(start) <- 0;
    let queue = Queue.create () in
    Queue.add start queue;

    while not (Queue.is_empty queue) do
      let node = Queue.take queue in
      let neighbours = IntMap.find node map |> IntSet.to_list in
      List.iter (fun x -> if dist.(x) = Int.max_int then begin dist.(x) <- dist.(node) + 1; Queue.add x queue end) neighbours
    done;
    dist
  in
  let dist1 = bfs 1 in
  let dist2 = bfs 2 in
  let dist3 = bfs 3 in

  let queue = Queue.create () in
  List.iter (fun id -> Queue.add id queue) [1; 2; 3];
  let manhattan (x1, y1) (x2, y2) = abs (x1 - x2) + abs (y1 - y2) in

  let used = ref CoordSet.empty in
  while not (Queue.is_empty queue) do
    let node = Queue.take queue in
    let (x, y) = IntMap.find node !coordinates in
    let neighbours = IntMap.find node map in
    let has_unplaced = ref false in

    IntSet.iter (fun next ->
      if not (IntMap.mem next !coordinates) then begin
        let next_neighbours = IntMap.find next map in
        let candidates = [
          (x + 1, y); (x, y + 1); (x - 1, y); (x, y - 1)
        ] in
        let valid = List.filter (fun p ->
          not (CoordSet.mem p !used)
          && manhattan p p1 = dist1.(next)
          && manhattan p p2 = dist2.(next)
          && manhattan p p3 = dist3.(next)
          && IntSet.for_all (fun nbr ->
               match IntMap.find_opt nbr !coordinates with
               | Some npos -> manhattan p npos = 1
               | None -> true
             ) next_neighbours
        ) candidates in

        match valid with
        | [q] ->
            coordinates := IntMap.add next q !coordinates;
            used := CoordSet.add q !used;
            Queue.add next queue
        | _ ->
            has_unplaced := true
      end
    ) neighbours;

    if !has_unplaced then Queue.add node queue
  done;

  IntMap.find i !coordinates


let pt1 =
  In_channel.with_open_text "inputs/day06.txt" In_channel.input_lines
  |> List.fold_left (fun acc l -> process acc l)  IntMap.empty
  |> find_centre
  |> string_of_int

let pt2 =
  In_channel.with_open_text "inputs/day06.txt" In_channel.input_lines
  |> List.fold_left (fun acc l -> process acc l)  IntMap.empty
  |> find_coordinates 2026
  |> (fun (a, b) -> (string_of_int a) ^ "," ^ (string_of_int b))

let () =
  Printf.printf "Part 1: %s\n" pt1;
  Printf.printf "Part 2: %s\n" pt2
