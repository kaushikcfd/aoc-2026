from std.utils import Variant
from std.python import Python
from std.collections import Set, Deque


@fieldwise_init
struct Append(Copyable, Writable):
    var digits: Int


@fieldwise_init
struct Mult(Copyable, Writable):
    var digits: Int


@fieldwise_init
struct Div(Copyable, Writable):
    var digits: Int


@fieldwise_init
struct Replace(Copyable, Writable):
    var from_: Int
    var to: Int


@fieldwise_init
struct Oct(Copyable, Writable):
    pass


@fieldwise_init
struct Bksp(Copyable, Writable):
    pass


comptime ASTNode = Variant[Append, Mult, Div, Replace, Oct, Bksp]


def apply_op(v: Int, op: ASTNode) raises -> Int:
    if op.isa[Append]():
        if v == 0:
            return op[Append].digits
        else:
            var result_str = String(v) + String(op[Append].digits)
            if result_str.count_codepoints() <= 4:
                return Int(result_str)
            else:
                return v
    if op.isa[Bksp]():
        return v // 10
    if op.isa[Oct]():
        var result = 0
        var acc = v
        var factor = 1
        while acc:
            result += (acc % 8) * factor
            factor *= 10
            acc /= 8
        return result if result < 10_000 else v
    if op.isa[Mult]():
        var result = v * op[Mult].digits
        return result if result < 10_000 else v
    if op.isa[Div]():
        return v // op[Div].digits
    if op.isa[Replace]():
        var result_str = String(v).replace(
            String(op[Replace].from_), String(op[Replace].to)
        )
        if result_str.count_codepoints() <= 4:
            return Int(result_str)
        else:
            return v
    return v


def parse_op(s: String) raises -> ASTNode:
    if s == "oct":
        return Oct()
    if s == "bksp":
        return Bksp()
    if s.is_ascii_digit():
        return Append(Int(s))
    if s[codepoint=0] == "*":
        return Mult(Int(s[codepoint=1:]))
    if s[codepoint=0] == "/":
        return Div(Int(s[codepoint=1:]))

    var arrow_idx = s.find("->")
    if arrow_idx != -1:
        return Replace(
            Int(s[codepoint=:arrow_idx]), Int(s[codepoint = arrow_idx + 2 :])
        )

    raise Error("Unable to parse " + String(s) + ".")


def parse_input(s: String) raises -> List[ASTNode]:
    var result = List[ASTNode]()
    var begin = 0
    while begin < s.count_codepoints():
        if s[codepoint=begin] == "[":
            var end = s.find("]", start=begin)
            if end < begin:
                raise Error("Unable to parse.")
            result.append(parse_op(String(s[codepoint = begin + 1 : end])))
            begin = end + 1
        else:
            raise Error("Unable to parse.")
    return result^


def main() raises:
    var input_str: String
    with open("inputs/05.data", "r") as fp:
        input_str = String(fp.read().strip()).replace(" ", "")

    print("Parsing", input_str)
    var op_list = parse_input(input_str)

    # {{{ Part 1

    var itertools = Python.import_module("itertools")
    var idx_list = Python.list()
    for k in range(len(op_list)):
        idx_list.append(k)
    var possibilities: Set[Int] = {}
    for perm_size in range(4):
        for perm in itertools.product(idx_list, repeat=perm_size):
            var current = 0
            for idx in perm:
                current = apply_op(current, op_list[Int(py=idx)])
            possibilities.add(current)

    var sum = 0
    for possibility in possibilities:
        sum += possibility
    print("[Part 1] Sum of all possibilities =", sum)

    ### }}}

    # {{{ Part 2

    possibilities.clear()
    var queue = Deque[Int]()
    queue.append(0)
    possibilities.add(0)
    while len(queue):
        var top = queue.popleft()
        for op in op_list:
            var op_top = apply_op(top, op)
            if op_top not in possibilities:
                queue.append(op_top)
                possibilities.add(op_top)

    sum = 0
    for possibility in possibilities:
        sum += possibility
    print("[Part 2] Sum of all possibilities =", sum)

    ### }}}
