"""Make TRIAGE's map (Levels/triage5.map, 128 x 128, 3 to 5 players), from
nothing: no input map.

A campus round a big front hospital (player 1, the admissions hospital:
every new patient comes there) by the main road along the south, with a
wing for sale on either side of it. The back hospitals stand on two sides,
each a short walk from it: psychiatry's in the west (player 2 by the main
road, player 4 north of it), surgery's in the east (player 3, player 5), the
mirror image. Each back hospital has a wing for sale on its north side (a
plot of its own behind a dividing wall, which the game takes down when its
neighbour buys it); the hospitals of players who are not there are for sale
too. A lane up each side joins them, one across the north and one across
north of the front hospital. A helipad on the street by each hospital, a
road from the front hospital's main entrance down to the map's southern edge
(where the new patients come from), trees in the countryside.

The tile and wall pieces, doors and plot rules are those of
make_everest6.py (MOUNT EVEREST's map).

usage: make_triage5.py out.map
"""
import random
import struct
import sys

N = 128

# --- tiles (see make_everest6.py) -------------------------------------------
CENTRE, H_MARK = 4, 3          # walkable pavement; the helipad's H
HOSP_FLOOR = 18                # red-blue floor tile
EDGES = {5, 6, 7, 8, 9, 10, 11, 12, 13, 60, 61, 62}
PIECES = {                     # corners paved (tl, tr, bl, br) -> piece
    (1, 1, 1, 1): CENTRE,
    (1, 1, 0, 0): 10, (0, 0, 1, 1): 6, (0, 1, 0, 1): 12, (1, 0, 1, 0): 8,
    (0, 0, 0, 1): 5, (0, 0, 1, 0): 7, (0, 1, 0, 0): 11, (1, 0, 0, 0): 9,
    (1, 1, 0, 1): 61, (1, 1, 1, 0): 60, (0, 1, 1, 1): 13, (1, 0, 1, 1): 62,
}
WALK = (62, 0, 16)             # flags: passable, outside (roads, paths)
BORDER = (63, 0, 16)           # not passable, outside (grass, edges)
N_IN, N_OUT, W_IN, W_OUT = 120, 112, 121, 113
DOOR = {('h', True): (218, 216), ('h', False): (214, 212),
        ('v', True): (219, 217), ('v', False): (215, 213)}
TREES = [182, 186, 187, 189, 184]
FLOWERS = [185, 190, 183]

# --- the layout (global tiles) -------------------------------------------------
# (Symmetric about the middle, x -> 127 - x, but for the road south.)
ROADS = [
    (0, 112, N - 1, 114),      # the main road, along the south
    (62, 115, 64, N - 1),      # from the front hospital's entrance to the edge
    (29, 10, 31, 111),         # the west lane
    (96, 10, 98, 111),         # the east lane
    (29, 10, 98, 12),          # the north lane
    (32, 60, 95, 62),          # the cross lane, north of the front hospital
]


def building(rects, holes=(), doors=(), split=None):
    """Rectangles of floor minus courtyards (walled in), doors: ('h', b,
    first, dy): 3 tiles in the wall between rows b - 1 and b from column
    `first`, leading out north (dy -1) or south (dy 1); ('v', b, first, dx)
    between columns b - 1 and b from row `first`. `split` (x, y -> 0, 1,
    ...) cuts it into plots, each with a door of its own."""
    cells = set()
    for x0, y0, x1, y1 in rects:
        cells |= {(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)}
    for x0, y0, x1, y1 in holes:
        cells -= {(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)}
    return {'cells': cells, 'holes': list(holes), 'doors': list(doors),
            'split': split or (lambda x, y: 0)}


# The front hospital: 32 x 32, a courtyard in the middle; the main entrance
# south to the main road, a door north to the cross lane. Its wings for sale
# (12 x 32 each) west and east, each with a door to its lane and one to the
# main road.
FRONT = building([(36, 70, 91, 101)], holes=[(60, 82, 67, 89)],
                 doors=[('h', 102, 62, 1), ('h', 70, 62, -1),
                        ('v', 36, 84, -1), ('h', 102, 40, 1),
                        ('v', 92, 84, 1), ('h', 102, 85, 1)],
                 split=lambda x, y: 1 if x < 48 else (2 if x > 79 else 0))


def back(y0, doors, wing_door):
    """A back hospital in the west (22 x 28 and a courtyard) from row `y0`,
    its wing for sale (22 x 10) north of it; both open onto the west lane."""
    return building([(4, y0 - 10, 25, y0 + 27)], holes=[(12, y0 + 11, 17, y0 + 16)],
                    doors=[('v', 26, y, 1) for y in doors] + [('v', 26, wing_door, 1)] +
                    ([('h', y0 + 28, 10, 1)] if y0 + 28 == 102 else []),
                    split=lambda x, y: 0 if y >= y0 else 1)


