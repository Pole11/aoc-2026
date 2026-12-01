numbers = [int(x) for x in open("input.txt").read().split()]

# count occurrences of each number
counts = {}
for n in numbers:
    counts[n] = counts.get(n, 0) + 1

res = 1
top3 = sorted(counts, key=counts.get, reverse=False)[:3]
for n in top3:
    print(f"{n}: {counts[n]}")
    res *= n

print(res)

