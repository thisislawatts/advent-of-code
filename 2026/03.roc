# You must find the number of possible squares in each grid
# Examples:
#
# One square
# #...#
# .....
# .....
# .....
# #...#
#
# Two squares
# #...#
# .....
# ..#.#
# .....
# #.#.#
#
# Observations
# A single # can appear in multiple squares
#
# Rough ideas
# 1. Build a grid
# 2. iterate top left -> bottom right
# 3. If tree found.
# 4. Iterate over each possible square
# 5. If match found increment count

import "inputs/03.example.txt" as input_example_03 : Str
import "inputs/03.txt" as input_03 : Str

main! = |_args| {
	echo!("Day 3\n")
	echo!(count_squares(parse_grid(input_03)).to_str())
	Ok({})
}

parse_grid = |input|
	input
		|> Str.trim
		|> Str.split_on("\n")
		|> List.drop_if(|line| line == "")
		|> List.map(|line| Str.to_utf8(Str.trim(line)))

count_squares : List(List(U8)) -> U64
count_squares = |grid| {
	List.fold_with_index(
		grid,
		0,
		|total, row, r| {
			per_row = List.fold_with_index(
				row,
				0,
				|row_total, _byte, c| {
					if byte_is_tree(row, c) {
						row_total + squares_from(grid, r, c, max_side(grid, r, c), 1)
					} else {
						row_total
					}
				},
			)
			total + per_row
		},
	)
}

# Squares with top-left corner (r, c), for each side length s up to max_s.
squares_from : List(List(U8)), U64, U64, U64, U64 -> U64
squares_from = |grid, r, c, max_s, s| {
	if s > max_s {
		0
	} else {
		top_right = is_tree(grid, r, c + s)
		bottom_left = is_tree(grid, r + s, c)
		bottom_right = is_tree(grid, r + s, c + s)
		if top_right and bottom_left and bottom_right {
			1 + squares_from(grid, r, c, max_s, s + 1)
		} else {
			squares_from(grid, r, c, max_s, s + 1)
		}
	}
}

max_side : List(List(U8)), U64, U64 -> U64
max_side = |grid, r, c| {
	rows = List.len(grid)
	cols = width(grid)
	row_room = rows - 1 - r
	col_room = cols - 1 - c
	if row_room < col_room {
		row_room
	} else {
		col_room
	}
}

is_tree : List(List(U8)), U64, U64 -> Bool
is_tree = |grid, r, c| {
	match List.get(grid, r) {
		Ok(row) => byte_is_tree(row, c)
		Err(_) => False
	}
}

byte_is_tree : List(U8), U64 -> Bool
byte_is_tree = |row, c| {
	match List.get(row, c) {
		Ok(byte) => byte == '#'
		Err(_) => False
	}
}

width : List(List(U8)) -> U64
width = |gr| {
	match List.first(gr) {
		Ok(first_row) => List.len(first_row)
		Err(_) => 0
	}
}

expect 30 == count_squares(parse_grid(input_example_03))
