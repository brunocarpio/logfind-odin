# logfind — LCTHW in Odin

An Odin implementation of the `logfind` tool from
[Learn C The Hard Way, Exercise 26](https://learncodethehardway.com/courses/learn-c-the-hard-way/1-learn-c-the-hard-way/).

Searches the log files listed in `~/.logfind` for the given words.
By default all words must match (AND condition). With `-o` any word matching is enough (OR condition).

## Build

```sh
odin build .
```

## Usage

### AND: print filename, line number and line containing ALL words
```sh
./logfind pattern line

Output:
main.odin: 79: 	patterns, _ := get_file_lines(".logfind")
```


### OR: print filename, line number and line containing ANY word
```sh
./logfind -o pattern line

Output:
main.odin: 9: 	n: int, // line number
main.odin: 13: get_file_lines :: proc(
main.odin: 26: 	return strings.split_lines(string(data)), nil
main.odin: 29: lines_contain_cond :: proc(
main.odin: 30: 	lines: []string,
main.odin: 36: 	outer: for line, i in lines {
main.odin: 41: 				c = c && strings.contains(line, w)
main.odin: 46: 				c = c || strings.contains(line, w)
main.odin: 59: 			s = line,
main.odin: 79: 	patterns, _ := get_file_lines(".logfind")
main.odin: 81: 	for pattern in patterns {
main.odin: 82: 		matches, _ := os.glob(pattern)
main.odin: 87: 				lines, _ := get_file_lines(match)
main.odin: 89: 				n_lines := lines_contain_cond(lines, opt.overflow, !opt.is_or)
main.odin: 91: 				for nl in n_lines {
```
