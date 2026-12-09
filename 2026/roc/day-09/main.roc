import "../../inputs/day-09.txt" as puzzle_input : Str

main! = |_args| {
	parameters = parse_input(puzzle_input)
	echo!("Part 1: ${part1(parameters).to_str()}\n")
	Ok({})
}

Direction := [Above, Below, Left, Right].{
	opposite : Direction -> Direction
	opposite = |direction| match direction {
		Above => Below
		Below => Above
		Left => Right
		Right => Left
	}

	is_eq : _
}

Trace_Status : [Blocked, Possible, Required]

Trace := [Obstruction, Damaged_Trace, Trace(Direction, Direction)].{
	connection_status : Trace, Direction -> Trace_Status
	connection_status = |trace, dir| match trace {
		Obstruction => Blocked
		Damaged_Trace => Possible
		Trace(d, _) if d == dir => Required
		Trace(_, d) if d == dir => Required
		Trace(_, _) => Blocked
	}

	is_eq : _
}

parse_input : Str -> List(List(Trace))
parse_input = |input| input
	.trim()
	.split_on("\n")
	.map(
		|line| line.to_utf8().map(
			|symbol| match symbol {
				'#' => Obstruction
				'.' => Damaged_Trace
				'|' => Trace(Above, Below)
				'-' => Trace(Left, Right)
				'F' => Trace(Below, Right)
				'7' => Trace(Below, Left)
				'L' => Trace(Above, Right)
				'J' => Trace(Above, Left)
				_ => crash "invalid symbol"
			},
		),
	)

Position : (I128, I128)

neighbors : Position -> List((Position, Direction))
neighbors = |(x, y)| [
	((x, y - 1), Above),
	((x, y + 1), Below),
	((x - 1, y), Left),
	((x + 1, y), Right),
]

grid_indices : Position -> Try((U64, U64), _)
grid_indices = |(x, y)| Ok((x.to_u64_try()?, y.to_u64_try()?))

get_trace : List(List(Trace)), Position -> Trace
get_trace = |grid, position| match grid_indices(position) {
	Ok((x, y)) => grid.get(y).map_ok(|row| row.get(x) ?? Obstruction) ?? Obstruction
	Err(_) => Obstruction
}

set_trace : List(List(Trace)), Position, Trace -> List(List(Trace))
set_trace = |grid, position, trace| {
	(x, y) = grid_indices(position) ?? crash "invalid trace position"
	width = (grid.get(0) ?? crash "invalid state").len()
	(grid.join().set(y * width + x, trace) ?? crash "invalid state").chunks_of(width)
}

deduce_trace_shape : List(List(Trace)), Position -> Trace
deduce_trace_shape = |grid, position| {
	status_by_direction = (position |> neighbors).map(|(neighbor, direction)| (direction, get_trace(grid, neighbor).connection_status(direction.opposite())))
	required = status_by_direction.keep_if(|(_, status)| status == Required)
	available = status_by_direction.keep_if(|(_, status)| status != Blocked)

	selected = if required.len() == 2 {
		required
	} else if available.len() == 2 {
		available
	} else {
		[]
	}
	directions = selected.map(|(direction, _)| direction)

	match directions {
		[Above, Below] => Trace(Above, Below)
		[Left, Right] => Trace(Left, Right)
		[Below, Right] => Trace(Below, Right)
		[Below, Left] => Trace(Below, Left)
		[Above, Right] => Trace(Above, Right)
		[Above, Left] => Trace(Above, Left)
		_ => Damaged_Trace
	}
}

repair_traces : List(Position), List(List(Trace)) -> List(List(Trace))
repair_traces = |queue, grid| {
	if queue.is_empty() {
		return grid
	}

	position = queue.get(0) ?? crash "invalid state"
	remaining = queue.drop_first(1)
	if get_trace(grid, position) != Damaged_Trace {
		return repair_traces(remaining, grid)
	}

	new_trace = deduce_trace_shape(grid, position)
	if new_trace == Damaged_Trace {
		return repair_traces(remaining, grid)
	}

	new_queue = (position |> neighbors).rev().fold(remaining, |pending, (neighbor, _)| pending.append(neighbor))
	repair_traces(new_queue, set_trace(grid, position, new_trace))
}

get_print_time : U64, U64, Trace -> U64
get_print_time = |x, y, trace| {
	time = match trace {
		Trace(Above, Below) => 2
		Trace(Left, Right) => 3
		Trace(Below, Right) => 5
		Trace(Below, Left) => 7
		Trace(Above, Right) => 11
		Trace(Above, Left) => 13
		_ => return 0
	}
	position_factor = 1 + y + x * 1000
	position_factor * time
}

damaged_positions : List(List(Trace)) -> List(Position)
damaged_positions = |grid| grid.fold_with_index(
	[],
	|pending, row, y|
		row.fold_with_index(
			pending,
			|positions, trace, x|
				if trace == Damaged_Trace {
					positions.append((x.to_i128(), y.to_i128()))
				} else {
					positions
				},
		),
)

part1 : List(List(Trace)) -> U64
part1 = |grid| {
	repaired_grid = repair_traces(damaged_positions(grid), grid)
	repaired_grid.fold_with_index(0, |sum, row, y| row.fold_with_index(sum, |s, trace, x| s + get_print_time(x, y, trace)))
}

expect "...#..\n......\nF...F.\nL..7..\n......\n...#.." |> parse_input |> part1 == 290521
expect "F-7\n|#|\nL-J" |> parse_input |> part1 == 50104
expect "..........\n.|.F..|...\n..|....-..\n...L.F-..J\nL...#...-.\n.....-...|\n..7#L..|..\n|.........\n..||..-.-.\n.........." |> parse_input |> part1 == 1853455
