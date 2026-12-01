import "inputs/01.example.txt" as inputs : Str
# import "inputs/01.txt" as inputs : Str

main! = |_args| {
	echo!("Hello world")
	# Types in Roc are always capitalised
	numbers : List(U64)
	numbers =
		inputs
			|> Str.split_on("\n")
			|> List.drop_if(|line| line == "")
			|> List.keep_oks(|line| U64.from_str(line))

	counts =
		List.fold(
			numbers,
			Dict.empty(),
			|acc, n|
				Dict.update(
					acc,
					n,
					|current|
						match current {
							Err(Missing) => Ok(1)
							Ok(count) => Ok(count + 1)
						},
				),
		)

	top : List((U64, Dec))
	top = counts
		|> Dict.to_list
		|> List.sort_by(|(_, count)| count)
		|> List.take_first(3)

	top.for_each!(|(num, count)|
		echo!("${Str.inspect(num)} appeared ${Str.inspect(count)}\n"))

	echo!("Transformed\n")
	echo!("${top.fold(1, |acc, (n, _occurence_count)| acc * n).to_str()}")
	Ok({})
}
