package tests

import lf "../"
import "core:testing"
import "core:slice"

@(test)
test_pattern_in_line :: proc(t: ^testing.T) {
	txt := "This is a line"
	b := transmute([]u8)(txt)

	patterns := []string{"This"}

	is_or := false

	n_lines := lf.filter_matching_lines(b, patterns, is_or)

	testing.expect_value(t, len(n_lines), 1)
	testing.expect_value(t, n_lines[0].n, 1)
}

@(test)
test_pattern_in_line_and :: proc(t: ^testing.T) {
	txt := "This is a line"
	b := transmute([]u8)(txt)

	patterns := []string{"This", "robot"}

	is_or := false

	n_lines := lf.filter_matching_lines(b, patterns, is_or)

	testing.expect_value(t, len(n_lines), 0)
}

@(test)
test_pattern_in_multiple_lines :: proc(t: ^testing.T) {
	txt := "This is a line\nThis is the second line"
	b := transmute([]u8)(txt)

	patterns := []string{"This", "second"}

	is_or := false

	n_lines := lf.filter_matching_lines(b, patterns, is_or)

	testing.expect_value(t, len(n_lines), 1)
	testing.expect_value(t, n_lines[0].n, 2)
}

@(test)
test_pattern_in_multiple_lines_or :: proc(t: ^testing.T) {
	txt := "This is a line\nThis is the second line"
	b := transmute([]u8)(txt)

	patterns := []string{"This", "second"}

	is_or := true

	n_lines := lf.filter_matching_lines(b, patterns, is_or)

	testing.expect_value(t, len(n_lines), 2)
	testing.expect_value(t, n_lines[0].n, 1)
	testing.expect_value(t, n_lines[1].n, 2)
}
