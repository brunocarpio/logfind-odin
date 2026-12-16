package logfind

import "core:flags"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"
import "core:terminal/ansi"

HL_COLOR :: ansi.BOLD + ";" + ansi.FG_COLOR_24_BIT + ";255;51;51"

N_Line :: struct {
	n: int, // line number
	s: string, // line string
}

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

filter_matching_lines :: proc(
	b: []u8,
	patterns: []string,
	is_or: bool,
	allocator := context.allocator,
) -> (
	nlines: []N_Line,
) {
	tmp_array := make([dynamic]N_Line, allocator)

	sb := strings.builder_make(0, len(b), allocator)
	strings.write_bytes(&sb, b)

	lines := strings.split_lines(fmt.sbprint(&sb), allocator)

	for line, i in lines {
		count: int
		for p in patterns {
			if strings.contains(line, p) {
				count += 1
			}
		}
		ok := false

		if is_or && count > 0 {
			ok = true
		}
		if !is_or && count == len(patterns) {
			ok = true
		}
		if ok {
			append(&tmp_array, N_Line{n = i + 1, s = line})
		}
	}

	nlines = slice.clone(tmp_array[:], allocator)
	return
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

print_results :: proc(
	m: map[string][]N_Line,
	patterns: []string,
	is_tty: bool,
	allocator := context.allocator,
) {
	i: int

	for filename, nlines in m {
		if is_tty {
			fmt.println(ansi.color(filename, ansi.FG_MAGENTA, allocator))

			for nl in nlines {
				sb := strings.builder_make(0, len(nl.s), allocator)

				strings.write_string(&sb, nl.s)

				for w in patterns {
					strings.builder_replace_all(&sb, w, ansi.color(w, HL_COLOR))
				}

				fmt.printfln("%s:%s", ansi.color(nl.n, ansi.FG_GREEN, allocator), fmt.sbprint(&sb))
			}
			if len(m) > 2 && i < len(m) - 1 {
				fmt.println()
			}
		} else {
			for nl in nlines {
				fmt.printfln("%s:%s", filename, nl.s)
			}
		}
		i += 1
	}
}

get_filename_nlines :: proc(
	filenames: []string,
	words: []string,
	is_or: bool,
	allocator := context.allocator,
) -> (
	m: map[string][]N_Line,
	err: os.Error,
) {
	for f in filenames {
		b := get_entire_file(f, allocator) or_return

		nlines := filter_matching_lines(b, words, is_or, allocator)

		if len(nlines) > 0 {
			m[f] = nlines
		}
	}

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
	filename_nlines: map[string][]N_Line
	err: os.Error

	filenames, err = get_file_names(opt.overflow[:])
	if err != nil {
		fmt.eprintln("error reading parsing files:", err)
		os.exit(1)
	}
	defer delete(filenames)

	filename_nlines, err = get_filename_nlines(filenames, opt.pattern[:], opt.is_or)
	if err != nil {
		fmt.eprintln("error matching lines:", err)
		os.exit(1)
	}
	defer delete(filename_nlines)

	print_results(filename_nlines, opt.pattern[:], is_tty)
}
