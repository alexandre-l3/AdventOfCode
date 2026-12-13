type parameters = Paramters of string * int * int

let format s =
  Scanf.sscanf s "Seed: %[^;];Password start: %d;Password length: %d"
    (fun w i l -> Paramters (w, i, l))

let rec find_password i = function
  | Paramters (seed, start, length) ->
      if String.length seed < start + length then
        let reversed =
          String.sub seed i (i + 1)
          |> String.to_seq |> List.of_seq |> List.rev |> List.to_seq
          |> String.of_seq
        in
        find_password (i + 1) (Paramters (seed ^ reversed, start, length))
      else String.sub seed (start - 1) length

let pt1 =
  In_channel.with_open_text "inputs/day08.txt" In_channel.input_lines
  |> String.concat ";" |> format |> find_password 0

let rec find_original_position start seed_length =
  if start <= seed_length then start
  else
    let d = float_of_int (start - seed_length) in
    let step = int_of_float (ceil ((sqrt (1.0 +. (8.0 *. d)) -. 1.0) /. 2.0)) in
    let tri n = n * (n + 1) / 2 in
    let offset = start - seed_length - tri (step - 1) in
    find_original_position ((2 * step) - offset) seed_length

let pt2 =
  let (Paramters (seed, start, length)) =
    In_channel.with_open_text "inputs/day08.txt" In_channel.input_lines
    |> String.concat ";" |> format
  in

  let start = start + 100_000_000_000_000 in
  Seq.ints start |> Seq.take length
  |> Seq.map (fun i -> find_original_position i (String.length seed))
  |> Seq.map (fun i -> String.get seed (i - 1))
  |> String.of_seq

let () =
  Printf.printf "Part 1: %s\n" pt1;
  Printf.printf "Part 2: %s\n" pt2