def mirror(defn):
    """The building's mirror image in the east (x -> 127 - x)."""
    cells = {(N - 1 - x, y) for x, y in defn['cells']}
    holes = [(N - 1 - x1, y0, N - 1 - x0, y1) for x0, y0, x1, y1 in defn['holes']]
    doors = []
    for kind, b, first, sign in defn['doors']:
        if kind == 'v':
            doors.append(('v', N - b, first, -sign))
        else:
            doors.append(('h', b, N - 1 - (first + 2), sign))
    split = defn['split']
    return {'cells': cells, 'holes': holes, 'doors': doors,
            'split': lambda x, y: split(N - 1 - x, y)}


WEST_SOUTH = back(74, [88], 67)          # player 2 (psychiatry)
WEST_NORTH = back(26, [30, 44], 19)      # player 4 (psychiatry)
EAST_SOUTH = mirror(WEST_SOUTH)          # player 3 (surgery)
EAST_NORTH = mirror(WEST_NORTH)          # player 5 (surgery)

SITES = [  # (plots of its pieces, the building)
    ([1, 10, 11], FRONT), ([2, 6], WEST_SOUTH), ([3, 7], EAST_SOUTH),
    ([4, 8], WEST_NORTH), ([5, 9], EAST_NORTH)]
PLAYERS = 5
CAMERAS = {1: (63, 96), 2: (14, 96), 3: (113, 96), 4: (14, 48), 5: (113, 48)}
HELIPADS = {1: (55, 113), 2: (30, 95), 3: (97, 95), 4: (30, 50), 5: (97, 50)}


