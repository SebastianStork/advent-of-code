import "../../inputs/day-01.txt" as input : Str

main! = |_args| {
	ids = input
		.trim()
		.split_on("\n")
		.map_try(U64.from_str) ?? crash "invalid input"

	counts_by_id = ids.fold(Dict.empty(), |counts, id| counts.update(id, |count| Ok(count.ok_or(0) + 1.U64)))

	sorted_ids = counts_by_id
		.to_list()
		.sort_by_reversed(|(_, count)| count)
		.map(|(id, _)| id)

	three_most_common_ids = sorted_ids.take_first(3)
	three_least_common_ids = sorted_ids.take_last(3)

	part1 = three_most_common_ids.fold(1, U64.times).to_str()
	part2 = three_least_common_ids.fold(1, U64.times).to_str()

	echo!("Part 1: ${part1}\n")
	echo!("Part 2: ${part2}\n")
	Ok({})
}
