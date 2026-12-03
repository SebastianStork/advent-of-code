import "../../inputs/day-03.txt" as puzzle_input : Str

main! = |_args| {
	trees = parse_input(puzzle_input)
	echo!("Part 1: ${part1(trees).to_str()}\n")
	echo!("Part 2: ${part2(trees).to_str()}\n")
	Ok({})
}

Point : { x : U64, y : U64 }

Vector : { x : I64, y : I64 }

parse_input : Str -> (Set(Point), U64)
parse_input = |input| {
	result = input
		.trim()
		.split_on("\n")
		.map_with_index(|line, y| line.to_utf8().map_with_index(|symbol, x| { x, y, symbol }))
		.join()
		.keep_if(|{ symbol, .. }| symbol == '#')
		.map(|{ x, y, .. }| { x, y })
		|> Set.from_list
	dimensions = input.trim().split_on("\n").len()
	(result, dimensions)
}

is_square : Set(Point), Point, Vector -> Bool
is_square = |trees, corner0, vector| {
	x = corner0.x.to_i64_wrap()
	y = corner0.y.to_i64_wrap()

	perpendicular_vector = { x: -vector.y, y: vector.x }

	corner1 = { x: x + vector.x, y: y + vector.y }
	corner2 = { x: x + vector.x + perpendicular_vector.x, y: y + vector.y + perpendicular_vector.y }
	corner3 = { x: x + perpendicular_vector.x, y: y + perpendicular_vector.y }

	contains_corner = |corner| trees.contains({ x: corner.x.to_u64_try() ?? crash "invalid state", y: corner.y.to_u64_try() ?? crash "invalid state" })

	contains_corner(corner1)
		and contains_corner(corner2)
		and contains_corner(corner3)
}

part1 : (Set(Point), U64) -> U64
part1 = |(trees, dimensions)| trees
	.to_list()
	.map(|tree| (1..<(dimensions - tree.x.max(tree.y))).iter().map(|i| { tree, i }) |> List.from_iter)
	.join()
	.keep_if(|{ tree, i }| is_square(trees, tree, { x: i.to_i64_wrap(), y: 0 }))
	.len()

possible_vectors : Point, U64 -> List(Vector)
possible_vectors = |point, side_length| {
	room_right = side_length - 1 - point.x
	room_below = side_length - 1 - point.y
	max_dx = room_right.min(room_below)

	dxs = (1..=max_dx).iter() |> List.from_iter
	dxs.join_map(|dx| {
		max_dy = point.x.min(room_below - dx)
		(0..=max_dy).iter()
			.map(|dy| { x: dx.to_i64_wrap(), y: dy.to_i64_wrap() })
			|> List.from_iter
	})
}

part2 : (Set(Point), U64) -> U64
part2 = |(trees, dimensions)| trees
	.to_list()
	.map(|tree| possible_vectors(tree, dimensions).map(|vector| { tree, vector }))
	.join()
	.keep_if(|{ tree, vector }| is_square(trees, tree, vector))
	.len()

expect "#...#\n.....\n.....\n.....\n#...#" |> parse_input |> part1 == 1
expect ".#..#\n.....\n.....\n.#..#\n....." |> parse_input |> part1 == 1
expect ".....\n.....\n.##..\n.##..\n....." |> parse_input |> part1 == 1
expect "#.###\n.##.#\n##.##\n.#.#.\n.##.#" |> parse_input |> part1 == 1
expect "#..#\n.##.\n.##.\n#..#" |> parse_input |> part1 == 2
expect "#...#\n.....\n..#.#\n.....\n#.#.#" |> parse_input |> part1 == 2
expect "#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#" |> parse_input |> part1 == 2
expect ".##..\n.##.#\n.....\n#.##.\n..##." |> parse_input |> part1 == 2
expect "#.#.#\n.....\n#.#.#\n.....\n#.#.#" |> parse_input |> part1 == 5
expect "#####\n#####\n#####\n#####\n#####" |> parse_input |> part1 == 30

expect "#...#\n.....\n.....\n.....\n#...#" |> parse_input |> part2 == 1
expect ".#...\n....#\n.....\n#....\n...#." |> parse_input |> part2 == 1
expect "..#..\n.....\n#...#\n.....\n..#.." |> parse_input |> part2 == 1
expect "....#..\n.......\n#......\n.......\n......#\n.......\n..#...." |> parse_input |> part2 == 1
expect "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#" |> parse_input |> part2 == 6
expect "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#.." |> parse_input |> part2 == 6
expect "#.###\n.##.#\n##.##\n.#.#.\n.##.#" |> parse_input |> part2 == 5
expect "#######\n#######\n#######\n#######\n#######\n#######\n#######" |> parse_input |> part2 == 196
