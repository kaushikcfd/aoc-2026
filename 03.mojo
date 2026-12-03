from std.python import Python


def main() raises:
    var np = Python.import_module("numpy")
    var forest_str: String
    with open("inputs/03.data", "r") as fp:
        forest_str = String(fp.read())

    var ncol = forest_str.find("\n")
    var nrow = len(forest_str.replace("\n", "").codepoint_slices()) // ncol

    # A 2d array which is True if forest contains a tree at that point.
    var forest = np.empty(Python.tuple(nrow, ncol), np.bool_)
    for i in range(nrow):
        for j in range(ncol):
            forest[i, j] = forest_str[grapheme=(ncol + 1) * i + j] == "#"
        assert forest_str[grapheme=(ncol + 1) * i + ncol] == "\n"

    # {{{ Part 1

    var nsquares_unrotated = 0
    for i in range(nrow):
        var trees_in_irow = [Int(py=k) for k in np.where(forest[i])[0]]
        for idx1_itree, i_tree in enumerate(trees_in_irow):
            for j_tree in trees_in_irow[idx1_itree + 1 :]:
                var bottom_row = i + j_tree - i_tree
                if i + (j_tree - i_tree) < nrow:
                    if (
                        forest[bottom_row, i_tree]
                        and forest[bottom_row, j_tree]
                    ):
                        nsquares_unrotated += 1

    print(
        "[Part 1] Number of Squares (unrotated) = " + String(nsquares_unrotated)
    )

    # }}}

    # {{{

    var nsquares_rotated = 0
    for itree_row in range(nrow):
        var trees_in_irow = [Int(py=k) for k in np.where(forest[itree_row])[0]]
        for itree_col in trees_in_irow:
            for jtree_row in range(itree_row + 1, nrow):
                for jtree_col in [
                    Int(py=k) + itree_col + 1
                    for k in np.where(forest[jtree_row][itree_col + 1 :])[0]
                ]:
                    var row_jump = jtree_row - itree_row
                    var col_jump = jtree_col - itree_col
                    if (
                        jtree_row + col_jump < nrow
                        and jtree_col - row_jump >= 0
                        and itree_row + col_jump < nrow
                        and itree_col - row_jump >= 0
                    ):
                        if (
                            forest[
                                jtree_row + col_jump,
                                jtree_col - row_jump,
                            ]
                            and forest[
                                itree_row + col_jump,
                                itree_col - row_jump,
                            ]
                        ):
                            nsquares_rotated += 1

    print(
        "[Part 2] Number of Squares (rotated) = "
        + String(nsquares_unrotated + nsquares_rotated)
    )

    # }}}
