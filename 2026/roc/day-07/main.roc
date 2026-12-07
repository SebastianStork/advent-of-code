import "../../inputs/day-07.txt" as puzzle_input : Str

main! = |_args| {
	instructions = parse_input(puzzle_input)
	echo!("Part 1: ${part1(instructions)}\n")
	Ok({})
}

parse_input : Str -> Dict(Str, Str)
parse_input = |input| input.trim()
	.split_on("\n")
	.map(
		|line| match line {
			"${location} is ${instruction}" => (location, instruction)
			_ => crash "invalid pattern"
		},
	)
	.fold(Dict.empty(), |instructions, (location, instruction)| instructions.insert(location, instruction))

parse_coordinate : Str -> I64
parse_coordinate = |text| I64.from_str(text) ?? crash "invalid number: ${text}"

resolve_location : Str, Dict(Str, Str) -> (I64, I64)
resolve_location = |location, instructions| match instructions.get(location) ?? crash "unknown location" {
	"at ${x},${y}" => (parse_coordinate(x), parse_coordinate(y))
	"${x},${y} from ${origin}" => resolve_location(origin, instructions) |> (|(origin_x, origin_y)| (origin_x + parse_coordinate(x), origin_y + parse_coordinate(y)))
	"between ${location1} and ${location2}" => (resolve_location(location1, instructions), resolve_location(location2, instructions)) |> (|((x1, y1), (x2, y2))| ((x1 + x2) / 2, (y1 + y2) / 2))
	_ => crash "invalid instruction pattern"
}

part1 : Dict(Str, Str) -> Str
part1 = |instructions| resolve_location("SHOVEL", instructions) |> (|(x, y)| "${x.to_str()},${y.to_str()}")

expect "A is at 10606,13707\nB is +17,-161 from A\nC is -91,+60 from D\nE is at 10379,13888\nG is +0,-0 from H\nSHOVEL is between F and C\nF is at 9960,13817\nD is between E and B" |> parse_input |> part1 == "10185,13797"
