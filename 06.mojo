from std.collections import Deque, Set


def get_indices_with_min_value(ref values: List[Int]) -> List[Int]:
    var min_val = values[0]
    var entries_with_min_val = List[Int]()
    for i, val in enumerate(values):
        if val < min_val:
            min_val = val
            entries_with_min_val = [i]
        elif val == min_val:
            entries_with_min_val.append(i)

    return entries_with_min_val^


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


def get_the_next_plane(
    ref current: Set[Int], ref neighbors: Dict[Int, List[Int]]
) raises -> Set[Int]:
    return {nbr for node in current for nbr in neighbors[node]} - current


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

    var r = List[Int](length=len(neighbors), fill=1)
    var arg_maxs = List[Int](range(len(neighbors)))
    while len(arg_maxs) != 1:
        var new_r = List[Int](length=len(neighbors), fill=0)
        for ref entry in neighbors.items():
            var from_ = entry.key
            ref tos = entry.value
            var acc = 0
            for to in tos:
                acc += r[to]
            new_r[from_] = acc
        arg_maxs = get_indices_with_max_value(new_r)
        r = new_r^

    print("[Part 1] Center element", serial_to_id[arg_maxs[0]])

    # }}}

    # {{{ Part 2

    var arg_mins = get_indices_with_min_value(r)
    assert len(arg_mins) == 4

    # pick a random origin.
    var origin = arg_mins[0]

    # pick a random node along x and the another one along y.
    assert len(neighbors[origin]) == 2
    var x1y0 = neighbors[origin][0]
    var x0y1 = neighbors[origin][1]

    print("origin =", serial_to_id[origin])
    print("x1y0 =", serial_to_id[x1y0])
    print("x0y1 =", serial_to_id[x0y1])

    var coords_x = List[Int](length=len(neighbors), fill=-1)
    var coords_y = List[Int](length=len(neighbors), fill=-1)

    coords_x[origin] = 0
    coords_y[origin] = 0

    # {{{ finding the y=0 plane.

    var y0_plane = {origin, x1y0}
    var queue = Deque[Int]()
    queue.append(x1y0)

    while queue:
        var left = queue.popleft()
        if r[left] < r[x1y0]:
            # this is a corner piece, let's not add it's neighors
            continue
        for neighbor in neighbors[left]:
            if neighbor not in y0_plane and len(neighbors[neighbor]) < 4:
                y0_plane.add(neighbor)
                queue.append(neighbor)

    # }}}

    # {{{ finding the x=0 plane.

    var x0_plane = {origin, x0y1}
    assert len(queue) == 0
    queue.append(x0y1)

    while queue:
        var left = queue.popleft()
        if r[left] < r[x0y1]:
            # this is a corner piece, let's not add it's neighors
            continue
        for neighbor in neighbors[left]:
            if neighbor not in x0_plane and len(neighbors[neighbor]) < 4:
                x0_plane.add(neighbor)
                queue.append(neighbor)

    # }}}

    print("origin =", serial_to_id[origin])
    print("x = 0 plane =", [serial_to_id[k] for k in x0_plane])
    print("y = 0 plane =", [serial_to_id[k] for k in y0_plane])

    for node in x0_plane:
        coords_x[node] = 0
    for node in y0_plane:
        coords_y[node] = 0

    assert len(x0_plane) == len(y0_plane)
    assert len(x0_plane) * len(y0_plane) == len(neighbors)

    # {{{ Assign xs.

    var current_plane = x0_plane^
    var current_plane_x = 0

    while True:
        var next_plane = {
            node
            for node in get_the_next_plane(current_plane, neighbors)
            if coords_x[node] == -1
        }
        var next_plane_x = current_plane_x + 1
        for node in next_plane:
            coords_x[node] = next_plane_x
        if not next_plane:
            break
        assert len(next_plane) == len(current_plane)
        current_plane = next_plane^
        current_plane_x = next_plane_x

    # }}}

    # {{{ Assign ys.

    current_plane = y0_plane^
    var current_plane_y = 0

    while True:
        var next_plane = {
            node
            for node in get_the_next_plane(current_plane, neighbors)
            if coords_y[node] == -1
        }
        var next_plane_y = current_plane_y + 1
        for node in next_plane:
            coords_y[node] = next_plane_y
        if not next_plane:
            break
        assert len(next_plane) == len(current_plane)
        current_plane = next_plane^
        current_plane_y = next_plane_y

    # }}}

    for k in range(len(neighbors)):
        print(serial_to_id[k], ":", (coords_x[k], coords_y[k]))

    # }}}
