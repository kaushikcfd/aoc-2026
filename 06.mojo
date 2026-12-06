def get_indices_with_max_value(ref values: List[Int]) -> List[Int]:
    var max_val = values[0]
    var entries_with_max_val = List[Int]()
    for i, val in enumerate(values):
        if val > max_val:
            max_val = val
            entries_with_max_val = [i]
        elif val == max_val:
            entries_with_max_val.append(i)

    return entries_with_max_val^


def main() raises:
    var grid_spec: String
    with open("inputs/06.data", "r") as fp:
        grid_spec = String(fp.read().strip())

    # {{{ Part 1

    var neighbors = Dict[Int, List[Int]]()
    var serial = 0
    var id_to_serial = Dict[Int, Int]()
    var serial_to_id = Dict[Int, Int]()
    for row in grid_spec.split("\n"):
        var dash_idx = row.find("-")
        var from_ = Int(row[codepoint=:dash_idx])
        var from_serial: Int
        if from_ in id_to_serial:
            from_serial = id_to_serial[from_]
        else:
            from_serial = serial
            id_to_serial[from_] = serial
            serial_to_id[serial] = from_
            serial += 1
        for to_str in row[codepoint = dash_idx + 1 :].split(","):
            var to = Int(to_str)

            var to_serial: Int
            if to in id_to_serial:
                to_serial = id_to_serial[to]
            else:
                to_serial = serial
                id_to_serial[to] = serial
                serial_to_id[serial] = to
                serial += 1

            neighbors.setdefault(from_serial, List[Int]()).append(to_serial)
            neighbors.setdefault(to_serial, List[Int]()).append(from_serial)

    var x = List[Int](length=len(neighbors), fill=1)
    var arg_maxs = List[Int](range(len(neighbors)))
    while len(arg_maxs) != 1:
        var new_x = List[Int](length=len(neighbors), fill=0)
        for ref entry in neighbors.items():
            var from_ = entry.key
            ref tos = entry.value
            var acc = 0
            for to in tos:
                acc += x[to]
            new_x[from_] = acc
        arg_maxs = get_indices_with_max_value(new_x)
        x = new_x^

    print("[Part 1] Center element", serial_to_id[arg_maxs[0]])

    # }}}
