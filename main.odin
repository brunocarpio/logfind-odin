package logfind

import "core:flags"
import "core:fmt"
import "core:log"
import "core:os"
import "core:strings"
import "core:terminal/ansi"

HL_COLOR :: ansi.BOLD + ";" + ansi.FG_COLOR_24_BIT + ";255;51;51"

N_Line :: struct {
	n: int, // line number
	s: string, // deallocate TODO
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
	lines: []string,
	err: os.Error,
) {
	data := os.read_entire_file(filename, allocator, loc) or_return
	lines = strings.split_lines(string(data))
	return
}

lines_contain_cond :: proc(lines: []string, words: []string, is_or: bool) -> []N_Line {
	res: [dynamic]N_Line

	outer: for line, i in lines {
		c := !is_or

		words_found: [dynamic]string
		defer delete(words_found)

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

		ml := line
		for w in words_found {
			ml, _ = strings.replace_all(ml, w, color(w, HL_COLOR), context.temp_allocator)
		}

		nl := N_Line {
			n = i + 1,
			s = strings.clone(ml),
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

	context.logger = log.create_console_logger()

	seen_file: map[string]bool

	patterns, err := get_file_lines(".logfind")
	if err != nil {
		log.error("error reading logfind file:", err)
		os.exit(1)
	}
	defer delete(patterns)

	for pattern in patterns {
		matches, err := os.glob(pattern)
		if err != nil {
			log.errorf("error matching pattern %s: %v", pattern, err)
			os.exit(1)
		}

		for &match in matches {
			match = strings.trim_space(match)

			if len(match) > 0 && match not_in seen_file {
				seen_file[match] = true

				lines, err := get_file_lines(match)
				if err != nil {
					log.errorf("error reading file %s: %v", match, err)
					os.exit(1)
				}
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
