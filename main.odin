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
	w: []string, // line words matching
}

get_file_lines :: proc(filename: string) -> (lines: []string, err: os.Error) {
	data := os.read_entire_file(filename, context.temp_allocator) or_return
	lines = strings.split_lines(string(data))
	return
}

expand_patterns :: proc(patterns: []string) -> (file_matches: []string, err: os.Error) {
	tmp_array := make([dynamic]string, context.temp_allocator)

	for p in patterns {
		if len(p) == 0 {
			continue
		}

		matches := os.glob(p, context.temp_allocator) or_return

		for m in matches {
			trimmed := strings.trim_space(m)
			if len(trimmed) > 0 {
				append(&tmp_array, trimmed)
			}
		}
	}

	file_matches = slice.clone(tmp_array[:])

	return
}

lines_contain_cond :: proc(lines: []string, words: []string, is_or: bool) -> []N_Line {
	res := make([dynamic]N_Line, context.temp_allocator)

	outer: for line, i in lines {
		c := !is_or

		words_found := make([dynamic]string, context.temp_allocator)

		for w in words {
			found := strings.contains(line, w)
			if found {
				append(&words_found, w)
			}

			if is_or {
				c = c || found
			} else {
				c = c && found
				if !c {
					continue outer
				}
			}
		}

		if is_or && !c {
			continue outer
		}

		nl := N_Line {
			n = i + 1,
			s = line,
			w = slice.clone(words_found[:]),
		}

		append(&res, nl)
	}

	return slice.clone(res[:])
}

print_results :: proc(file_to_lines: map[string][]N_Line, is_tty: bool) {
	i: int

	for filename, nlines in file_to_lines {
		if is_tty {
			fmt.println(ansi.color(filename, ansi.FG_MAGENTA))
			for nl in nlines {
				sb := strings.builder_make()
				defer strings.builder_destroy(&sb)

				strings.write_string(&sb, nl.s)

				for w in nl.w {
					strings.builder_replace_all(&sb, w, ansi.color(w, HL_COLOR))
				}

				fmt.printfln("%s:%s", ansi.color(nl.n, ansi.FG_GREEN), fmt.sbprint(&sb))
			}
			if len(file_to_lines) > 2 && i < len(file_to_lines) - 1 {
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

map_file_to_lines :: proc(
	filenames: []string,
	words: []string,
	is_or: bool,
) -> (
	file_to_lines: map[string][]N_Line,
	err: os.Error,
) {
	for f in filenames {
		l := get_file_lines(f) or_return
		defer delete(l)

		nlines := lines_contain_cond(l, words, is_or)

		if len(nlines) > 0 {
			file_to_lines[f] = nlines
		}
	}

	return
}

delete_nlines :: proc(nlines: []N_Line) {
	for nl in nlines {
		delete(nl.w)
	}
	delete(nlines)
}

get_file_names :: proc(file_arg: []string) -> (filenames: []string, err: os.Error) {
	if len(file_arg) > 0 {
		// filenames = expand_patterns(file_arg) or_return // TODO: enhance glob performance
		return slice.clone(file_arg)
	} else {
		patterns := get_file_lines(".logfind") or_return
		defer delete(patterns)

		filenames = expand_patterns(patterns) or_return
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
	file_to_lines: map[string][]N_Line
	err: os.Error

	filenames, err = get_file_names(opt.overflow[:])
	if err != nil {
		fmt.eprintln("error reading parsing files:", err)
		os.exit(1)
	}
	defer delete(filenames)

	file_to_lines, err = map_file_to_lines(filenames, opt.pattern[:], opt.is_or)
	if err != nil {
		fmt.eprintln("error matching lines:", err)
		os.exit(1)
	}
	defer delete(file_to_lines)

	print_results(file_to_lines, is_tty)

	for f, nlines in file_to_lines {
		delete_nlines(nlines)
	}
}
