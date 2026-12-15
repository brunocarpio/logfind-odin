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

color :: proc(text: any, codes: string, allocator := context.temp_allocator) -> string {
	return fmt.aprintf(
		"%s%s%s%v%s%s",
		ansi.CSI,
		codes,
		ansi.SGR,
		text,
		ansi.CSI,
		ansi.RESET + ansi.SGR,
		allocator = allocator,
	)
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

		buf := new(strings.Builder, context.temp_allocator)
		fmt.sbprint(buf, line)

		for w in words_found {
			strings.builder_replace_all(buf, w, color(w, HL_COLOR))
		}

		nl := N_Line {
			n = i + 1,
			s = strings.to_string(buf^),
		}

		append(&res, nl)
	}

	return slice.clone(res[:])
}

main :: proc() {
	Options :: struct {
		is_or:    bool `args:"name=o" usage:"Match any of word instead of all words"`,
		overflow: [dynamic]string `usage:"Words to search for"`,
	}
	opt: Options

	flags.parse_or_exit(&opt, os.args, .Unix)

	defer delete(opt.overflow)

	patterns, file_matches: []string
	err: os.Error

	patterns, err = get_file_lines(".logfind")
	if err != nil {
		fmt.eprintln("error reading logfind file:", err)
		os.exit(1)
	}
	defer delete(patterns)

	file_matches, err = expand_patterns(patterns)
	if err != nil {
		fmt.eprintln("error expanding pattern glob:", err)
		os.exit(1)
	}
	defer delete(file_matches)

	cond_match: int
	for match in file_matches {
		lines, err := get_file_lines(match)
		if err != nil {
			fmt.eprintfln("error reading file %s: %v", match, err)
			os.exit(1)
		}
		defer delete(lines)

		n_lines := lines_contain_cond(lines, opt.overflow[:], opt.is_or)
		defer delete(n_lines)

		if len(n_lines) > 0 {
			if cond_match > 0 {fmt.println("")}
			fmt.println(color(match, ansi.FG_MAGENTA))

			cond_match += 1

			for nl in n_lines {
				fmt.printfln("%s: %s", color(nl.n, ansi.FG_GREEN), nl.s)
				delete(nl.s)
			}
		}
	}
}
