module CharMap = Map.Make (Char)

let distance a b =
  let colours = [ 'r'; 'o'; 'y'; 'g'; 'b'; 'v' ] in
  let f = (fun x -> x = a) in
  let g = (fun x -> x = b) in
  let i = Option.get (List.find_index f colours) in
  let j = Option.get (List.find_index g colours) in
  if i < j then j - i else j - i + 6

let execute program =
  let rec aux acc current = function
    | [] -> acc
    | next :: tail -> aux (acc + distance current next) next tail
  in
  aux 0 'r' program

let pt1 () =
  let _line =
    In_channel.with_open_text "inputs/day02.txt" In_channel.input_line
  in
  let program = Option.get _line |> String.to_seq |> List.of_seq in
  string_of_int (execute program)

let maximise_distance frequencies =
  let rec aux acc current frequencies =
    if frequencies = [] then acc
    else
      let (furthest, max_distance) =
        List.fold_left
          (fun (m, d) (c, _) ->
            let dist = distance current c in
            if dist > d then (c, dist) else (m, d))
          (current, Int.min_int) frequencies
      in
      let count = List.assoc furthest frequencies in
      let frequencies = List.remove_assoc furthest frequencies in
      let acc = acc + max_distance + (count - 1) * 6 in
      aux acc furthest frequencies
  in
  aux 0 'r' frequencies

let pt2 () =
  let _line =
    In_channel.with_open_text "inputs/day02.txt" In_channel.input_line
  in
  let program = Option.get _line |> String.to_seq |> List.of_seq in
  let frequencies =
    List.fold_left
      (fun acc l ->
        CharMap.update l
          (function
            | None -> Some 1
            | Some n -> Some (n + 1))
          acc)
      CharMap.empty program
  in
  frequencies
  |> CharMap.bindings
  |> maximise_distance
  |> string_of_int

let () =
  Printf.printf "Part 1: %s\n" (pt1 ());
  Printf.printf "Part 2: %s\n" (pt2 ())
