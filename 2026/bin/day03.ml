type point = int * int

type segment = point * point

let compare_point (x0, y0) (x1, y1) =
  match Int.compare x0 x1 with
  | 0 -> Int.compare y0 y1
  | c -> c

module SegmentSet = Set.Make(struct
  type t = segment
  let compare (p0, q0) (p1, q1) =
  match compare_point p0 p1 with
  | 0 -> compare_point q0 q1
  | c -> c
end)

let process i l =
  let rec aux acc j = function
    | [] -> acc
    | h :: t when h = '#' -> aux ((i, j) :: acc) (j + 1) t
    | _ :: t -> aux acc (j + 1) t
  in
  l |> String.to_seq |> List.of_seq |> aux [] 0 |> List.rev

let rec unique_pairs = function
  | [] -> []
  | h :: t ->
      let with_h = List.map (fun x -> (h, x)) t in
      with_h @ unique_pairs t

let find_opposing_pair p =
  let (x1, y1) = fst p in
  let (x2, y2) = snd p in
  let d = abs(y1 - y2) in
  (x1 + d, y1), (x2 + d, y2)

let rotate_90_degrees_cw p =
  let (x1, y1) = fst p in
  let (x2, y2) = snd p in
  let delta_x = x2 - x1 in
  let delta_y = y2 - y1 in
  (x1 + delta_y, y1 - delta_x), (x2 + delta_y, y2 - delta_x)

let pt1 () =
  let segments =
    In_channel.with_open_text "inputs/day03.txt" In_channel.input_lines
    |> List.mapi (fun i l -> process i l)
    |> List.map unique_pairs
    |> List.flatten
    |> SegmentSet.of_list
  in
  SegmentSet.fold
    (fun s acc ->
      if SegmentSet.mem (find_opposing_pair s) segments then acc + 1 else acc)
    segments
    0
   |> string_of_int

let pt2 () =
  let segments =
    In_channel.with_open_text "inputs/day03.txt" In_channel.input_lines
    |> List.mapi (fun i l -> process i l)
    |> List.flatten
    |> unique_pairs
    |> SegmentSet.of_list
  in
  let a = SegmentSet.fold
    (fun s acc ->
      if SegmentSet.mem (rotate_90_degrees_cw s) segments then acc + 1 else acc)
    segments
    0
  in
  string_of_int (a / 2)

let () =
  Printf.printf "Part 1: %s\n" (pt1 ());
  Printf.printf "Part 2: %s\n" (pt2 ())
