extends RefCounted
# One square is a walkable bay. Rows go deeper into the station.
# S entrance, A supplies, F filter, T crew tag, K chart, P terminal, X arena.
# tools/interiors.py reads the same layout when baking the station geometry.
const STEP=4.6
const ORIGIN=[7.,7.6,10.5,7.6,12.6,7.3]
const WINGS=["Pumpworks","Gear loft","Registry","Isolation","Nursery","Kiln"]
const MAPS=[
 ["###S###",
  "#A...##",
  "##.#..F",
  "#T.#..#",
  "####P.#"],
 ["###S###",
  "#..A###",
  "#.#####",
  "#...F.#",
  "##..#.T",
  "##.P###"],
 ["###S###",
  "##...##",
  "T..#..A",
  "#.###.#",
  "#..#..#",
  "##.P.F#"],
 ["###S###",
  "#K...F#",
  "#..#.##",
  "####.##",
  "#A....T",
  "##P..##"],
 ["###S###",
  "##...A#",
  "##.##.#",
  "#..T#.#",
  "F.###..",
  "#....P.",
  "####..."],
 ["###S###",
  "#A...T#",
  "#.###.#",
  "#..#..#",
  "##.P.F#",
  "###X###"]]
