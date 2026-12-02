import "../../inputs/day-02.txt" as puzzle_input : Str

main! = |_args| {
	echo!("Part 1: ${(parse_input(puzzle_input) |> part1).to_str()}\n")
	Ok({})
}

parse_input : Str -> List(U8)
parse_input = |input| input.trim().to_utf8().map(
	|char| match char {
		'r' => 0
		'o' => 1
		'y' => 2
		'g' => 3
		'b' => 4
		'v' => 5
		_ => crash "invalid input"
	},
)

color_cycle_length = 6

distance_to_next_waypoint : U8, U8 -> U8
distance_to_next_waypoint = |current_color, target_color| {
	if current_color >= target_color {
		color_cycle_length - (current_color - target_color)
	} else {
		target_color - current_color
	}
}

part1 : List(U8) -> U64
part1 = |program| {
	(total_distance, _) = program.fold(
		(0.U64, 0.U8),
		|(distance, current_color), target_color| {
			step = distance_to_next_waypoint(current_color, target_color)
			(distance + step.to_u64(), target_color)
		},
	)
	total_distance
}

expect parse_input("obbvb") |> part1 == 16
expect parse_input("roygbv") |> part1 == 11
expect parse_input("vbgyor") |> part1 == 30
expect parse_input("vvvvvv") |> part1 == 35
