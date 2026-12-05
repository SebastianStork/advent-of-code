import "../../inputs/day-05.txt" as puzzle_input : Str

main! = |_args| {
	buttons = parse_input(puzzle_input)
	echo!("Part 1: ${part1(buttons).to_str()}\n")
	echo!("Part 2: ${part2(buttons).to_str()}\n")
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
	press_once = |numbers| numbers.to_list().join_map(|current| buttons.map(|button| apply_button(current, button))) |> Set.from_list

	after_one = Set.from_list([0]) |> press_once
	after_two = after_one |> press_once
	after_three = after_two |> press_once

	after_one.union(after_two).union(after_three).to_list().sum()
}

reachable_numbers : List(Button), U64 -> Set(U64)
reachable_numbers = |buttons, upper_bound| {
	visit = |current, seen| if current > upper_bound or seen.contains(current) {
		seen
	} else {
		buttons.fold(seen.insert(current), |seen_so_far, button| visit(apply_button(current, button), seen_so_far))
	}

	visit(0, Set.empty())
}

part2 : List(Button) -> U64
part2 = |buttons| reachable_numbers(buttons, 9999).to_list().sum()

expect "[9] [*9] [/2] [1->9] [oct] [bksp]" |> parse_input |> part1 == 4268
expect "[9] [*9] [/2] [1->9] [oct] [bksp]" |> parse_input |> part2 == 35332647
