def match_instruction_starting_at(
    ref barcode: List[Codepoint],
    barcode_start: Int,
    ref instruction: List[Codepoint],
    instruction_start: Int,
) -> Bool:
    if barcode_start == len(barcode):
        return True
    var l_instruction = len(instruction)
    assert 0 <= instruction_start < l_instruction
    if instruction[instruction_start] == Codepoint.ord("?"):
        var new_instruction = [
            c if i != instruction_start else barcode[barcode_start]
            for i, c in enumerate(instruction)
        ]
        return match_instruction_starting_at(
            barcode,
            barcode_start + 1,
            new_instruction,
            (instruction_start + 1) % l_instruction,
        )
    return (
        barcode[barcode_start] == Codepoint.ord("?")
        or instruction[instruction_start] == barcode[barcode_start]
    ) and match_instruction_starting_at(
        barcode,
        barcode_start + 1,
        instruction,
        (instruction_start + 1) % l_instruction,
    )


def get_min_instruction_length(ref barcode_str: String) -> Int:
    var barcode = List(barcode_str.codepoints())
    var len_barcode = len(barcode)
    for i in range(1, len_barcode):
        # print("Trying instruction of length", i, "of", len_barcode)
        var instruction = [Codepoint.ord("?") for _ in range(i)]
        if match_instruction_starting_at(
            barcode, 0, instruction, 0
        ):
            return i

    return len_barcode


def main() raises:
    var lines: List[String]
    var barcode: String
    with open("inputs/04.data", "r") as fp:
        barcode = String(fp.read().strip())

    # {{{ Part 1

    lines = [String(l) for l in barcode.split("\n")]

    var total_sum = 0
    for line in lines:
        total_sum += get_min_instruction_length(line)
    print("[Part 1] Instruction length =", total_sum)

    # }}}

    # {{{ Part 2

    barcode = barcode.replace("\n", "")
    print("[Part 2] Instruction length =", get_min_instruction_length(barcode))

    # }}}
