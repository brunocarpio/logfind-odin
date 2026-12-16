package logfind

import "core:flags"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"
import "core:terminal/ansi"
import "core:bytes"

HL_COLOR :: ansi.BOLD + ";" + ansi.FG_COLOR_24_BIT + ";255;51;51"

get_entire_file :: proc(
	filename: string,
	allocator := context.allocator,
) -> (
	b: []u8,
	err: os.Error,
) {
	b = os.read_entire_file(filename, allocator) or_return
	return
}

process_file :: proc(
	filename: string,
	file_bytes: []u8,
	patterns: []string,
	is_or: bool,
	is_tty: bool,
	allocator := context.allocator,
) {
	newline_b: []u8 = {10} // new_line byte

	start: int

	total_lines := bytes.count(file_bytes, newline_b)

	pattern_bytes := make([dynamic][]u8, 0, len(patterns), allocator)
	for p in patterns {
		pattern_b := transmute([]u8)(p)
		append(&pattern_bytes, pattern_b)
	}

	if is_tty {
		fmt.println(ansi.color(filename, ansi.FG_MAGENTA, allocator))
	}

	sb := strings.builder_make(allocator)

	for line_number := 0; line_number < total_lines; line_number += 1 {
		idx := bytes.index(file_bytes[start:], newline_b)

		line_bytes := file_bytes[start:start + idx]

		start += idx + 1

		if len(line_bytes) == 0 {
			continue
		}

		count: int

		for p in pattern_bytes {
			if !bytes.contains(line_bytes, p) {
				continue
			}

			count += 1
		}

		ok := false

		if is_or && count > 0 {
			ok = true
		}

		if !is_or && count == len(patterns) {
			ok = true
		}

		if ok {
			if is_tty {
				strings.builder_reset(&sb)
				strings.write_bytes(&sb, line_bytes)

				for pattern in patterns {
					strings.builder_replace_all(&sb, pattern, ansi.color(pattern, HL_COLOR))
				}

				fmt.printfln(
					"%s:%s",
					ansi.color(line_number + 1, ansi.FG_GREEN, allocator),
					fmt.sbprint(&sb),
				)
			} else {
				fmt.printfln("%s:%s", filename, line_bytes)
			}
		}
	}
}

expand_patterns :: proc(
	patterns: []string,
	allocator := context.allocator,
) -> (
	file_matches: []string,
	err: os.Error,
) {
	tmp_array := make([dynamic]string, allocator)

	for p in patterns {
		if len(p) == 0 {
			continue
		}

		matches := os.glob(p, allocator) or_return

		for m in matches {
			trimmed := strings.trim_space(m)
			if len(trimmed) > 0 {
				append(&tmp_array, trimmed)
			}
		}
	}

	file_matches = slice.clone(tmp_array[:], allocator)

	return
}

get_file_names :: proc(
	file_arg: []string,
	allocator := context.allocator,
) -> (
	filenames: []string,
	err: os.Error,
) {
	if len(file_arg) > 0 {
		// filenames = expand_patterns(file_arg) or_return // TODO: enhance glob performance
		return slice.clone(file_arg)
	} else {
		log_file_b := get_entire_file(".logfind", allocator) or_return

		sb := strings.builder_make(0, len(log_file_b), allocator)
		strings.write_bytes(&sb, log_file_b)

		patterns := strings.split_lines(fmt.sbprint(&sb), allocator)

		filenames = expand_patterns(patterns, allocator) or_return
	}
	return
}

main :: proc() {
	Options :: struct {
		is_or:    bool `args:"short=o" usage:"Match any of word instead of all words"`,
		pattern:  [dynamic]string `args:"short=e" usage:"Pattern to search for"`,
		overflow: [dynamic]string `args:"short=f" usage:"Search for words in each FILE if empty it will read .logfind"`,
	}
	opt: Options

	flags.parse_or_exit(&opt, os.args, .Unix)

	defer delete(opt.pattern)
	defer delete(opt.overflow)

	is_tty := os.is_tty(os.stdout)

	filenames: []string
	err: os.Error

	filenames, err = get_file_names(opt.overflow[:])
	if err != nil {
		fmt.eprintln("error reading parsing files:", err)
		os.exit(1)
	}

	for filename in filenames {
		file_bytes, err := get_entire_file(filename, context.allocator)
		if err != nil {
			fmt.eprintfln("error reading %s: %v", filename, err)
			os.exit(1)
		}

		process_file(filename, file_bytes, opt.pattern[:], opt.is_or, is_tty)
	}
}
