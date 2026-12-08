import "../../inputs/day-08.txt" as puzzle_input : Str

main! = |_args| {
	parameters = parse_input(puzzle_input)
	echo!("Part 1: ${part1(parameters)}\n")
	Ok({})
}

Password_Parameters : { seed : Str, start : U64, length : U64 }

parse_input : Str -> Password_Parameters
parse_input = |input| {
	lines = input.trim().split_on("\n")

	seed = match lines.get(0) ?? crash "invalid input" {
		"Seed: ${s}" => s
		_ => crash "invalid input"
	}
	start = match lines.get(1) ?? crash "invalid input" {
		"Password start: ${string}" => U64.from_str(string) ?? crash "invalid number"
		_ => crash "invalid input"
	}
	length = match lines.get(2) ?? crash "invalid input" {
		"Password length: ${string}" => U64.from_str(string) ?? crash "invalid number"
		_ => crash "invalid input"
	}

	{ seed, start, length }
}

substring : Str, U64, U64 -> Str
substring = |text, start, length| text.to_utf8().sublist({ start: start, len: length }) |> Str.from_utf8_lossy

reverse_string : Str -> Str
reverse_string = |text| text.to_utf8().rev() |> Str.from_utf8_lossy

extend_seed : Str, U64, U64 -> Str
extend_seed = |seed, step, length| if seed.count_utf8_bytes() >= length {
	seed
} else {
	reversed_segment = seed |> substring(step - 1, step) |> reverse_string
	new_seed = seed.concat(reversed_segment)
	extend_seed(new_seed, step + 1, length)
}

part1 : Password_Parameters -> Str
part1 = |{ seed, start, length }| seed |> extend_seed(1, start + length) |> substring(start - 1, length)

expect "Seed: abcde\nPassword start: 60\nPassword length: 8" |> parse_input |> part1 == "dceacbed"
