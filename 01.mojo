from std.python import Python


def main() raises:
    var id_to_num_occurence: Dict[Int, Int] = {}

    with open("inputs/01.data", "r") as fp:
        a = fp.read()
        for line in a.split("\n"):
            if not line.strip():
                continue
            id_to_num_occurence.setdefault(Int(line), 0) += 1

    @parameter
    def compare_by_second(e1: Tuple[Int, Int], e2: Tuple[Int, Int]) -> Bool:
        return e1[1] > e2[1]

    var id_to_num_occurence_sorted = List[Tuple[Int, Int]](
        capacity=len(id_to_num_occurence)
    )
    for entry in id_to_num_occurence.items():
        id_to_num_occurence_sorted.append((entry.key, entry.value))

    sort[compare_by_second](id_to_num_occurence_sorted)

    var result_part1: Int = 1
    for k, _ in id_to_num_occurence_sorted[:3]:
        result_part1 *= k

    var result_part2: Int = 1
    for k, _ in id_to_num_occurence_sorted[-1:-4:-1]:
        result_part2 *= k

    print("Result [Part 1] =", String(result_part1) + ".")
    print("Result [Part 2] =", String(result_part2) + ".")
