package main

import pq "core:container/priority_queue"
import "core:fmt"
Freq :: struct {
	freq:  int,
	value: int,
}

@(private = "file")
one :: proc(input: []int) -> string {
	frequency := make(map[int]int)
	defer delete(frequency)

	for i in input {
		if i in frequency {
			frequency[i] += 1
		} else {
			frequency[i] = 1
		}
	}

	freq_queue: pq.Priority_Queue(Freq)
	pq.init(
		&freq_queue,
		proc(a, b: Freq) -> bool {return a.freq < b.freq},
		pq.default_swap_proc(Freq),
		3,
	)
	defer pq.destroy(&freq_queue)
	for val, freq in frequency {
		if pq.len(freq_queue) < 3 {
			pq.push(&freq_queue, Freq{freq, val})
		} else if freq > pq.peek(freq_queue).freq {
			pq.pop(&freq_queue)
			pq.push(&freq_queue, Freq{freq, val})
		}
	}

	result := 1
	for pq.len(freq_queue) > 0 {
		result *= pq.pop(&freq_queue).value
	}
	return fmt.aprintf("%d", result)
}
@(private = "file")
two :: proc(input: []int) -> string {
	frequency := make(map[int]int)
	defer delete(frequency)

	for i in input {
		if i in frequency {
			frequency[i] += 1
		} else {
			frequency[i] = 1
		}
	}

	freq_queue: pq.Priority_Queue(Freq)
	pq.init(
		&freq_queue,
		proc(a, b: Freq) -> bool {return a.freq > b.freq},
		pq.default_swap_proc(Freq),
		3,
	)
	defer pq.destroy(&freq_queue)
	for val, freq in frequency {
		if pq.len(freq_queue) < 3 {
			pq.push(&freq_queue, Freq{freq, val})
		} else if freq < pq.peek(freq_queue).freq {
			pq.pop(&freq_queue)
			pq.push(&freq_queue, Freq{freq, val})
		}
	}

	result := 1
	for pq.len(freq_queue) > 0 {
		result *= pq.pop(&freq_queue).value
	}
	return fmt.aprintf("%d", result)
}

One :: proc(input: []int, p1: bool) -> string {
	return one(input) if p1 else two(input)
}
