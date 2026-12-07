module IntSet = Set.Make (Int)

type operation =
  | Append of int
  | Multiply of int
  | Divide of int
  | Replace of int * int
  | Octal
  | Backspace

let process = function
  | "[oct]" -> Octal
  | "[bksp]" -> Backspace
  | s when s.[1] = '*' -> Scanf.sscanf s "[*%d]" (fun n -> Multiply n)
  | s when s.[1] = '/' -> Scanf.sscanf s "[/%d]" (fun n -> Divide n)
  | s when String.contains s '>' -> Scanf.sscanf s "[%d->%d]" (fun a b -> Replace (a, b))
  | s -> Scanf.sscanf s "[%d]" (fun n -> Append n)

let replace_digit a b c =
  let to_char d = char_of_int (d + int_of_char '0') in
  if c = to_char a then to_char b else c

let calculate acc = function
  | Append n -> acc * 10 + n
  | Multiply n -> acc * n
  | Divide n -> acc / n
  | Replace (a, b) -> acc |> string_of_int |> String.map (replace_digit a b) |> int_of_string
  | Octal -> Printf.sprintf "%o" acc |> int_of_string
  | Backspace -> acc / 10

let combinations operations =
  let rec aux acc current rem =
    let acc = List.rev current :: acc in
    if rem = 0 then
      acc
    else
      List.fold_left
        (fun inner_acc i -> aux inner_acc (i :: current) (rem - 1))
        acc
        operations
  in
  operations
    |> List.map (fun x -> match x with
      | Append _ | Replace (0, _) -> Some x
      | _ -> None)
    |> List.filter Option.is_some
    |> List.map Option.get
    |> List.map (fun x -> aux [] [x] 2)
    |> List.flatten

let pt1 =
  let operations = In_channel.with_open_text "inputs/day05.txt" In_channel.input_line
    |> Option.get
    |> String.split_on_char ' '
    |> List.map process
  in
  combinations operations
    |> List.map (fun x -> 
      List.fold_left (fun acc o -> calculate acc o) 0 x)
    |> IntSet.of_list
    |> (fun x -> IntSet.fold ( + ) x 0)
    |> string_of_int

let sum_reachable_displays operations =
  let rec dfs visited value =
    if IntSet.mem value visited then
      visited
    else
      let visited = IntSet.add value visited in
      List.fold_left (fun acc op -> let next = calculate value op in if next < 10_000 then dfs acc next else acc) visited operations
  in
  dfs IntSet.empty 0
  |> (fun x -> IntSet.fold ( + ) x 0)

let pt2 =
  let operations = In_channel.with_open_text "inputs/day05.txt" In_channel.input_line
    |> Option.get
    |> String.split_on_char ' '
    |> List.map process
  in
  string_of_int (sum_reachable_displays operations)

let () =
  Printf.printf "Part 1: %s\n" pt1;
  Printf.printf "Part 2: %s\n" pt2
