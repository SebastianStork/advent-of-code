import "../../inputs/day-05.txt" as puzzle_input : Str

main! = |_args| {
	buttons = parse_input(puzzle_input)
	echo!("Part 1: ${part1(buttons).to_str()}\n")
	Ok({})
}

Button : [Append(U64), Divide(U64), Drop_Last, Multiply(U64), Replace((Str, Str)), To_Octal]

parse_input : Str -> List(Button)
parse_input = |input| {
	buttons = input.trim().split_on(" ").map_try(
		|string| match string {
			"[oct]" => Ok(To_Octal)
			"[bksp]" => Ok(Drop_Last)
			"[*${num}]" => Ok(Multiply(U64.from_str(num)?))
			"[/${num}]" => Ok(Divide(U64.from_str(num)?))
			"[${num1}->${num2}]" => Ok(Replace((num1, num2)))
			"[${num}]" => Ok(Append(U64.from_str(num)?))
			_ => Err(Invalid_Button)
		},
	)

	buttons ?? crash "invalid input"
}

to_oct : U64 -> U64
to_oct = |num| if num < 8 {
	num
} else {
	to_oct(num / 8) * 10 + num % 8
}

apply_button : U64, Button -> U64
apply_button = |num, button| match button {
	To_Octal => to_oct(num)
	Drop_Last => num / 10
	Multiply(multiplier) => num * multiplier
	Divide(divisor) => num / divisor
	Replace((search, replacement)) => num.to_str().replace_each(search, replacement) |> U64.from_str ?? crash "invalid state"
	Append(digit) => num * 10 + digit
}

part1 : List(Button) -> U64
part1 = |buttons| {
	buttons.join_map(|button1|
		buttons.join_map(|button2|
			buttons.map(|button3|
				[button1, button2, button3].fold(0, apply_button))))
		|> Set.from_list
		.to_list().sum()
}

expect "[9] [*9] [/2] [1->9] [oct] [bksp]" |> parse_input |> part1 == 4268
