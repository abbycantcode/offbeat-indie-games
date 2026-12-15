"""Bake a seamless lens field. Red stores focused light, GB store surface slope."""
import json
import numpy as np
from scipy.ndimage import map_coordinates

rng = np.random.default_rng(3425)
size = 512
grid = np.indices((size, size)) / size
height = sum(map_coordinates(rng.normal(size=(n, n)), grid*n, order=3,
                             mode="grid-wrap") * (8/n)**1.72 for n in (8, 16, 32, 64))
slope = np.stack([np.roll(height, -1, axis) - np.roll(height, 1, axis)
                  for axis in (0, 1)])
slope /= slope.std()
# Trace subpixel rays through the moving lens to the receiving plane.
density = np.zeros(size * size)
for iy in range(5):
    for ix in range(5):
        points = grid * size + np.array([iy, ix])[:, None, None] * .2
        dy, dx = [map_coordinates(layer, points, order=1, mode="grid-wrap") for layer in slope]
        y, x = np.rint(points + 8.5*np.stack((dy, dx))).astype(int) % size
        density += np.bincount((y * size + x).ravel(), minlength=size * size)
light = density.reshape(size, size) / 25
for axis in (0, 1):
    light = (np.roll(light, 1, axis) + 2 * light + np.roll(light, -1, axis)) / 4
rgb = np.stack((np.maximum(light - .48, 0) * 50, 128 + slope[0]*43, 128 + slope[1]*43), axis=2)
np.clip(rgb, 0, 255).astype("uint8").tofile(".cache/optics.rgb")

# Bake soft contact shadows around the footprints of houses and reef rocks.
with open("game/kit/data.json", encoding="utf8") as data:
    districts = json.load(data)["districts"]
z, x = grid * 256 - 128
for index, district in enumerate(districts):
    shade = x * 0
    for block in district["blocks"]:
        if block["base"] > 1:
            continue
        dx = np.maximum(0, abs(x-block["x"])-block["w"])
        dz = np.maximum(0, abs(z-block["z"])-block["l"])
        radius = min(5, 1 + block["h"] * .23)
        shade = np.maximum(shade, 1 - np.sqrt(dx*dx + dz*dz)/radius)
    light = 255 * (1 - .88*shade**2)
    np.stack([light]*3, axis=2).astype("uint8").tofile(f".cache/shade{index}.rgb")
