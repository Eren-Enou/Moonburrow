"""A QR code for a short link, with nothing to install: byte mode, error
correction M, versions 1 to 6 (up to 106 characters). ISO/IEC 18004.

tests/test_android_gift.py reads the result back with a separate reader and
checks it against published values. Scan the real card with a real phone
before it goes anywhere.
"""

# version: (EC codewords per block, data codewords in each block, alignment centre)
TABLE = {1: (10, [16], 0), 2: (16, [28], 18), 3: (26, [44], 22), 4: (18, [32, 32], 26), 5: (24, [43, 43], 30), 6: (16, [27] * 4, 34)}

EXP, LOG = [0] * 512, [0] * 256
_value = 1
for _power in range(255):
    EXP[_power], LOG[_value] = _value, _power
    _value = (_value << 1) ^ (0x11D if _value & 0x80 else 0)
for _power in range(255, 512):
    EXP[_power] = EXP[_power - 255]


def multiply(a, b):
    return EXP[LOG[a] + LOG[b]] if a and b else 0


def correction(data, count):
    generator = [1]
    for power in range(count):
        generator = [x ^ multiply(y, EXP[power]) for x, y in zip(generator + [0], [0] + generator)]
    rest = list(data) + [0] * count
    for index in range(len(data)):
        factor = rest[index]
        if factor:
            for offset, coefficient in enumerate(generator):
                rest[index + offset] ^= multiply(coefficient, factor)
    return rest[len(data):]


def codewords(text):
    data = text.encode("utf-8")
    for version, (ec, blocks, _) in TABLE.items():
        if len(data) + 2 <= sum(blocks):
            break
    else:
        raise ValueError("The link is too long for a small QR code (106 characters)")
    bits = "0100" + format(len(data), "08b") + "".join(format(byte, "08b") for byte in data)
    room = sum(blocks) * 8
    bits += "0" * min(4, room - len(bits))
    bits += "0" * (-len(bits) % 8)
    words = [int(bits[index:index + 8], 2) for index in range(0, len(bits), 8)]
    while len(words) < sum(blocks):
        words += [0xEC, 0x11][:sum(blocks) - len(words)]
    parts, start = [], 0
    for size in blocks:
        parts.append(words[start:start + size])
        start += size
    checks = [correction(part, ec) for part in parts]
    result = [part[index] for index in range(max(blocks)) for part in parts if index < len(part)]
    return version, result + [check[index] for index in range(ec) for check in checks]


def format_bits(mask):
    value = mask  # level M is 00
    rest = value << 10
    for shift in range(4, -1, -1):
        if rest >> (shift + 10) & 1:
            rest ^= 0x537 << shift
    return ((value << 10) | rest) ^ 0x5412


MASKS = [lambda r, c: (r + c) % 2 == 0, lambda r, c: r % 2 == 0, lambda r, c: c % 3 == 0, lambda r, c: (r + c) % 3 == 0,
         lambda r, c: (r // 2 + c // 3) % 2 == 0, lambda r, c: r * c % 2 + r * c % 3 == 0,
         lambda r, c: (r * c % 2 + r * c % 3) % 2 == 0, lambda r, c: ((r + c) % 2 + r * c % 3) % 2 == 0]


def frame(version):
    """(modules, reserved): the fixed patterns, before any data."""
    size = 17 + 4 * version
    grid = [[False] * size for _ in range(size)]
    fixed = [[False] * size for _ in range(size)]

    def put(row, column, dark):
        if 0 <= row < size and 0 <= column < size:
            grid[row][column], fixed[row][column] = dark, True

    for top, left in ((0, 0), (0, size - 7), (size - 7, 0)):
        for row in range(-1, 8):
            for column in range(-1, 8):
                inside = 0 <= row <= 6 and 0 <= column <= 6
                put(top + row, left + column, inside and (row in (0, 6) or column in (0, 6) or (2 <= row <= 4 and 2 <= column <= 4)))
    for index in range(8, size - 8):
        put(6, index, index % 2 == 0)
        put(index, 6, index % 2 == 0)
    centre = TABLE[version][2]
    if centre:
        for row in range(-2, 3):
            for column in range(-2, 3):
                put(centre + row, centre + column, max(abs(row), abs(column)) != 1)
    for row, column in format_places(size)[0] + format_places(size)[1]:
        put(row, column, False)
    put(size - 8, 8, True)
    return grid, fixed


def format_places(size):
    """Both copies of the format bits, most significant first."""
    first = [(8, c) for c in (0, 1, 2, 3, 4, 5, 7, 8)] + [(r, 8) for r in (7, 5, 4, 3, 2, 1, 0)]
    second = [(size - 1 - i, 8) for i in range(7)] + [(8, size - 8 + i) for i in range(8)]
    return first, second


def zigzag(fixed):
    size = len(fixed)
    column, upward = size - 1, True
    while column > 0:
        if column == 6:
            column -= 1
        for step in range(size):
            row = size - 1 - step if upward else step
            for c in (column, column - 1):
                if not fixed[row][c]:
                    yield row, c
        column, upward = column - 2, not upward


def penalty(grid):
    size, total = len(grid), 0
    lines = grid + [list(line) for line in zip(*grid)]
    for line in lines:
        run = 1
        for index in range(1, size + 1):
            if index < size and line[index] == line[index - 1]:
                run += 1
            else:
                total += run - 2 if run >= 5 else 0
                run = 1
        text = "".join("1" if dark else "0" for dark in line)
        for index in range(size - 10):
            total += 40 * (text[index:index + 11] in ("10111010000", "00001011101"))
    for row in range(size - 1):
        for column in range(size - 1):
            total += 3 * (grid[row][column] == grid[row][column + 1] == grid[row + 1][column] == grid[row + 1][column + 1])
    dark = sum(map(sum, grid)) * 100 / size / size
    return total + 10 * int(abs(dark - 50) // 5)


def matrix(text):
    version, words = codewords(text)
    base, fixed = frame(version)
    bits = "".join(format(word, "08b") for word in words)
    best = None
    for number, rule in enumerate(MASKS):
        grid = [list(line) for line in base]
        for index, (row, column) in enumerate(zigzag(fixed)):
            grid[row][column] = (index < len(bits) and bits[index] == "1") != rule(row, column)
        value = format(format_bits(number), "015b")
        for places in format_places(len(grid)):
            for (row, column), bit in zip(places, value):
                grid[row][column] = bit == "1"
        score = penalty(grid)
        if best is None or score < best[0]:
            best = (score, grid)
    return best[1]


def svg(text, dark="#1d1230", light="#fffaf0"):
    """With its quiet border of four modules, which a camera needs."""
    grid = matrix(text)
    size = len(grid) + 8
    path = "".join(f"M{c + 4} {r + 4}h1v1h-1z" for r, line in enumerate(grid) for c, on in enumerate(line) if on)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" shape-rendering="crispEdges" role="img" aria-label="QR code for the download page">'
            f'<rect width="{size}" height="{size}" fill="{light}"/><path fill="{dark}" d="{path}"/></svg>')
