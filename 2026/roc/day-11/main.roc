import "../../inputs/day-11.txt" as puzzle_input : Str

main! = |_args| {
	instructions = parse_input(puzzle_input)
	echo!("Part 1: ${part1(instructions).to_str()}\n")
	Ok({})
}

Instruction := { operation : I64 -> I64, condition : I64 -> Bool }.{
	parse_operation : Str -> (I64 -> I64)
	parse_operation = |text| match text {
		"acc = acc + ${x_string}" => {
			x = I64.from_str(x_string) ?? crash "invalid number"
			|acc| acc + x
		}
		"acc = ${x_string} - acc" => {
			x = I64.from_str(x_string) ?? crash "invalid number"
			|acc| x - acc
		}
		_ => crash "invalid operation string"
	}

	parse_condition : Str -> (I64 -> Bool)
	parse_condition = |text| match text {
		"acc > ${y_string}" => {
			y = I64.from_str(y_string) ?? crash "invalid number"
			|acc| acc > y
		}
		"acc < ${y_string}" => {
			y = I64.from_str(y_string) ?? crash "invalid number"
			|acc| acc < y
		}
		_ => crash "invalid operation string"
	}

	from_str : Str -> Instruction
	from_str = |text| match text {
		"${operation_text} if ${condition_text}" => {
			operation = parse_operation(operation_text)
			condition = parse_condition(condition_text)
			{ operation, condition }
		}
		operation_text => {
			operation = parse_operation(operation_text)
			condition = |_| True
			{ operation, condition }
		}
	}

	apply : I64, Instruction -> I64
	apply = |acc, { operation, condition }| if condition(acc) {
		operation(acc)
	} else {
		acc
	}
}

parse_input : Str -> List(Instruction)
parse_input = |input| input
	.trim()
	.split_on("\n")
	.map(Instruction.from_str)

part1 : List(Instruction) -> I64
part1 = |instructions| instructions.fold(2026, Instruction.apply)

test_input = "acc = acc + 48 if acc < 460\nacc = 1538 - acc\nacc = 2109 - acc if acc > 1055\nacc = acc + 513\nacc = acc + -8 if acc > 1554\nacc = 3937 - acc\nacc = 4773 - acc if acc > 2385\nacc = acc + 1 if acc > 2380\nacc = 4765 - acc if acc < 2382\nacc = acc + -1 if acc < 2384\nacc = 4769 - acc if acc < 2385\nacc = acc + -359"
expect test_input |> parse_input |> part1 == 3545
