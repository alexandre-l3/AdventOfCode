type coordinates =
  | At of int * int
  | From of int * int * string
  | Between of string * string

module StringMap = Map.Make (String)
module StringSet = Set.Make (String)

let contains_substring s sub =
  let len_s = String.length s in
  let len_sub = String.length sub in
  let rec check i =
    if i + len_sub > len_s then false
    else if String.sub s i len_sub = sub then true
    else check (i + 1)
  in
  check 0

let process line =
  let parse_pair token make = Scanf.sscanf token "%d,%d%!" make in
  match String.split_on_char ' ' line with
  | [ name; "is"; "at"; coords ] ->
      parse_pair coords (fun x y -> (name, At (x, y)))
  | [ name; "is"; offset; "from"; other ] ->
      parse_pair offset (fun dx dy -> (name, From (dx, dy, other)))
  | [ name; "is"; "between"; left; "and"; right ] ->
      (name, Between (left, right))
  | _ -> failwith ("Invalid clue: " ^ line)

let ( +: ) (x, y) (x', y') = (x + x', y + y')
let ( /: ) (x, y) k = (x / k, y / k)

let rec find_item item map =
  match StringMap.find item map with
  | At (a, b) -> (a, b)
  | From (a, b, other) -> (a, b) +: find_item other map
  | Between (x, y) ->
      let u = find_item x map in
      let v = find_item y map in
      (u +: v) /: 2

let pt1 =
  In_channel.with_open_text "inputs/day07.txt" In_channel.input_lines
  |> List.map process
  |> List.fold_left (fun acc (i, c) -> StringMap.add i c acc) StringMap.empty
  |> find_item "SHOVEL"
  |> fun (a, b) -> string_of_int a ^ "," ^ string_of_int b

let gaussian_elimination a b =
  let n = Array.length a in
  let m = Array.length a.(0) in
  let eps = 1e-9 in

  let rec forward_elimination p c =
    if p >= n || c >= m then None
    else
      let best = ref p in
      for r = p + 1 to n - 1 do
        if abs_float a.(r).(c) > abs_float a.(!best).(c) then best := r
      done;

      let coefficient = a.(!best).(c) in
      if abs_float coefficient < eps then forward_elimination p (c + 1)
      else if c = m - 1 then
        let bx, by = b.(!best) in
        Some (bx /. coefficient, by /. coefficient)
      else (
        if !best <> p then (
          let tmp_a = a.(p) in
          a.(p) <- a.(!best);
          a.(!best) <- tmp_a;

          let tmp_b = b.(p) in
          b.(p) <- b.(!best);
          b.(!best) <- tmp_b);

        let px, py = b.(p) in
        for r = p + 1 to n - 1 do
          let factor = a.(r).(c) /. a.(p).(c) in
          for k = c to m - 1 do
            a.(r).(k) <- a.(r).(k) -. (factor *. a.(p).(k))
          done;
          let bx, by = b.(r) in
          b.(r) <- (bx -. (factor *. px), by -. (factor *. py))
        done;
        forward_elimination (p + 1) (c + 1))
  in
  forward_elimination 0 0

let pt2 =
  let clues =
    In_channel.with_open_text "inputs/day07.txt" In_channel.input_lines
    |> List.map process
  in

  let names =
    clues
    |> List.fold_left
         (fun acc (l, c) ->
           let acc = StringSet.add l acc in
           match c with
           | At _ -> acc
           | From (_, _, n) -> StringSet.add n acc
           | Between (a, b) -> StringSet.add_seq (List.to_seq [ a; b ]) acc)
         StringSet.empty
  in
  let size = StringSet.cardinal names in

  let name_to_index =
    names
    |> StringSet.filter (fun x -> x <> "X")
    |> (fun s -> StringSet.fold (fun n acc -> n :: acc) s [ "X" ])
    |> List.mapi (fun i x -> (x, i))
    |> List.to_seq |> StringMap.of_seq
  in

  let make_equation (name, clue) =
    let row = Array.make size 0.0 in
    let add landmark coefficient =
      let i = StringMap.find landmark name_to_index in
      row.(i) <- row.(i) +. coefficient
    in
    let rhs =
      match clue with
      | At (x, y) ->
          add name 1.0;
          (float x, float y)
      | From (x, y, other) ->
          add name 1.0;
          add other (-1.0);
          (float x, float y)
      | Between (left, right) ->
          add name 2.0;
          add left (-1.0);
          add right (-1.0);
          (0.0, 0.0)
    in
    (row, rhs)
  in
  let matrix, column =
    clues |> List.map make_equation |> Array.of_list |> Array.split
  in

  let round_to_int x = Float.to_int (Float.round x) in
  match gaussian_elimination matrix column with
  | None -> failwith "shrug"
  | Some (x, y) -> Printf.sprintf "%d,%d" (round_to_int x) (round_to_int y)

let () =
  Printf.printf "Part 1: %s\n" pt1;
  Printf.printf "Part 2: %s\n" pt2
