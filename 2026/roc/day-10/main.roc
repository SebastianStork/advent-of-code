import "../../inputs/day-10.txt" as puzzle_input : Str

main! = |_args| {
	regions = parse_input(puzzle_input)
	echo!("Part 1: ${part1(regions).to_str()}\n")
	Ok({})
}

Object : [Path, Crystal, Robot, Shelter]

Region : List(List(Object))

parse_input : Str -> List(Region)
parse_input = |input| input
	.trim()
	.split_on("\n\n")
	.map(
		|region_text| region_text
			.split_on("\n")
			.map(
				|line| line.to_utf8().map(
					|symbol| match symbol {
						'.' => Path
						'#' => Crystal
						'@' => Robot
						'S' => Shelter
						_ => crash "invalid symbol"
					},
				),
			),
	)

Position : (U64, U64)

neighbors : Position -> List((Position))
neighbors = |(x, y)| [
	(x, y - 1),
	(x, y + 1),
	(x - 1, y),
	(x + 1, y),
]

object_at : Region, Position -> Object
object_at = |region, (x, y)| region.get(y).map_ok(|row| row.get(x) ?? Crystal) ?? Crystal

shortest_shelter_distance : List((Position, U64)), Set(Position), Region -> U64
shortest_shelter_distance = |queue, visited, region| match queue {
	[] => crash "no reachable shelter"
	[(current, distance), .. as remaining] => if object_at(region, current) == Shelter {
		distance
	} else {
		next_positions = neighbors(current)
			.drop_if(|pos| visited.contains(pos))
			.keep_if(
				|pos| {
					object = object_at(region, pos)
					object == Path or object == Shelter
				},
			)

		new_queue = remaining.concat(next_positions.map(|pos| (pos, distance + 1)))
		new_visited = next_positions.fold(visited, |seen, pos| seen.insert(pos))
		shortest_shelter_distance(new_queue, new_visited, region)
	}
}

region_score : Region -> U64
region_score = |region| {
	robot_positions = region
		.map_with_index(|row, y| row.map_with_index(|object, x| (object, x, y)))
		.join()
		.keep_if(|(object, _, _)| object == Robot)
		.map(|(_, x, y)| (x, y))

	robot_positions.map(|start| shortest_shelter_distance([(start, 0)], Set.single(start), region)).sum()
}

part1 : List(Region) -> U64
part1 = |regions| regions.map(region_score).fold(1, U64.times)

expect "###################\n#@#...#@....#@....#\n#.#.#.#.###.#.#####\n#...#.#.#.#.#.#...#\n#.#####.#.#.#.#.#.#\n#....S#...#S#...#S#\n###################" |> parse_input |> part1 == 28
expect "###################\n#@#...#@....#@....#\n#.#.#.#.###.#.#####\n#...#.#.#.#.#.#...#\n#.#####.#.#.#.#.#.#\n#....S#...#S#...#S#\n###################\n\n#########################\n#@..#.#@....#@..#.#@....#\n#.###.#.#####.#.#.#####.#\n#.....#.#...#.#.#.#.#...#\n#####.#.#.###.###.#.#.###\n#....S#....S#....S#....S#\n#########################\n\n#########################\n#@..#...#@....#.#@......#\n#.#.#.#.#.#####.#.#.#####\n#.#...#.#.#.....#.#.....#\n#.#######.#.###.#.#####.#\n#...#...#.#...#.#.#...#.#\n#.#.#.###.###.#.#.###.#.#\n#.#....S#.....#S#...#..S#\n#########################" |> parse_input |> part1 == 48384
