package logfind

import "core:flags"
import "core:fmt"
import "core:os"
import "core:strings"

N_Line :: struct {
	n: int, // line number
	s: string,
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

lines_contain_cond :: proc(lines: []string, words: []string, is_and: bool) -> []N_Line {
	res: [dynamic]N_Line

	outer: for line, i in lines {
		c := is_and

		for w in words {
			if is_and {
				c = c && strings.contains(line, w)
				if !c {
					continue outer
				}
			} else {
				c = c || strings.contains(line, w)
				if c {
					break
				}
			}
		}

		if !is_and && !c {
			continue outer
		}

		nl := N_Line {
			n = i + 1,
			s = line,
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

				n_lines := lines_contain_cond(lines, opt.overflow[:], !opt.is_or)
				defer delete(n_lines)

				for nl in n_lines {
					fmt.printfln("%s: %d: %s", match, nl.n, nl.s)
				}
			}
		}
	}
}
