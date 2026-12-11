package logfind

import "core:flags"
import "core:fmt"
import "core:os"
import "core:strings"
import "core:terminal/ansi"

N_Line :: struct {
	n: int, // line number
	s: string,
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

get_file_lines :: proc(
	filename: string,
	allocator := context.allocator,
	loc := #caller_location,
) -> (
	[]string,
	os.Error,
) {
	data, err := os.read_entire_file(filename, allocator, loc)
	if err != nil {
		return nil, err
	}

	return strings.split_lines(string(data)), nil
}

lines_contain_cond :: proc(lines: []string, words: []string, is_or: bool) -> []N_Line {
	res: [dynamic]N_Line

	outer: for line, i in lines {
		c := !is_or

		ml: string
		w_a: bool

		for w in words {
			ml, w_a = strings.replace(line, w, color(w, ansi.FG_RED), 1)

			if is_or {
				c = c || w_a
				if c {
					break
				}
			} else {
				c = c && w_a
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
			s = ml,
		}

		append(&res, nl)
	}

	return res[:]
}

main :: proc() {
	Options :: struct {
		is_or:    bool `args:"name=o"`,
		overflow: [dynamic]string `args:""`,
	}
	opt: Options

	flags.parse_or_exit(&opt, os.args, .Unix)

	seen_file: map[string]bool

	patterns, _ := get_file_lines(".logfind")
	defer delete(patterns)

	for pattern in patterns {
		matches, _ := os.glob(pattern)
		for match in matches {
			if match not_in seen_file {
				seen_file[match] = true

				lines, _ := get_file_lines(match)
				defer delete(lines)

				n_lines := lines_contain_cond(lines, opt.overflow[:], opt.is_or)
				defer delete(n_lines)

				if len(n_lines) > 0 {
					fmt.println(color(match, ansi.FG_MAGENTA))

					for nl in n_lines {
						fmt.printfln("%s: %s", color(nl.n, ansi.FG_GREEN), nl.s)
					}
				}

			}
		}
	}
}
