grid = open("input.txt").read().split()
n = len(grid)

def tree(r, c):
    return grid[r][c] == "#"

count = 0
for r in range(n):
    for c in range(n):
        for d in range(1, n - max(r, c)):
            if tree(r, c) and tree(r, c + d) and tree(r + d, c) and tree(r + d, c + d):
                count += 1

print(count)
