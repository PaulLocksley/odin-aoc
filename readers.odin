package main

import "core:encoding/json"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"


read_file_as_strings :: proc(filepath: string) -> ([]string, []byte) {
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
		fmt.eprintln("Failed to read the file dummy!")
		return {}, {}
	}

	return strings.split_lines(string(data)), data
}


read_file_as_ints :: proc(filepath: string) -> (nums: []int, ok: bool) {
	lines, data := read_file_as_strings(filepath)
	defer delete(data)

	out := make([dynamic]int, 0, len(lines), context.allocator)
	defer if !ok do delete(out)

	for line in lines {
		trimmed := strings.trim_space(line)
		if len(trimmed) == 0 do continue
		n := strconv.parse_int(trimmed) or_return
		append(&out, n)
	}
	return out[:], true
}

get_file_path :: proc(day: int, test: bool) -> string {
	prefix := "test_" if test else ""
	return fmt.tprintf("./input/%v/%vone.txt", day, prefix)
}

Ans :: struct {
	one:      string,
	two:      string,
	one_test: string,
	two_test: string,
}

read_answers :: proc(day: int) -> (ans: Ans, result: bool) {
	data, err := os.read_entire_file(fmt.tprintf("./input/%v/ans.json", day), context.allocator)
	defer delete(data, context.allocator)

	unmarshal_err := json.unmarshal(data, &ans)
	if unmarshal_err != nil {
		fmt.eprintln("Failed to parse json:", unmarshal_err)
		return ans, false
	}
	return ans, true

}
