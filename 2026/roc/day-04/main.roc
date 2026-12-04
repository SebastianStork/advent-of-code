import "../../inputs/day-04.txt" as puzzle_input : Str

main! = |_args| {
	barcodes = parse_input(puzzle_input)
	echo!("Part 1: ${part1(barcodes).to_str()}\n")
	echo!("Part 2: ${part2(barcodes).to_str()}\n")
	Ok({})
}

Barcode : List(U8)

parse_input : Str -> List(Barcode)
parse_input = |input| input
	.trim()
	.split_on("\n")
	.map(Str.to_utf8)

split_at_every : Barcode, U64 -> List(List(U8))
split_at_every = |barcode, chunk_len| {
	if barcode.len() <= chunk_len {
		[barcode.concat(List.repeat('?', chunk_len - barcode.len()))]
	} else {
		{ before, others } = barcode.split_at(chunk_len)
		[before].concat(others |> split_at_every(chunk_len))
	}
}

colors_match : List(U8) -> Bool
colors_match = |colors| (colors |> Set.from_list).remove('?').len() <= 1

repeats_every : Barcode, U64 -> Bool
repeats_every = |barcode, pattern_len| {
	chunks = split_at_every(barcode, pattern_len)
	positions = (0..<pattern_len).iter() |> List.from_iter
	positions.all(
		|position| {
			colors = chunks.map(|chunk| chunk.get(position) ?? crash "invalid state")
			colors_match(colors)
		},
	)
}

shortest_print_pattern_len : Barcode -> U64
shortest_print_pattern_len = |barcode| (1..=barcode.len())
	.iter()
	|> List.from_iter
	.find_first(|pattern_len| barcode |> repeats_every(pattern_len)) ?? crash "invalid state"

part1 : List(Barcode) -> U64
part1 = |barcodes| barcodes
	.map(shortest_print_pattern_len)
	.sum()

part2 : List(Barcode) -> U64
part2 = |barcodes| barcodes.join() |> shortest_print_pattern_len

expect "rgbrgbrgbr" |> parse_input |> part1 == 3
expect "?rv" |> parse_input |> part1 == 2
expect "o??v???y" |> parse_input |> part1 == 5
expect "??bg?v??" |> parse_input |> part1 == 4
expect "??b?????" |> parse_input |> part1 == 1
expect "???" |> parse_input |> part1 == 1
expect "rgbrgbrgbr\n?rv\no??v???y\n??bg?v??\n??b?????\n???" |> parse_input |> part1 == 16

expect "rro??\n?g\n?g???\n??r?????\n??g?\n??\nyy?v?o\n???v\nb?g??\n?y??v?or\n????r?o\n??\n?????\n?r??v?r" |> parse_input |> part2 == 16
