module CoordSet = Set.Make (struct
  type t = int * int
  let compare = compare
end)

let ( +: ) (x, y) (x', y') = (x + x', y + y')

type trace =
  | TopLeft
  | TopRight
  | BottomLeft
  | BottomRight
  | Vertical
  | Horizontal

let traces =
  [ TopLeft; TopRight; BottomLeft; BottomRight; Vertical; Horizontal ]

let map_trace = function
  | 'F' -> TopLeft
  | '7' -> TopRight
  | 'L' -> BottomLeft
  | 'J' -> BottomRight
  | '|' -> Vertical
  | '-' -> Horizontal
  | _ -> failwith "nope"

let trace_to_char = function
  | TopLeft -> 'F'
  | TopRight -> '7'
  | BottomLeft -> 'L'
  | BottomRight -> 'J'
  | Vertical -> '|'
  | Horizontal -> '-'

let dirs = [ (0, 1); (0, -1); (-1, 0); (1, 0) ]

let neighbours grid position =
  let n = Array.length grid in
  let m = Array.length grid.(0) in
  dirs
  |> List.map (fun d -> position +: d)
  |> List.filter (fun (nr, nc) -> nr >= 0 && nr < n && nc >= 0 && nc < m)

let opens_back direction tile =
  match (direction, tile) with
  | (0, 1), ('-' | '7' | 'J')
  | (0, -1), ('-' | 'F' | 'L')
  | (-1, 0), ('|' | 'F' | '7')
  | (1, 0), ('|' | 'L' | 'J') ->
      true
  | _ -> false

let closed_sides_are_clear grid position d1 d2 =
  let closed_dirs = List.filter (fun d -> d <> d1 && d <> d2) dirs in
  let n = Array.length grid in
  let m = Array.length grid.(0) in
  List.for_all
    (fun d ->
      let nr, nc = position +: d in
      if nr < 0 || nr >= n || nc < 0 || nc >= m then true
      else not (opens_back d grid.(nr).(nc)))
    closed_dirs

let trace_requirement grid position d1 d2 connect1 connect2 =
  let neighbours = neighbours grid position in
  let fi, fj = position +: d1 in
  let si, sj = position +: d2 in

  if (not (List.mem (fi, fj) neighbours)) || not (List.mem (si, sj) neighbours)
  then false
  else
    let c1 = grid.(fi).(fj) in
    let c2 = grid.(si).(sj) in
    List.mem c1 connect1 && List.mem c2 connect2
    && closed_sides_are_clear grid position d1 d2

let is_valid grid position trace =
  let f = fun d1 d2 c1 c2 -> trace_requirement grid position d1 d2 c1 c2 in
  match trace with
  | TopLeft -> f (1, 0) (0, 1) [ '.'; '|'; 'J'; 'L' ] [ '.'; '-'; 'J'; '7' ]
  | TopRight -> f (1, 0) (0, -1) [ '.'; '|'; 'J'; 'L' ] [ '.'; '-'; 'L'; 'F' ]
  | BottomLeft -> f (-1, 0) (0, 1) [ '.'; '|'; 'F'; '7' ] [ '.'; '-'; 'J'; '7' ]
  | BottomRight ->
      f (-1, 0) (0, -1) [ '.'; '|'; 'F'; '7' ] [ '.'; '-'; 'L'; 'F' ]
  | Vertical -> f (1, 0) (-1, 0) [ '.'; '|'; 'J'; 'L' ] [ '.'; '|'; 'F'; '7' ]
  | Horizontal -> f (0, 1) (0, -1) [ '.'; '-'; 'J'; '7' ] [ '.'; '-'; 'L'; 'F' ]

