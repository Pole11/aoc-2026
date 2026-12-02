from collections import Counter

ORDER = "roygbv"


def distance(src, dst):
    # Steps forward from src to the next dst; same color means a full lap (6)
    d = (ORDER.index(dst) - ORDER.index(src)) % 6
    return d if d != 0 else 6


def travel_rearranged(program, start="r"):
    left = Counter(program)
    total = 0
    pos = start
    order = []
    for _ in range(len(program)):
        # Greedy: pick the remaining color that makes the robot move the farthest
        best = max((c for c in ORDER if left[c] > 0), key=lambda c: distance(pos, c))
        left[best] -= 1
        total += distance(pos, best)
        pos = best
        order.append(best)
    return total, "".join(order)


if __name__ == "__main__":
    for prog, expected in [("rybryb", 32), ("vrvbvg", 33),
                           ("groovyyoyo", 55), ("roygbvroygbvroygbv", 103)]:
        total, order = travel_rearranged(prog)
        print(f"{prog} -> {order} = {total}")
        assert total == expected

    with open("input.txt") as f:
        program = f.read().strip()

    total, order = travel_rearranged(program)
    print(f"Rearranged: {order}")
    print(f"Total distance: {total}")
