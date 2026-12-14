package main

import "core:fmt"

import "core:encoding/json"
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
	//defer delete(data, context.allocator)

	return strings.split_lines(string(data)), data
}

read_file_as_floats :: proc(filepath: string) -> (nums: []f64, ok: bool) {
	lines, data := read_file_as_strings(filepath)
	nums = make([]f64, len(lines), context.allocator)
	defer if !ok do delete(nums, context.allocator)
	defer delete(data)

	for line, i in lines {
		if len(strings.trim_space(line)) == 0 {
			continue
		}
		fmt.printfln("-%v", line)
		nums[i] = strconv.parse_f64(line) or_return
	}
	return nums, true
}
read_file_as_ints :: proc(filepath: string) -> (nums: []int, ok: bool) {
	lines, data := read_file_as_strings(filepath)
	nums = make([]int, len(lines), context.allocator)
	defer if !ok do delete(nums, context.allocator)
	defer delete(data)

	for line, i in lines {
		if len(strings.trim_space(line)) == 0 {
			continue
		}
		nums[i] = strconv.parse_int(line) or_return
	}
	return nums, true
}

get_file_path :: proc(day: int, stage_one: bool, test: bool) -> string {
	prefix := "test_" if test else ""
	file_stage := "one" if stage_one else "two"
	return fmt.tprintf("./input/%v/%v%v.txt", day, prefix, file_stage)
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

run_day :: proc(
	day: int,
	stage_one: bool = true,
	test: bool = false,
) -> (
	result: string,
	expected: string,
	ok: bool,
) {
	valid: bool
	input_ints, status := read_file_as_ints(get_file_path(day, stage_one, test))
	if !status {
		fmt.eprintln("Failed on day %v \nstage one: %v\ntest: %v", day, stage_one, test)
		return "", "", false
	}
	switch day {
	case 1:
		result = One(input_ints, stage_one)
	}
	answers, ans_ok := read_answers(day)
	if !ans_ok {
		return "", "", false
	}
	switch {
	case stage_one && test:
		expected = answers.one_test
	case !stage_one && test:
		expected = answers.two_test
	case stage_one && !test:
		expected = answers.one
	case !stage_one && !test:
		expected = answers.two
	}
	return result, expected, result == expected
}

MAX_DAY := 1
main :: proc() {
	day_loop: for day in 1 ..= MAX_DAY {
		for i in 0 ..< 4 {
			is_test := i % 2 == 0 // true, false, true, false
			is_part_one := i / 2 == 0 // true, true, false, false
			result, expected, ok := run_day(day, is_part_one, is_test)
			fmt.printfln(
				"day %v test=%v part_one=%v: %v (ok? %v) expected (%v)",
				day,
				is_test,
				is_part_one,
				result,
				ok,
				expected,
			)
			if !ok do break day_loop
		}
	}

}
