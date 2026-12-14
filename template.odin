package main
@(private = "file")
one :: proc(input: []int) -> string {
	return "1"
}
@(private = "file")
two :: proc(input: []int) -> string {
	return "2"
}

Template :: proc(input: []int, p1: bool) -> string {
	return one(input) if p1 else two(input)
}
