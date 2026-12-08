def obtain_passwd(seed: String, start: Int, length: Int) -> String:
    var curr = seed.copy()
    var N = 1
    while curr.count_codepoints() < length + start:
        var rolling_n = String(curr[codepoint = N - 1 : 2 * N - 1])
        for rev_char in rolling_n.codepoint_slices_reversed():
            curr += rev_char
        N += 1

    return String(curr[codepoint = start - 1 : start - 1 + length])


def main() raises:
    var seed: String
    var passwd_start: Int
    var passwd_length: Int

    with open("inputs/08.data", "r") as fp:
        var lines = String(fp.read().strip()).split("\n")
        assert len(lines) == 3
        seed = String(lines[0][codepoint=6:])
        passwd_start = Int(lines[1][codepoint=16:])
        passwd_length = Int(lines[2][codepoint=17:])
    var passwd = obtain_passwd(seed, passwd_start, passwd_length)
    print("[Part 1] Password =", passwd)
