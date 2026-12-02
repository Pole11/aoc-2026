ORDER = "roygbv"


def distance(src, dst):
    # Steps forward from src to the next dst; same color means a full lap (6)
    d = (ORDER.index(dst) - ORDER.index(src)) % 6
    return d if d != 0 else 6


def travel(program, start="r"):
    total = 0
    pos = start
    for c in program:
        total += distance(pos, c)
        pos = c
    return total


if __name__ == "__main__":
    # Examples from the puzzle text
    assert travel("obbvb") == 16
    assert travel("roygbv") == 11
    assert travel("vbgyor") == 30
    assert travel("vvvvvv") == 35

    with open("input.txt") as f:
        program = f.read().strip()

    print(travel(program))
