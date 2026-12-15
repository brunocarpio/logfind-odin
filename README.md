# logfind — LCTHW in Odin

An Odin implementation of the `logfind` tool [Learn C The Hard Way](https://learncodethehardway.com/courses/learn-c-the-hard-way/1-learn-c-the-hard-way/).

Searches the log files listed in `~/.logfind` for the given words.
By default all words must match (AND condition). With `-o` any word matching is enough (OR condition).

Unlike the original, which prints only the names of matching files, this version prints each matching line with its filename and line number, and highlights the matched words when stdout is a terminal. Colors are disabled when the output is redirected, like ripgrep.

## Build

```sh
odin build .
```

## Usage

### AND: print filename, line number and line containing ALL words
![Screenshot of AND functionality](assets/search_results_and.png)


### OR: print filename, line number and line containing ANY word
![Screenshot of OR functionality](assets/search_results_or.png)
