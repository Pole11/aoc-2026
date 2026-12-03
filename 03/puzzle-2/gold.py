grid = open("input.txt").read().split()
n = len(grid)

def tree(r, c):
    return 0 <= r < n and 0 <= c < n and grid[r][c] == "#"

# (r, c) = first corner, (a, b) = edge to the next corner (b rows down, a columns right)
count = 0
for r in range(n):
    for c in range(n):
        if not tree(r, c):
            continue
        for a in range(1, n):
            for b in range(n):
                if tree(r, c) and tree(r + b, c + a) and tree(r + a + b, c + a - b) and tree(r + a, c - b):
                    count += 1

print(count)
