import "../../inputs/day-02.txt" as puzzle_input : Str

main! = |_args| {
	input = parse_input(puzzle_input)
	echo!("Part 1: ${part1(input).to_str()}\n")
	echo!("Part 2: ${part2(input).to_str()}\n")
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

part2 : List(U8) -> U64
part2 = |program| {
	non_red_colors = Set.from_list(program).remove(0)

	full_cycles = program.len() - non_red_colors.len()
	transition_steps = non_red_colors.to_list().sort_reversed() |> part1

	full_cycles * color_cycle_length.to_u64() + transition_steps
}

expect parse_input("obbvb") |> part1 == 16
expect parse_input("roygbv") |> part1 == 11
expect parse_input("vbgyor") |> part1 == 30
expect parse_input("vvvvvv") |> part1 == 35

expect parse_input("rrbbyy") |> part2 == 32
expect parse_input("vrvbvg") |> part2 == 33
expect parse_input("groovyyoyo") |> part2 == 55
expect parse_input("roygbvroygbvroygbv") |> part2 == 103
