import "../../inputs/day-07.txt" as puzzle_input : Str

main! = |_args| {
	instructions = parse_input(puzzle_input)
	echo!("Part 1: ${part1(instructions)}\n")
	Ok({})
}

Instruction : [At(I64, I64), Between(Str, Str), From(I64, I64, Str)]

parse_coord : Str -> I64
parse_coord = |text| I64.from_str(text) ?? crash "invalid number: ${text}"

parse_input : Str -> Dict(Str, Instruction)
parse_input = |input| input
	.trim()
	.split_on("\n")
	.map(
		|line| match line {
			"${location} is at ${x},${y}" => (location, At(parse_coord(x), parse_coord(y)))
			"${location} is ${dx},${dy} from ${origin}" => (location, From(parse_coord(dx), parse_coord(dy), origin))
			"${location} is between ${first} and ${second}" => (location, Between(first, second))
			_ => crash "invalid pattern"
		},
	)
	|> Dict.from_list

resolve_location : Str, Dict(Str, Instruction) -> (I64, I64)
resolve_location = |location, instructions| match instructions.get(location) ?? crash "unknown location" {
	At(x, y) => (x, y)
	From(dx, dy, origin) => {
		(origin_x, origin_y) = resolve_location(origin, instructions)
		(origin_x + dx, origin_y + dy)
	}
	Between(first, second) => {
		(x1, y1) = resolve_location(first, instructions)
		(x2, y2) = resolve_location(second, instructions)
		((x1 + x2) / 2, (y1 + y2) / 2)
	}
}

part1 : Dict(Str, Instruction) -> Str
part1 = |instructions| {
	(x, y) = resolve_location("SHOVEL", instructions)
	"${x.to_str()},${y.to_str()}"
}

expect "A is at 10606,13707\nB is +17,-161 from A\nC is -91,+60 from D\nE is at 10379,13888\nG is +0,-0 from H\nSHOVEL is between F and C\nF is at 9960,13817\nD is between E and B" |> parse_input |> part1 == "10185,13797"
