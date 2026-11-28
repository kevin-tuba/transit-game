# Transit game: project summary (as of milestone 1)
## What it is

A performance-first transit management game for Ubuntu/Linux, inspired by the mobile game City Transport Manager, built on real Southern Ontario OpenStreetMap data. It's also a portfolio project for pre-coop SWE and product work, so the design doc, balance spreadsheet and benchmark numbers matter as much as the game.

## Goals (from your original brief)
1. Performance first. The mobile original lagged because of vehicle count and map size.
2. No microtransactions. Vehicles, infrastructure and area tiles are all bought with in-game money.
3. Balanced vehicles. Every mode has a demand range where it wins. In the original, buses lose too much money.
4. Core loop. Routes built on real map data, a grid-based area unlock system, and modelled passenger demand.
5. Vehicles. Minibuses, buses, double-deckers, articulated buses, trams and light rail, metro, long-distance rail (GO-style) and ferries. Rail is modular, with cars that change speed, cost, capacity and consumption.
### New features.
1. Intercity rail on real OSM rails.
2. Deep schedule planning, including a vehicle type per time block (for example fast low-capacity trams off-peak, big slow ones at rush hour).
3. Detailed statistics graphs (boardings, missed boardings and more).
4. A demand map calibrated on real data.
5. Ferries, deadhead optimization and upgradeable stations.
6. Toggleable real-world locations (parks, neighbourhood names).
7. A 3D camera and overlays.
8. Finance. Realistic but forgiving, with subsidies, loans and leasing, and no bankruptcy game-over. Difficulty levels come later.
9. Key design decisions (design doc)
### Engine: 
- Godot 4, with a C++ simulation core (GDExtension) later. The sim is separate from rendering and runs at a fixed 5 to 10 Hz tick.
### Data-driven: 
- Vehicles, schedules and finance live in JSON config, so balancing never needs code changes.
### Sim performance:
1. Vehicles are 1D entries in flat arrays.
    - Hopefully there will be an option to view 3d vehicle models
2. The sim is event-driven.
3. Passengers are stored as counts per stop.
4. Paths are cached.
5. Rail consists are computed once per template.
### Map data:
1. Bake OSM offline with Python (pyosmium) into compact chunk files.
2. The game never parses raw OSM at runtime and loads only the chunks it needs.
3. Show "© OpenStreetMap contributors" in the game and README.
### Demand: 
- A gravity model plus a generalized-cost mode choice, calibrated later on Transportation Tomorrow Survey (TTS) open aggregate data.
### Balance: 
- Break-even load factor = cost per seat-km ÷ fare per passenger-km. Infrastructure upkeep is what makes trams, rail and metro lose money when they're empty. A headless script tunes each mode to win only in its own demand range.
### Schedules: 
- Three tiers (Auto, Balanced, Manual) compile to departure lists consumed by the dispatcher.
### Stats: 
- Fixed 15-minute buckets, so memory use stays flat.
- **Don't reuse the original game's name, art or assets.**
## Milestone plan 
1. Bake and display
2. One bus, one line
3. Vehicle core and benchmark
4. Passengers and money
5. Unlock grid and basic UI
6. Config-driven vehicles and schedules
7. Trams and modular rail
8. Statistics
9. Map layers and 3D
10. Metro, intercity rail and ferries
11. Demand map
12. Finance and polish

### Rules throughout: 
- Keep sim separate from rendering, put all balance numbers in config/, and don't start a milestone's features early.

## Status: 
- Milestone 1 done

## Repo layout
```
├── data
│   ├── raw 
│   │   ├── gta-hamilton-waterloo.osm.pbf #filtered out gta-waterloo-hamilton region
│   │   ├── ontario-latest.osm.pbf #raw map data
│   │   └── waterloo.osm.pbf #filtered out waterloo region
│   └── chunks #map chunks
├── docs #empty
├── game 
│   ├── CameraPan.gd
│   ├── CameraPan.gd.uid
│   ├── ChunkLayer.gd
│   ├── ChunkLayer.gd.uid
│   ├── icon.svg
│   ├── icon.svg.import
│   ├── main.tscn
│   ├── project.godot
│   ├── World.gd
│   └── World.gd.uid
├── LICENSE
├── progress-updates
│   └── milestone1.md
├── README.md
├── requirements-godot.txt
└── tools
    └── bake
        ├── bake.py
        └── requirements.txt
```

### Bake pipeline

1. Geofabrik ontario-latest.osm.pbf is clipped with osmium extract to Waterloo Region (-b -80.75,43.20,-80.10,43.65).
2. The script projects to UTM 17N (EPSG:32617), subtracts the SW-corner origin and flips y for Godot.
3. It writes 1 km chunk files in a simple binary format (layer, kind, point count, float32 pairs) for roads, buildings, water and parks, plus an index.json.

### Godot side

1. World.gd loads chunks near the camera (a few per frame) and frees distant ones.
2. Each chunk is a node with two ChunkLayer children, a base layer and a buildings layer. Each draws once and is cached, which fixed the lag.
3. Polygons that can't be triangulated are dropped at load time, which fixed the console errors.
4. Buildings hide below zoom 0.3.
5. CameraPan.gd handles drag-to-pan and wheel zoom, clamped to a minimum zoom of 0.1.
6. Known limitations
7. Only ways are baked. Multipolygon relations are skipped, so Lake Ontario and some large parks are missing.
8. A way is assigned to the chunk of its first point, so ways crossing chunk boundaries are drawn by one chunk only.
9. Roads are stored as drawn lines with no junction graph yet.
10. There's no zoom-level simplification (a planned performance task, not milestone 1).
### Next steps
- Milestone 2 (one bus, one line): bake a road graph with shared junction nodes and edge lengths, add stop placement that snaps to the graph, run A* and move a bus along the path. The bake script needs the graph addition first.
- Later: re-bake on the wider GTA-Kitchener-Hamilton area (-80.65,43.15,-79.10,43.95, origin -80.65, 43.15). Update the origin and camera start when you do, and keep the zoom clamp.

### Demo video
https://github.com/user-attachments/assets/12fda2f7-019a-411f-8b02-f9ce190a7b88

