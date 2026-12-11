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
main.odin
94: 	patterns, _ := get_file_lines(".logfind")
```


### OR: print filename, line number and line containing ANY word
```sh
./logfind -o pattern line

Output:
main.odin
10: 	n: int, // line number
27: get_file_lines :: proc(
40: 	return strings.split_lines(string(data)), nil
43: lines_contain_cond :: proc(lines: []string, words: []string, is_or: bool) -> []N_Line {
46: 	outer: for line, i in lines {
53: 			ml, w_a = strings.replace(line, w, color(w, ansi.FG_RED), 1)
94: 	patterns, _ := get_file_lines(".logfind")
95: 	defer delete(patterns)
97: 	for pattern in patterns {
98: 		matches, _ := os.glob(pattern)
103: 				lines, _ := get_file_lines(match)
104: 				defer delete(lines)
106: 				n_lines := lines_contain_cond(lines, opt.overflow[:], opt.is_or)
107: 				defer delete(n_lines)
109: 				if len(n_lines) > 0 {
112: 					for nl in n_lines {
```

### Screenshot of search results
![A screenshot of a sample search with logfind](assets/search_results.png)
