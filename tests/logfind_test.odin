package tests

import lf "../"
import "core:testing"
import "core:slice"

@(test)
test_word_in_line :: proc(t: ^testing.T) {
	lines := []string{"This is a line"}

	words := []string{"This"}

	is_or := false

	n_lines := lf.lines_contain_cond(lines, words, is_or)
	for nl in n_lines {
		defer delete(nl.w)
	}
	defer delete(n_lines)

	testing.expect_value(t, len(n_lines), 1)
	testing.expect_value(t, n_lines[0].n, 1)
}

@(test)
test_and_cond_in_line :: proc(t: ^testing.T) {
	lines := []string{"This is a line"}

	words := []string{"This", "robot"}

	is_or := false

	n_lines := lf.lines_contain_cond(lines, words, is_or)
	for nl in n_lines {
		defer delete(nl.w)
	}
	defer delete(n_lines)

	testing.expect_value(t, len(n_lines), 0)
}

@(test)
test_word_in_lines :: proc(t: ^testing.T) {
	lines := []string{"This is a line", "This is the second line"}

	words := []string{"This", "second"}

	is_or := false

	n_lines := lf.lines_contain_cond(lines, words, is_or)
	for nl in n_lines {
		defer delete(nl.w)
	}
	defer delete(n_lines)

	testing.expect_value(t, len(n_lines), 1)
	testing.expect_value(t, n_lines[0].n, 2)
}

@(test)
test_word_in_lines_or :: proc(t: ^testing.T) {
	lines := []string{"This is a line", "This is the second line"}

	words := []string{"This", "second"}

	is_or := true

	n_lines := lf.lines_contain_cond(lines, words, is_or)
	for nl in n_lines {
		defer delete(nl.w)
	}
	defer delete(n_lines)

	testing.expect_value(t, len(n_lines), 2)
	testing.expect_value(t, n_lines[0].n, 1)
	testing.expect_value(t, n_lines[1].n, 2)
}