let rec dfs grid node seen nb_changes =
  let r, c = node in
  let n, m = (Array.length grid, Array.length grid.(0)) in
  let nb_changes =
    if grid.(r).(c) <> '.' then nb_changes
    else
      match List.filter (is_valid grid node) traces with
      | [ trace ] ->
          grid.(r).(c) <- trace_to_char trace;
          nb_changes + 1
      | _ -> nb_changes
  in
  dirs
  |> List.fold_left
       (fun (acc_changes, acc) d ->
         let next = node +: d in
         let nr, nc = next in
         if
           nr >= 0 && nr < n && nc >= 0 && nc < m && not (CoordSet.mem next acc)
         then dfs grid next (CoordSet.add next acc) acc_changes
         else (acc_changes, acc))
       (nb_changes, seen)

let rec run_until target grid =
  let next, _ = dfs grid (0, 0) (CoordSet.singleton (0, 0)) 0 in
  if next = target then next else run_until target grid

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

let print_time v =
  match map_trace v with
  | TopLeft -> 5
  | TopRight -> 7
  | BottomLeft -> 11
  | BottomRight -> 13
  | Vertical -> 2
  | Horizontal -> 3

let pt1 =
  let grid =
    In_channel.with_open_text "inputs/day09.txt" In_channel.input_lines
    |> List.map (fun l -> String.to_seq l |> Array.of_seq)
    |> Array.of_list
  in
  let _ = run_until 0 grid in
  let traces = List.map trace_to_char traces in

  find_coords (fun v -> List.mem v traces) grid
  |> List.fold_left
       (fun acc (i, j) ->
         (print_time grid.(i).(j) * (1 + i + (1000 * j))) + acc)
       0
  |> string_of_int

let closed_loop_size grid =
  let seen = ref CoordSet.empty in

  let connected ((r, c) as node) =
    neighbours grid node
    |> List.filter (fun (nr, nc) ->
           opens_back (nr - r, nc - c) grid.(nr).(nc)
           && opens_back (r - nr, c - nc) grid.(r).(c))
  in

  let rec visit pending size closed =
    match pending with
    | [] -> if closed then Some size else None
    | node :: rest when CoordSet.mem node !seen -> visit rest size closed
    | node :: rest ->
        seen := CoordSet.add node !seen;
        let links = connected node in
        visit
          (List.rev_append links rest)
          (size + 1)
          (closed && List.length links = 2)
  in

  find_coords (fun ch -> ch <> '.' && ch <> '#') grid
  |> List.find_map (fun node ->
         if CoordSet.mem node !seen then None else visit [ node ] 0 true)

let solve grid =
  let trace_count = List.length (find_coords (( <> ) '#') grid) in
  let rec search grid =
    let _ = run_until 0 grid in
    let candidates =
      find_coords (( = ) '.') grid
      |> List.map (fun node -> (node, List.filter (is_valid grid node) traces))
    in
    if List.exists (fun (_, shapes) -> shapes = []) candidates then None
    else
      match closed_loop_size grid with
      | Some size -> if size = trace_count then Some grid else None
      | None -> (
          match candidates with
          | [] -> None
          | first :: rest ->
              let (r, c), shapes =
                List.fold_left
                  (fun ((_, best) as current) ((_, shapes) as next) ->
                    if List.length shapes < List.length best then next
                    else current)
                  first rest
              in
              List.find_map
                (fun trace ->
                  let branch = Array.map Array.copy grid in
                  branch.(r).(c) <- trace_to_char trace;
                  search branch)
                shapes)
  in
  search grid

let pt2 =
  let grid =
    In_channel.with_open_text "inputs/day09.txt" In_channel.input_lines
    |> List.map (fun l -> String.to_seq l |> Array.of_seq)
    |> Array.of_list
  in
  let traces = List.map trace_to_char traces in
  match solve grid with
  | None -> failwith "no single-loop repair"
  | Some solved ->
      find_coords (fun v -> List.mem v traces) solved
      |> List.fold_left
           (fun acc (i, j) ->
             (print_time solved.(i).(j) * (1 + i + (1000 * j))) + acc)
           0
      |> string_of_int

let () =
  Printf.printf "Part 1: %s\n" pt1;
  Printf.printf "Part 2: %s\n" pt2
