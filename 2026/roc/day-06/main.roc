import "../../inputs/day-06.txt" as puzzle_input : Str

main! = |_args| {
	lights = parse_input(puzzle_input)
	echo!("Part 1: ${part1(lights).to_str()}\n")
	Ok({})
}

Lighting_System : Dict(U64, Set(U64))

connect_light_to_neighbors : Lighting_System, U64, List(U64) -> Lighting_System
connect_light_to_neighbors = |system, id, neighbor_ids| {
	updated_system = system.update(id, |s| Ok(s.ok_or(Set.empty()).union(Set.from_list(neighbor_ids))))

	neighbor_ids.fold(updated_system, |sys, neighbor_id| sys.update(neighbor_id, |s| Ok(s.ok_or(Set.empty()).union(Set.single(id)))))
}

parse_input : Str -> Lighting_System
parse_input = |input| {
	input.trim().split_on("\n")
		.fold_try(
			Dict.empty(),
			|system, string| match string {
				"${light}-${connections}" => Ok(connect_light_to_neighbors(system, U64.from_str(light)?, connections.split_on(",").map_try(|id| U64.from_str(id))?))
				_ => Err(Invalid_Rule)
			},
		) ?? crash "invalid input"
}

remove_light : Lighting_System, U64 -> Lighting_System
remove_light = |system, id| {
	remaining_lights = system.remove(id)
	remaining_lights.fold(remaining_lights, |sys, other_light_id, neighbors| sys.insert(other_light_id, neighbors.remove(id)))
}

prune_to_middle_light : Lighting_System -> Lighting_System
prune_to_middle_light = |lights| if lights.len() <= 1 {
	lights
} else {
	lights.keep_if(|(_, neighbors)| neighbors.len() <= 3).fold(lights, |s, light, _| remove_light(s, light)) |> prune_to_middle_light
}

part1 : Lighting_System -> U64
part1 = |lights| (lights |> prune_to_middle_light).keys().first() ?? crash "invalid state"

expect "7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3" |> parse_input |> part1 == 6
