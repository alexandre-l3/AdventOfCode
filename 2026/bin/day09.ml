let pt1 =
  let grid =
    In_channel.with_open_text "inputs/day09.txt" In_channel.input_lines
    |> List.map (fun l -> String.to_seq l |> Array.of_seq)
    |> Array.of_list
  in

  let queue = Queue.create 

let pt2 =
  In_channel.with_open_text "inputs/day09.txt" In_channel.input_lines
  |> fun _lines -> "TODO"

let () =
  Printf.printf "Part 1: %s\n" pt1;
  Printf.printf "Part 2: %s\n" pt2
