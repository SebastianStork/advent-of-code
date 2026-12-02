import "../../inputs/day-01.txt" as puzzle_input : Str

main! = |_args| {
	ids = parse_input(puzzle_input)
	ranked_ids = rank_ids_by_count(ids)
	echo!("Part 1: ${part1(ranked_ids).to_str()}\n")
	echo!("Part 2: ${part2(ranked_ids).to_str()}\n")
	Ok({})
}

parse_input : Str -> List(U64)
parse_input = |input| {
	input
		.trim()
		.split_on("\n")
		.map_try(U64.from_str) ?? crash "invalid input"
}

rank_ids_by_count : List(U64) -> List(U64)
rank_ids_by_count = |ids| {
	counts_by_id = ids.fold(Dict.empty(), |counts, id| counts.update(id, |count| Ok(count.ok_or(0) + 1.U64)))

	counts_by_id
		.to_list()
		.sort_by_reversed(|(_, count)| count)
		.map(|(id, _)| id)
}

part1 : List(U64) -> U64
part1 = |ranked_ids| ranked_ids.take_first(3).fold(1, U64.times)

part2 : List(U64) -> U64
part2 = |ranked_ids| ranked_ids.take_last(3).fold(1, U64.times)

expect {
	sample_input =
		\\57
		\\57
		\\55
		\\57
		\\76
		\\78
		\\57
		\\45
		\\43
		\\78
		\\43
		\\76
		\\43
		\\78
		\\57
		\\45
		\\57
		\\76
		\\43
		\\43
		\\76

	ranked_ids = rank_ids_by_count(parse_input(sample_input))
	(part1(ranked_ids), part2(ranked_ids)) == (186276, 193050)
}
