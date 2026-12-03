from std.python import Python


def part1() raises:
    var waypoints: String = "roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv"
    var bisect = Python.import_module("bisect")
    var color_to_pos = {String(k): Python.list() for k in "roygbv"}
    for i, color in enumerate(waypoints.codepoint_slices()):
        color_to_pos[String(color)].append(i)

    var program: String

    with open("inputs/02.data", "r") as fp:
        program = String(fp.read().strip())

    # {{{ Part 1

    var total_dist = 0
    var current_pos = 0
    for next_waypoint in program.codepoint_slices():
        var color = String(next_waypoint)
        var idx = Int(py=bisect.bisect_right(color_to_pos[color], current_pos))
        if idx == len(color_to_pos[color]):
            idx = 0
        var new_pos = Int(py=color_to_pos[color][idx])
        if new_pos > current_pos:
            total_dist += new_pos - current_pos
        else:
            total_dist += len(waypoints.codepoints()) + new_pos - current_pos
        current_pos = new_pos

    print("[Part 1] Total distance = " + String(total_dist))

    # }}}

    # {{{ Part 2

    var color_to_budget: Dict[String, Int] = {
        String(k): 0 for k in "roygbv"
    }
    for color in program.codepoint_slices():
        color_to_budget[String(color)] += 1

    total_dist = 0
    current_pos = 0
    var len_program = len(program.codepoint_slices())
    for _ in range(len_program):
        var max_jump = 0
        var maximizing_new_pos = 0
        var maximizing_color = String()
        for color_slice in "roygbv":
            var color = String(color_slice)
            if color_to_budget[color] > 0:
                var idx = Int(
                    py=bisect.bisect_right(color_to_pos[color], current_pos)
                )
                if idx == len(color_to_pos[color]):
                    idx = 0
                var new_pos = Int(py=color_to_pos[color][idx])
                var jump: Int
                if new_pos > current_pos:
                    jump = new_pos - current_pos
                else:
                    jump = len(waypoints.codepoints()) + new_pos - current_pos
                if jump > max_jump:
                    maximizing_color = color
                    maximizing_new_pos = new_pos
                    max_jump = jump

        color_to_budget[maximizing_color] -= 1
        current_pos = maximizing_new_pos
        total_dist += max_jump

    print("[Part 2] Rearranged distance = " + String(total_dist))

    # }}}


def main() raises:
    part1()
