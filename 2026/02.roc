## Track
## [roygbv]repeats infinite
##
##
##

pattern : Str
pattern = "roygbv"

size = 6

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

main! = |_args| {
	output = calculate_distance!("gorbbogrvgvbgbroobvrrbrvgobboborobbgrbbgrooobovbbgobrbrobrrbrboooorvrrborogvgrbobbovgboogorbbobbvobvrbgvroogvrogbgrvggrbvrovrbgbovorbgovbvobvbrbgogrovbobobgobgovgvovvvgvvvrrrbbggbgvooovvbgroggoboobvvbgbboorobvbvobgbbbbvrbobgbvrrbbrrvvboobvrbgvbobovobgovvgbvgvovbggvvovrggbrrborggrbrrorvogbrobrggoorogvgbrvbobogggoborrggrgbvobbogobgvovbvvvobvorvgobrbogorovbgvvbbobbgrrogrogbrrggoorovbbboobvvoorvggbbogovbbovgbrovgobvgrrrovgogggbobbooovvbbbrgogobggoovgrbbvgvbogrggogbrvogvbgbbrvvvvbboorboorrbbgorbgorrorrvgoobbbvbooooggvborgbgggbgorogbvbgogvvbobvbbbbogogvvovgvrbggbggrovooooobvbbgboobobvbvgrogovbbvbvrbgovoorbogorbrobggrggooovbbbrogbvgoboorgvbrogoogrgrgoovorororbvorvvrggbbvbrgvboovovrborggrbvbbgboooogvbborrrbvvrvrrrogvborobvrboorrrgbogooogorbrbbgrvgvbbvrvbbgovggrogbvbbbgvgroogoovbbbvvoorvvorroobobvoogbrorrobovgobbgbovbroovvggvroggovbbbvvbbovogogbgoogrgbvbrrogvvororvrbgoovbrrgobvoobvgoogrvborbgbbgrorbgvoorgoboobgvvvvgvbbbovobroorvgbbbbovgbvbvgrgbvbovbrbgbbrvvrgrgooooorbbobgorvgoogvgrrovvrbobrbbvrgbrvrvrvgboobvrrbgbvggggoovbbbbrovvbgbroboboborggbrgbgobrogboorrrbbvgvboorr")

	echo!("Output: ${output.to_str()}")
	Ok({})
}

expect 11 == calculate_distance!("roygbv")
# expect 30 == calculate_distance!("vbgyor")
# expect 35 == calculate_distance!("vvvvvv")
