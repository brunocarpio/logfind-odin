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

	expected := []lf.N_Line{lf.N_Line{1, "This is a line"}}

	testing.expect(t, slice.equal(actual, expected), "")
}

@(test)
test_and_cond_in_line :: proc(t: ^testing.T) {
	lines := []string{"This is a line"}

	words := []string{"This", "line"}

	is_or := false

	actual := lf.lines_contain_cond(lines, words, is_or)
	defer delete(actual)

	expected := []lf.N_Line{lf.N_Line{1, "This is a line"}}

	testing.expect(t, slice.equal(actual, expected), "")
}

@(test)
test_word_in_lines :: proc(t: ^testing.T) {
	lines := []string{"This is a line", "This is the second line"}

	words := []string{"This", "second"}

	is_or := false

	actual := lf.lines_contain_cond(lines, words, is_or)
	defer delete(actual)

	expected := []lf.N_Line{lf.N_Line{2, "This is the second line"}}

	testing.expect(t, slice.equal(actual, expected), "")
}

@(test)
test_word_in_lines_or :: proc(t: ^testing.T) {
	lines := []string{"This is a line", "This is the second line"}

	words := []string{"This", "second"}

	is_or := true

	actual := lf.lines_contain_cond(lines, words, is_or)
	defer delete(actual)

	expected := []lf.N_Line{lf.N_Line{1, "This is a line"}, lf.N_Line{2, "This is the second line"}}

	testing.expect(t, slice.equal(actual, expected), "")
}
