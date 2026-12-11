package tests

import lf "../"
import "core:testing"
import "core:slice"

@(test)
test_word_in_line :: proc(t: ^testing.T) {
	lines := []string{"This is a line"}

	words := []string{"This"}

	is_or := false

	actual := lf.lines_contain_cond(lines, words, is_or)
	defer delete(actual)

	testing.expect_value(t, len(actual), 1)
	testing.expect_value(t, actual[0].n, 1)
}

@(test)
test_and_cond_in_line :: proc(t: ^testing.T) {
	lines := []string{"This is a line"}

	words := []string{"This", "robot"}

	is_or := false

	actual := lf.lines_contain_cond(lines, words, is_or)
	defer delete(actual)

	testing.expect_value(t, len(actual), 0)
}

@(test)
test_word_in_lines :: proc(t: ^testing.T) {
	lines := []string{"This is a line", "This is the second line"}

	words := []string{"This", "second"}

	is_or := false

	actual := lf.lines_contain_cond(lines, words, is_or)
	defer delete(actual)

	testing.expect_value(t, len(actual), 1)
	testing.expect_value(t, actual[0].n, 2)
}

@(test)
test_word_in_lines_or :: proc(t: ^testing.T) {
	lines := []string{"This is a line", "This is the second line"}

	words := []string{"This", "second"}

	is_or := true

	actual := lf.lines_contain_cond(lines, words, is_or)
	defer delete(actual)

	testing.expect_value(t, len(actual), 2)
	testing.expect_value(t, actual[0].n, 1)
	testing.expect_value(t, actual[1].n, 2)
}
