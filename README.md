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
![Screenshot of AND functionality](assets/search_results_and.png)


### OR: print filename, line number and line containing ANY word
![Screenshot of OR functionality](assets/search_results_or.png)
