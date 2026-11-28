# bake/bake.py
import osmium, json, struct, math
from pathlib import Path
from collections import defaultdict
from pyproj import Transformer

CHUNK = 1000.0
OUT = Path("data/chunks"); OUT.mkdir(parents=True, exist_ok=True)
to_m = Transformer.from_crs("EPSG:4326", "EPSG:32617", always_xy=True)
ox, oy = to_m.transform(-80.75, 43.20)          # origin = SW corner

LAYER_ROAD, LAYER_BUILDING, LAYER_WATER, LAYER_PARK = 0, 1, 2, 3
ROAD_KIND = {"motorway":0,"trunk":1,"primary":2,"secondary":3,
             "tertiary":4,"residential":5,"unclassified":5,"service":6}

class Bake(osmium.SimpleHandler):
    def __init__(self):
        super().__init__()
        self.chunks = defaultdict(list)   # (cx, cy) -> [(layer, kind, pts)]

    def way(self, w):
        t = w.tags
        if "highway" in t and t["highway"] in ROAD_KIND:
            layer, kind = LAYER_ROAD, ROAD_KIND[t["highway"]]
        elif "building" in t:
            layer, kind = LAYER_BUILDING, 0
        elif t.get("natural") == "water" or t.get("waterway") in ("river", "stream"):
            layer, kind = LAYER_WATER, 0
        elif t.get("leisure") in ("park", "garden") or t.get("landuse") == "recreation_ground":
            layer, kind = LAYER_PARK, 0
        else:
            return
        try:
            pts = []
            for n in w.nodes:
                x, y = to_m.transform(n.lon, n.lat)
                pts.append((x - ox, -(y - oy)))
        except osmium.InvalidLocationError:
            return
        if len(pts) < 2:
            return
        cx, cy = math.floor(pts[0][0] / CHUNK), math.floor(pts[0][1] / CHUNK)
        self.chunks[(cx, cy)].append((layer, kind, pts))

h = Bake()
h.apply_file("data/raw/waterloo.osm.pbf", locations=True)

index = []
for (cx, cy), recs in h.chunks.items():
    with open(OUT / f"{cx}_{cy}.bin", "wb") as f:
        for layer, kind, pts in recs:
            f.write(struct.pack("<BBI", layer, kind, len(pts)))
            for x, y in pts:
                f.write(struct.pack("<ff", x, y))
    index.append([cx, cy])
json.dump({"chunk_size": CHUNK, "chunks": index}, open(OUT / "index.json", "w"))
print(len(index), "chunks written")