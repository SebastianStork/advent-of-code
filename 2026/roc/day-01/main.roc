import "../../inputs/day-01.txt" as input : Str

parse_id = |line|
	match U64.from_str(line) {
		Ok(id) => id
		Err(_) => crash "Invalid ID: ${line}"
	}

main! = |_args| {
	ids = input
		.trim()
		.split_on("\n")
		.map(parse_id)

	counts_by_id = ids.fold(Dict.empty(), |counts, id| counts.update(id, |previous| Ok(previous.ok_or(0) + 1.U64)))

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