def main(dst):
    tiles = [[bytearray((0, 0, 1 + x % 2, 0, 0) + BORDER) for x in range(N)] for y in range(N)]
    parcel = [[0] * N for _ in range(N)]
    built = set()   # tiles whose walls/doors/floor are set (no paving)

    def pave(x, y, piece=CENTRE):
        t = tiles[y][x]
        t[1] = 0
        t[2] = piece
        t[5:8] = bytes(WALK)

    for x0, y0, x1, y1 in ROADS:
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                pave(x, y)

    def place(defn, plots):
        """Build `defn` on its plots (piece k on plots[k])."""
        inside = set(defn['cells'])
        split = defn['split']
        xs = [x for x, _ in inside]
        ys = [y for _, y in inside]
        for x, y in inside:
            tiles[y][x][0:8] = bytes((0, 0, HOSP_FLOOR, 0, 0, 0, 0, 0))
            parcel[y][x] = plots[split(x, y)]
            built.add((x, y))
        for hx0, hy0, hx1, hy1 in defn['holes']:
            for x in range(hx0, hx1 + 1):
                for y in range(hy0, hy1 + 1):
                    parcel[y][x] = plots[split(x, y)]   # (a courtyard belongs to its building)
        pieces = {split(x, y) for x, y in inside}
        with_door = set()
        for y in range(min(ys), max(ys) + 2):
            for x in range(min(xs), max(xs) + 2):
                t = tiles[y][x]
                here = (x, y) in inside
                if here != ((x, y - 1) in inside):
                    t[3] = N_IN if here else N_OUT
                if here != ((x - 1, y) in inside):
                    t[4] = W_IN if here else W_OUT
        for kind, b, first, sign in defn['doors']:
            lin, lout = (b - 1, b) if sign > 0 else (b, b - 1)
            if kind == 'h':
                a_in, a_out = (first, lin), (first, lout)
                cells = [(first + i, b) for i in range(3)]
            else:
                a_in, a_out = (lin, first), (lout, first)
                cells = [(b, first + i) for i in range(3)]
            out = (a_out[0] - a_in[0], a_out[1] - a_in[1])
            inner = cells[0] in inside
            first_piece, last_piece = DOOR[(kind, inner)]
            ins = [c if inner else (c[0] - out[0], c[1] - out[1]) for c in cells]
            door_pieces = {split(*c) for c in ins}
            if len(door_pieces) != 1 or not all(c in inside for c in ins):
                sys.exit('a door of plot %d is not in one piece of it' % plots[0])
            piece = door_pieces.pop()
            with_door.add(piece)
            for i, (x, y) in enumerate(cells):
                t = tiles[y][x]
                t[0] = (1 if kind == 'v' else 0) if i < 2 else 0
                t[1] = (58, 59, 0)[i]
                wall = (first_piece, 0, last_piece)[i]
                if kind == 'h':
                    t[3] = wall
                else:
                    t[4] = wall
                if inner:
                    t[2] = HOSP_FLOOR
                    t[5:8] = bytes((2, 0, 0))
                else:
                    t[2] = CENTRE
                    t[5:8] = bytes(WALK)
                    tiles[y - out[1]][x - out[0]][5] = 2   # (inside, across the door)
                parcel[y][x] = plots[piece]
                built.add((x, y))
            for x, y in cells:
                x, y = x + out[0], y + out[1]
                while 0 <= x < N and 0 <= y < N and not road_centre(tiles, x, y):
                    if (x, y) in built:
                        sys.exit('a path from a door of plot %d runs into a building at %d,%d'
                                 % (plots[0], x, y))
                    pave(x, y)
                    parcel[y][x] = 0
                    x, y = x + out[0], y + out[1]
                if not (0 <= x < N and 0 <= y < N):
                    sys.exit('a path from a door of plot %d reaches no road' % plots[0])
        if with_door != pieces:
            sys.exit('a piece of plot %d has no door' % plots[0])

    for plots, defn in SITES:
        place(defn, plots)

    # Helipads: 5 x 5 (an H on it) on the street by each hospital.
    for player, (cx, cy) in HELIPADS.items():
        for y in range(cy - 2, cy + 3):
            for x in range(cx - 2, cx + 3):
                if (x, y) in built:
                    sys.exit('the helipad of player %d runs into a building at %d,%d' % (player, x, y))
                hx, hy = abs(x - cx), abs(y - cy)
                pave(x, y, H_MARK if (hx == 1 and hy <= 1) or (hx == 0 and hy == 0) else CENTRE)

    # --- foliage: shrubs in the courtyards, trees in the countryside -----------
    rnd = random.Random(1997)
    plain = lambda x, y: (0 <= x < N and 0 <= y < N and tiles[y][x][2] in (1, 2) and
                          not tiles[y][x][3] and not tiles[y][x][4] and (x, y) not in built)

    def quiet(x, y):
        return all(plain(x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1))
    pattern = [(0, 0, 182), (-1, -1, 189), (1, 1, 189), (-1, 1, 190), (1, -1, 190)]
    for _, defn in SITES:
        for hx0, hy0, hx1, hy1 in defn['holes']:
            mx, my = (hx0 + hx1) // 2, (hy0 + hy1) // 2
            for i, j, piece in pattern:
                tiles[my + j][mx + i][2] = piece
    for _ in range(700):
        x, y = rnd.randrange(0, N), rnd.randrange(0, N)
        if parcel[y][x] == 0 and quiet(x, y):
            tiles[y][x][2] = rnd.choice(TREES + TREES + FLOWERS)

    # --- pavement edges -----------------------------------------------------------
    def paved(x, y):
        if not (0 <= x < N and 0 <= y < N):
            return False
        t = tiles[y][x]
        return t[2] in (CENTRE, H_MARK) and not (t[5] & 1) and t[7] & 16

    for y in range(N):
        for x in range(N):
            if (x, y) in built:
                continue
            t = tiles[y][x]
            if paved(x, y):
                continue
            if t[2] not in (1, 2) and t[2] not in EDGES:
                continue   # (foliage)
            corners = tuple(int(any(paved(cx - dx, cy - dy) for dx in (0, 1) for dy in (0, 1)))
                            for cx, cy in ((x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)))
            if corners == (0, 0, 0, 0):
                if t[2] in EDGES:
                    t[2] = 1 + x % 2
                continue
            if corners not in PIECES:
                sys.exit('no pavement piece for tile %d,%d: %s' % (x, y, corners))
            t[2] = PIECES[corners]
            t[5:8] = bytes(WALK if t[2] == CENTRE else BORDER)

    # --- outer walls belong to their plot (see make_everest6.py) -------------------
    def indoors(x, y):
        t = tiles[y][x]
        return t[2] == HOSP_FLOOR and not (t[7] & 16)
    for y in range(1, N):
        for x in range(1, N):
            if indoors(x, y):
                continue
            t = tiles[y][x]
            owners = set()
            if t[3] and indoors(x, y - 1) and parcel[y - 1][x]:
                owners.add(parcel[y - 1][x])
            if t[4] and indoors(x - 1, y) and parcel[y][x - 1]:
                owners.add(parcel[y][x - 1])
            if not owners:
                continue
            if len(owners) > 1 or (parcel[y][x] and parcel[y][x] not in owners):
                sys.exit('the wall tile %d,%d is between plots %s and %d'
                         % (x, y, sorted(owners), parcel[y][x]))
            parcel[y][x] = owners.pop()

    # --- write --------------------------------------------------------------------
    out = bytearray(b'CTHMAP1\0' + struct.pack('<HH', N, N) + b'\0' * 4)
    head = bytearray(34)
    head[0] = PLAYERS
    out += head
    for y in range(N):
        for x in range(N):
            out += tiles[y][x]
    for y in range(N):
        for x in range(N):
            out += struct.pack('<H', parcel[y][x])
    out += b'\0\0'
    tail = bytearray(72)

    def idx(x, y):
        return struct.pack('<H', y * N + x)
    # (Players 5 to 8 after the first four's: see make_teamtown8.py.)
    for p in range(1, PLAYERS + 1):
        i = (p - 1) % 4
        base = 0 if p <= 4 else 16
        tail[base + 2 * i:base + 2 * i + 2] = idx(*CAMERAS[p])
        tail[base + 8 + 2 * i:base + 8 + 2 * i + 2] = idx(*HELIPADS[p])
    out += tail
    open(dst, 'wb').write(out)
    counts = {}
    for y in range(N):
        for x in range(N):
            p = parcel[y][x]
            if p and indoors(x, y):
                counts[p] = counts.get(p, 0) + 1
    print('floor tiles per plot', sorted(counts.items()))
    print('wrote', dst, len(out))


def road_centre(tiles, x, y):
    t = tiles[y][x]
    return t[2] == CENTRE and not (t[5] & 1) and t[7] & 16


if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
