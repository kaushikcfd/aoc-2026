from std.utils import Variant
from std.collections import Deque, Set


@fieldwise_init
struct IsAt(Copyable, Writable):
    var x: Int
    var y: Int


@fieldwise_init
struct IsFrom(Copyable, Writable):
    var x: Int
    var y: Int
    var src: String


@fieldwise_init
struct IsBetween(Copyable, Writable):
    var a: String
    var b: String


@fieldwise_init
struct IsBetweenInput(Copyable, Writable):
    var result: String
    var y: String


comptime Constraint = Variant[IsAt, IsFrom, IsBetween, IsBetweenInput]


def parse_a_hint(ref s: String) raises -> Tuple[String, Constraint]:
    var is_at_idx = s.find("is at")
    var from_idx = s.find("from")
    var is_between_idx = s.find("is between")
    var first_space_idx = s.find(" ")
    var comma_idx = s.find(",")
    var hint_is_for = String(s[codepoint=:first_space_idx])
    var is_idx = s.find("is")
    var and_idx = s.find("and")

    if is_at_idx != -1:
        var x = Int(s[codepoint = is_at_idx + 6 : comma_idx])
        var y = Int(s[codepoint = comma_idx + 1 :])
        return (hint_is_for, IsAt(x, y))
    if from_idx != -1:
        var x = Int(s[codepoint = is_idx + 3 : comma_idx])
        var y = Int(s[codepoint = comma_idx + 1 : from_idx - 1])
        var src = String(s[codepoint = from_idx + 5 :])
        return (hint_is_for, IsFrom(x, y, src))

    var a = String(s[codepoint = is_between_idx + 11 : and_idx - 1])
    var b = String(s[codepoint = and_idx + 4 :])
    return (hint_is_for, IsBetween(a, b))


def get_inverse_constraints(
    lhs: String, rhs: Constraint
) -> List[Tuple[String, Constraint]]:
    if rhs.isa[IsAt]():
        return []
    if rhs.isa[IsFrom]():
        ref is_from = rhs[IsFrom]
        var inv_is_from = IsFrom(-is_from.x, -is_from.y, lhs.copy())
        var new_lhs = is_from.src.copy()
        return [(new_lhs, Constraint(inv_is_from^))]
    assert rhs.isa[IsBetween]()
    ref is_between = rhs[IsBetween]
    return [
        (
            is_between.a.copy(),
            Constraint(IsBetweenInput(lhs.copy(), is_between.b.copy())),
        ),
        (
            is_between.b.copy(),
            Constraint(IsBetweenInput(lhs.copy(), is_between.a.copy())),
        ),
    ]


def solve(
    ref constraint: Constraint,
    ref solution_vector: Dict[String, Tuple[Int, Int]],
) raises -> Optional[Tuple[Int, Int]]:
    if constraint.isa[IsAt]():
        return (constraint[IsAt].x, constraint[IsAt].y)
    if constraint.isa[IsFrom]():
        if constraint[IsFrom].src in solution_vector:
            var new_x = (
                constraint[IsFrom].x
                + solution_vector[constraint[IsFrom].src][0]
            )
            var new_y = (
                constraint[IsFrom].y
                + solution_vector[constraint[IsFrom].src][1]
            )
            return (new_x, new_y)
        return None
    if constraint.isa[IsBetween]():
        ref is_between = constraint[IsBetween]
        if (
            is_between.a in solution_vector
            and is_between.b in solution_vector
        ):
            var pt_a = solution_vector[is_between.a]
            var pt_b = solution_vector[is_between.b]
            return ((pt_a[0] + pt_b[0]) / 2, (pt_a[1] + pt_b[1]) / 2)
        else:
            return None
    assert constraint.isa[IsBetweenInput]()
    ref is_between_input = constraint[IsBetweenInput]
    if (
        is_between_input.result in solution_vector
        and is_between_input.y in solution_vector
    ):
        var pt_r = solution_vector[is_between_input.result]
        var pt_y = solution_vector[is_between_input.y]
        return (2 * pt_r[0] - pt_y[0], 2 * pt_r[1] - pt_y[1])
    else:
        return None


def main() raises:
    var hints: String
    var constraints = Dict[String, List[Constraint]]()
    var successors = Dict[String, Set[String]]()
    with open("inputs/07.data", "r") as fp:
        hints = String(fp.read().strip())

    for hint in hints.split("\n"):
        var v_x_cnstrnt = parse_a_hint(String(hint))
        ref lhs = v_x_cnstrnt[0]
        ref rhs = v_x_cnstrnt[1]
        constraints.setdefault(lhs.copy(), List[Constraint]()).append(
            rhs.copy()
        )
        for ref inv_constraint in get_inverse_constraints(lhs, rhs):
            ref dep = inv_constraint[0]
            ref dep_constraint = inv_constraint[1]
            successors.setdefault(dep.copy(), Set[String]()).add(lhs.copy())
            constraints.setdefault(dep.copy(), List[Constraint]()).append(
                dep_constraint.copy()
            )
    print(constraints)
    print(successors)

    # {{{ Part 1

    var solutions = Dict[String, Tuple[Int, Int]]()
    var queue = Deque[String]()
    for ref entry in constraints.items():
        for ref cnstrnt in entry.value:
            if cnstrnt.isa[IsAt]():
                queue.append(entry.key.copy())

    while queue:
        var left = queue.popleft()
        for constraint in constraints[left]:
            var potential_solution = solve(constraint, solutions)
            if potential_solution:
                for ref succ in successors.get(left, Set[String]()):
                    queue.append(succ.copy())
                solutions[left^] = potential_solution.value()
                break

    print("[Part 1] SHOVEL is at", solutions["SHOVEL"])

    # }}}

    # {{{ Part 2

    # print("[Part 2] JBH is at", solutions["JBH"], "WMJVQ is at ", solutions["WMJVQ"])

    # }}}
