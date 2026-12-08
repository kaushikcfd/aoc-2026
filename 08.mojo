def obtain_source_in_seed(var at_iter: Int, var pos: Int, ref iter_to_length: List[Int])  raises -> Int:
    while at_iter != 0:
        var dist_from_end = iter_to_length[at_iter] - 1 - pos
        if 0 <= dist_from_end < at_iter:
            pos = at_iter-1+dist_from_end
        at_iter -= 1
    return pos

def obtain_passwd(ref seed: String, start: Int, length: Int) raises -> String:
    var start_index = start - 1
    var needed_iterations = 0
    var current_length = seed.count_codepoints()
    var length_at_iteration = List[Int]()
    length_at_iteration.append(current_length)

    while current_length < start_index + length:
        needed_iterations += 1
        current_length += needed_iterations
        length_at_iteration.append(current_length)

    var passwd = String()
    for i in range(start_index, start_index+length):
        var pos_in_seed = obtain_source_in_seed(needed_iterations, i, length_at_iteration)
        passwd += seed[codepoint=pos_in_seed]

    return passwd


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

    passwd = obtain_passwd(seed, 100000000000000+passwd_start, passwd_length)
    print("[Part 2] Password =", passwd)
