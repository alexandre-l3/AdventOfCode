module StringMap = Map.Make (String)

let pt1 () =
  In_channel.with_open_text "inputs/day01.txt" In_channel.input_lines
  |> List.fold_left (fun acc l ->
       StringMap.update l (function
         | None -> Some 1
         | Some n -> Some (n + 1)) acc) StringMap.empty
  |> StringMap.bindings
  |> List.sort (fun (_, a) (_, b) -> compare b a)
  |> List.take 3
  |> List.map (fun (k, _) -> int_of_string k)
  |> List.fold_left ( * ) 1

let pt2 () =
  In_channel.with_open_text "inputs/day01.txt" In_channel.input_lines
  |> List.fold_left (fun acc l ->
       StringMap.update l (function
         | None -> Some 1
         | Some n -> Some (n + 1)) acc) StringMap.empty
  |> StringMap.bindings
  |> List.sort (fun (_, a) (_, b) -> compare a b)
  |> List.take 3
  |> List.map (fun (k, _) -> int_of_string k)
  |> List.fold_left ( * ) 1

let () =
  Printf.printf "Part 1: %d\n" (pt1 ());
  Printf.printf "Part 2: %d\n" (pt2 ())
