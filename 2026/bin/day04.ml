let chunk_string barcode k =
  let n = String.length barcode in
  let rec aux i acc =
    if i >= n then List.rev acc
    else
      let len = min k (n - i) in
      let chunk = String.sub barcode i len in
      aux (i + len) (chunk :: acc)
  in
  aux 0 []

let compare_prefix p q =
  let l = min (String.length p) (String.length q) in

  let s =
    String.init l (fun i ->
      match (p.[i], q.[i]) with
      | '?', c | c, '?' -> c
      | a, b when Char.equal a b -> a
      | _ -> '*')
  in

  if String.contains s '*' then Error "not compatible" else Ok s

let rec is_pattern_valid chunk = function
  | [] -> true
  | h :: t ->
      let res = compare_prefix chunk h in
      (match res with
      | Ok updated_prefix -> is_pattern_valid updated_prefix t
      | Error _ -> false)

let find_min_instruction barcode =
  let n = String.length barcode in
  Seq.ints 1
  |> Seq.take n
  |> Seq.map (fun i ->
    let chunks = chunk_string barcode i in
    let chunk = List.nth chunks 0 in
    let tail = List.drop 1 chunks in
    is_pattern_valid chunk tail)
  |> Seq.find_index (fun x -> x)
  |> Option.get
  |> ( + ) 1

let pt1 =
  In_channel.with_open_text "inputs/day04.txt" In_channel.input_lines
  |> List.map find_min_instruction
  |> List.fold_left ( + ) 0
  |> string_of_int

let pt2 =
  In_channel.with_open_text "inputs/day04.txt" In_channel.input_lines
  |> String.concat ""
  |> find_min_instruction
  |> string_of_int

let () =
  Printf.printf "Part 1: %s\n" pt1;
  Printf.printf "Part 2: %s\n" pt2
