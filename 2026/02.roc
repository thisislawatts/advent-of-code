## The track
## [roygbv] repeating infinitely
##
## Count the number of occurences of each character in the program.
## Generate a string using this count in the order
## roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv
## ^ initial robot position
##
## roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv
##  ^ robot travels distance 1 to next orange waypoint
##
## roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv
##     ^ robot travels distance 3 to next blue waypoint

pattern : Str
pattern = "roygbv"

size = pattern.count_utf8_bytes()

## ASCII byte of a colour -> its index in `pattern` (r=0 o=1 y=2 g=3 b=4 v=5)
index_of : U8 -> U64
index_of = |b|
	match b {
		'r' => 0
		'o' => 1
		'y' => 2
		'g' => 3
		'b' => 4
		'v' => 5
		_ => crash "not a track colour: ${Str.from_utf8_lossy([b])}"
	}

## Forward steps from `cur` to `next`, wrapping; same colour costs a full lap.
step : U64, U64 -> U64
step = |cur, next| ((next + size - cur - 1) % size) + 1

calculate_distance! : Str -> U64
calculate_distance! = |program| {
	final = List.fold(
		Str.to_utf8(program).map(index_of),
		{ cur: 0, total: 0 },
		|state, next| { cur: next, total: state.total + step(state.cur, next) },
	)
	final.total
}

## Single pass over the program's bytes; off-track bytes are ignored.
tally : Counts, U8 -> Counts
tally = |c, byte|
	match byte {
		'r' => { ..c, r: c.r + 1 }
		'o' => { ..c, o: c.o + 1 }
		'y' => { ..c, y: c.y + 1 }
		'g' => { ..c, g: c.g + 1 }
		'b' => { ..c, b: c.b + 1 }
		'v' => { ..c, v: c.v + 1 }
		_ => c
	}

Counts : { r : U64, o : U64, y : U64, g : U64, b : U64, v : U64 }

empty : Counts
empty = { r: 0, o: 0, y: 0, g: 0, b: 0, v: 0 }

counts : Str -> Counts
counts = |program| List.fold(Str.to_utf8(program), empty, tally)

optimise_program : Str -> Str
optimise_program = |program| {
	c = counts(program)
	Str.join_with(List.map2(["r", "v", "b", "g", "y", "o"], [c.r, c.v, c.b, c.g, c.y, c.o], Str.repeat), "")
}

main! = |_args| {
	program = "gorbbogrvgvbgbroobvrrbrvgobboborobbgrbbgrooobovbbgobrbrobrrbrboooorvrrborogvgrbobbovgboogorbbobbvobvrbgvroogvrogbgrvggrbvrovrbgbovorbgovbvobvbrbgogrovbobobgobgovgvovvvgvvvrrrbbggbgvooovvbgroggoboobvvbgbboorobvbvobgbbbbvrbobgbvrrbbrrvvboobvrbgvbobovobgovvgbvgvovbggvvovrggbrrborggrbrrorvogbrobrggoorogvgbrvbobogggoborrggrgbvobbogobgvovbvvvobvorvgobrbogorovbgvvbbobbgrrogrogbrrggoorovbbboobvvoorvggbbogovbbovgbrovgobvgrrrovgogggbobbooovvbbbrgogobggoovgrbbvgvbogrggogbrvogvbgbbrvvvvbboorboorrbbgorbgorrorrvgoobbbvbooooggvborgbgggbgorogbvbgogvvbobvbbbbogogvvovgvrbggbggrovooooobvbbgboobobvbvgrogovbbvbvrbgovoorbogorbrobggrggooovbbbrogbvgoboorgvbrogoogrgrgoovorororbvorvvrggbbvbrgvboovovrborggrbvbbgboooogvbborrrbvvrvrrrogvborobvrboorrrgbogooogorbrbbgrvgvbbvrvbbgovggrogbvbbbgvgroogoovbbbvvoorvvorroobobvoogbrorrobovgobbgbovbroovvggvroggovbbbvvbbovogogbgoogrgbvbrrogvvororvrbgoovbrrgobvoobvgoogrvborbgbbgrorbgvoorgoboobgvvvvgvbbbovobroorvgbbbbovgbvbvgrgbvbovbrbgbbrvvrgrgooooorbbobgorvgoogvgrrovvrbobrbbvrgbrvrvrvgboobvrrbgbvggggoovbbbbrovvbgbroboboborggbrgbgobrogboorrrbbvgvboorr"
	echo!("Output part 1: ${calculate_distance!(program).to_str()}\n")
	echo!("Output part 2, optimisation: ${optimise_program(program)}\n")
	echo!("Output part 2, distance: ${calculate_distance!(optimise_program(program)).to_str()}\n")
	Ok({})
}

expect 11 == calculate_distance!("roygbv")
expect 30 == calculate_distance!("vbgyor")
expect 35 == calculate_distance!("vvvvvv")
