# brucelee-gfx-extract

A graphics extractor, level renderer and partial disassembly for the BBC Micro version of Bruce Lee.

Run `go run parsegfx.go` from this directory. It reads `org/BRUCE1` and writes:

- `image.png` - every tile, plus the Bruce and Yamo frames
- `levels.png` - all 12 screens, numbered 0-11 from left to right, top to bottom

![Levels](levels.png)

## Addresses

`BRUCE1` loads at `&1900` and then copies itself down to `&0900`. Addresses below are the runtime
ones, so add `&1000` to find them in `disasm.txt`, or subtract `&900` to get a file offset.

## Tiles

The object table is at `&2846`, with 5 bytes per object. Object 0 is unused.

| Byte | Meaning |
| ---- | ------- |
| 0-1  | Address of the graphics data |
| 2    | Width in bytes (2 pixels each) |
| 3    | Height in rows |
| 4    | Bit 0: which nibble to use (1 = high). Bits 1-7: pixel table number |

Data is stored in columns, top to bottom. Each nibble is an index into one of 8 pixel tables, which
gives the actual MODE 2 byte. This means two tiles can share the same bytes: the brick is the low
nibbles of the hippo. It also means one tile can be drawn in several colours. The pixel tables are
pointed to by the list at `&26B4`.

Logical colour 8 is transparent.

The waterfall (`&0D`), smoke belch (`&30`) and character frames don't use this scheme and are plain
MODE 2 bytes, also in columns.

## Levels

The level table is at `&20B0`, with 6 bytes per level: the address of the layout, the address of the
lantern list, and the address of the enemy start positions.

A layout is a list of drawing commands, ending with `&F3`:

| Bytes | Meaning |
| ----- | ------- |
| `tile x y` | Draw a tile |
| `tile x y &F1 count` | Draw `count` tiles, moving right by the tile's width |
| `tile x y &F2 count` | Draw `count` tiles, moving down by the tile's height |

`x` is in bytes and `y` is in pixels. `x` values of 160 and above are off the left of the screen.
Tile `&F0` is invisible and only affects collision.

A lantern list has 3 bytes per lantern (flag, `x`, `y`) and ends with `&FF`. The top bit of the flag
is set once the lantern has been collected.

The enemy start positions begin with a mask, which is ANDed with a random number to pick one of the
4 byte entries that follow (`x`, `y`, and two bytes copied to `&86` and `&87`). Screens 3, 7 and 9-11
have no enemy, so they point at an `&FF` byte instead.

### Collision

Drawing a tile also writes its number to a map at `&400`, which is 20 cells wide with each cell being
4 bytes by 8 rows. The tile number decides what happens on contact. Tiles `&34` to `&7F` aren't
written to the map.

### Palette

The palette doubles as game state. Collecting certain lanterns sets a logical colour to black, which
hides the tiles drawn in it, and the collision code checks the stored palette value to see whether
those tiles can be walked through (tile `&22` uses colour 9, and `&29`-`&2B` use 13-15).

Colours 9-12 are also cycled to animate the waterfalls and smoke. `levels.png` shows a single step of
this, with each level as it is before any lanterns are collected.

## Differences from the original

- There are 12 screens rather than 20.
- There is no Ninja, although the loader's instructions describe one. The only character frames are
  for Bruce and Yamo.

## Leftover source code

The end of `BRUCE1`, from file offset `&2DE0`, has fragments of the original assembler source which
were still in memory when the file was saved. They include parts of the layouts for screens 6 and 8,
and give the original names of some tiles: `wall` (`&01`), `plug` (`&22`), `v_wall1` (`&28`) and
`shock` (`&30`).
