extends RefCounted
## Step 3b tunables: island underside (shallow taper, ragged brown bottom, root / drip strands, loose rock bits).
## Logic: scripts/world/overworld_underside.gd. Colours: scripts/world/overworld_voxel_terrain.gd. Heights / depths are voxels.
## Palette colours arrive in 8a; until then the tones below are placeholders.
const SALT := 0x0DE45D3

# --- toggle (debug: false = step 3a look, flat 12-voxel soil skirt, no strands, no loose rocks) ---
const UNDERSIDE_ENABLED := true

# --- depth: total voxels below the level-0 plane, rim skirt included ---
const DEPTH_FRAC := 0.30              # of the island's SHORT side (land box, voxels). Brief: 25-35% of island width
const DEPTH_MIN := 28
const DEPTH_MAX := 96                 # cap: keeps the world inside OverworldVoxel.MAX_HEIGHT
const SKIRT_MIN := 6                  # shallowest rim depth after noise

# --- taper: depth(d) = skirt + (D - skirt) * (1 - (1 - t)^TAPER_POWER), t = clamp((d + rag) / R, 0, 1) ---
# d = voxels inwards from the coast. R = TAPER_RADIUS_FRAC * half of the short side. Beyond R the bottom is flat-ish.
const TAPER_RADIUS_FRAC := 0.45
const TAPER_POWER := 1.5
const RAG_EDGE_VOX := 7.0             # noise shifts d by +- this: ragged outline where taper meets the flat bottom
const RAG_DEPTH_VOX := 2.0            # noise adds +- this to depth: flat-ish, not billiard-flat
const RAG_FREQ := 0.07                # noise frequency per voxel

# --- drip / root strands: 1-voxel columns hanging below the underside, in sparse clusters near the rim ---
const DRIP_ENABLED := true
const DRIP_BAND := 9                  # only columns this many voxels (or fewer) from the coast
const DRIP_CLUMP_FREQ := 0.06         # cluster noise frequency
const DRIP_CLUMP_MIN := 0.12          # cluster noise (-1..1) must exceed this: sparse clusters
const DRIP_CHANCE := 0.55             # per column inside a cluster, at the coast line; fades to 0 at DRIP_BAND
const DRIP_MIN := 3                   # strand length, voxels
const DRIP_MAX := 12

# --- loose rock bits: single voxels floating in the sea columns just outside the rim, below the plane ---
const LOOSE_ENABLED := true
const LOOSE_CHANCE := 0.006           # per eligible column
const LOOSE_MIN_OUT := 2              # voxels from the coast
const LOOSE_MAX_OUT := 14
const LOOSE_MIN_DEPTH := 8            # voxels below the plane
const LOOSE_TALL_PCT := 30            # % of rocks that are 2 voxels tall

# --- colours: ROCK below the plane, light (near the rim) to dark (bottom), then ROOT strands ---
const TONES: Array[Color] = [Color("8d6d54"), Color("77593f"), Color("62483a")]
const TONE_JITTER := 0.7              # noise (tone units) added before the tone is picked: ragged bands
const ROOT_TONES: Array[Color] = [Color("3b2d26"), Color("2d221d")]
