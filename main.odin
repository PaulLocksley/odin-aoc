package main

import "core:fmt"

import "core:encoding/json"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"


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
	input_ints, status := read_file_as_ints(get_file_path(day, test))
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
			part_str := "part 1" if is_part_one else "part 2"
			test_str := "Test" if is_test else "Prod"
			colour := GREEN if ok else RED
			fmt.printfln(
				"day %v %v %v: %v %v(ok? %v)%v expected (%v)%v",
				day,
				test_str,
				part_str,
				result,
				colour,
				ok,
				RESET,
				expected,
				RESET,
			)
			if !ok do break day_loop
		}
	}

}
