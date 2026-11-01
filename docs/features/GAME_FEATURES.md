# Tactics RPG — Game Features

Godot 4.7 (GL Compatibility), GDScript. Roguelite run: a party of three races rival parties across a dice-board island, fights grid tactics battles, and storms a castle to kill its boss.

Screenshots: seed 1, taken by `scripts/tools/doc_shots.gd`.

---

## 1. Game loop

```
Title -> Overworld board (roll dice, move, pick forks)
           |-- land / stop on a room or space
           |     Battle -> Spoils (gold + gear) -> back to board
           |     Shop / Campfire / Event / Treasure / Trap -> back to board
           |-- collect 2 Sigils from biome lords -> castle gate -> castle wards -> Boss
         Victory (boss killed)  |  Defeat (party wiped, or a rival kills the boss first)
```

| Step | What happens |
|---|---|
| Start | 3-unit party (Fighter, Mage, Ranger), 50 gold, a seeded island. |
| Turn | Roll a die (or use a dice item / flask), walk step by step, choose at forks. |
| Rooms | Fights and stops leave the map; the board resumes where you left off. |
| Growth | EXP per won fight, levels 1-8: +3 max HP and a discipline point per level, stat point at 3/5/7. |
| Goal | Get 2 Sigils, pass the castle gate, climb the wards, kill the boss before a rival does. |

<img src="img/01_title.png" width="320">

---

## 2. Overworld — the dice board

A procedural voxel floating island turned into a board game. Roads are split into spaces; rooms sit on the roads.

<img src="img/02_map.png" width="720">

*Start of a run: party token at the HUB, roll card at the bottom, party + run strip at the top.*

<img src="img/03_map_wide.png" width="720">

*Fog of war off: mesas, cliffs, roads, villages, ruins, the island underside.*

**Movement**
- Roll 1d6 (+ SPD bonus). Landing rings blink, then the token walks space by space.
- Forks show in-world arrows (click or keys 1-9, hover previews the branch).
- Fog of war lifts as you move (looks 2 spaces ahead).

**Rooms and spaces**

| Kind | Effect |
|---|---|
| Battle / Ambush | Fight. Battle rooms stop you even when passing. |
| Elite / Miniboss / Boss | Forced stop and fight. Lords drop Sigils. |
| HUB / Shop / Campfire | Stop-or-go: buy, recruit, rest. |
| Event / Treasure / Gold | Rolled outcomes, loot, gold. |
| Trap | Disarm or save roll. |
| Shrine | Heals the party a little. |
| Locks | Red fork arrows: key, quest, or STR roll to open. Shortcuts and hidden roads too. |

**Threats on the board**
- **Wandering bands** (3 groups) spawn in the fog and hunt nearby actors.
- **Rivals** (Kael, Mira, Sable) race you from their camps. Each has a GOAP planner brain (Hunter / Hoarder / Pathfinder). Meeting one gives a card: **Fight** or **Negotiate** (Pass, Toll, Trade, Truce).
- **Abyss scale**: after a set round the boss grows stronger. The clock matters.

---

## 3. Battle — grid tactics

Isometric 3D grid map, pixel sprites, turn order by initiative. Map and enemies come from the room's biome (plains, forest, ridge) and size.

<img src="img/04_battle.png" width="720">

*Turn order (top left), map info (top), unit card, move range (blue tiles), hotbar (bottom).*

**Core rules**

| System | Rule |
|---|---|
| Action Points | Max 8, +2 per turn. Attack / base spell 1.5 AP. Tier 2 = 3 AP, Tier 3 = 5 AP. Save up for big spells. |
| Hit chance | d100: accuracy + DEX x 2, clamped 5-95%. Roll ≤ 5 = critical. |
| Advantage | Flanking, high ground, stunned or exposed target. Disadvantage: uphill, enemy adjacent to an archer. |
| Defense | Two pools: Physical Armor and Magic Barrier soak damage first, then HP. |
| Status build-up | Damage fills an impact pool. Each 12% of max HP = one Armor Shred / Fracture stack (cap 7). |
| Reactions | Leaving melee reach triggers an opportunity attack (costs the reactor's AP). |
| Spells | Multi-step aiming (unit, tile, direction, path, fork). Live hover preview of every hit. |
| Skills | Disciplines with ranks. No class lock: any unit with the ranks can learn a skill. |

**Seamless combat**: no scene swap. Camera pushes in; attacks play on the live tiles (melee lunge, arrow arc, bolt, burst) with hit-stop, shake and floating numbers.

---

## 4. Between fights

| Screen | Purpose |
|---|---|
| **Spoils** | Gold + rolled gear (rarity coloured), straight to the bag. Equip from here. |
| **Shop** | Gear, potions, dice items. Recruit offers on hub and shop (cap 5 units). |
| **Campfire** | Rest heals 40% max HP and refills flasks. |

<img src="img/05_reward.png" width="300"> <img src="img/06_shop.png" width="380"> <img src="img/07_campfire.png" width="270">

**Gear**: slots (head, torso, legs, brace, rings, one / two-handed weapons). Items have rarity (Common, Uncommon, Rare...), damage dice or armor / barrier, and stat requirements.

---

## 5. End of run

<img src="img/08_victory.png" width="300"> <img src="img/09_defeat.png" width="300">

Summary: seed, rooms cleared, gold, gear per unit, the reason the run ended. **New Run** starts over.

---

## 6. Theme

- **Setting**: floating highland island, tabletop miniature diorama. Mesas with ruined castles, river valleys, lavender groves, a village basin.
- **Palette**: pastel but readable. Mint-to-pine greens, lavender / pink blossom, peach clay cliffs, grey stone ruins, tan roads, light-blue water. Single biome on the island; battles use plains / forest / ridge.
- **Look**: voxel terrain, axis-aligned roads with stairs and bridges, waterfalls off the rim, dark roots under the island, soft beige-white sky, fog clouds.
- **Characters**: chunky pixel sprites in a handheld (GBC-style) look; goblins, orcs, orc warlord.
- **Castle finale**: generated on a terraced mountain, 6 elite wards on 3 layers, boss on the summit, facing the player's start.

---

## 7. UI design

One consistent style everywhere:

- **Frame**: white panel, double ink border (`ui/theme/gbc_frame.png`), sage-grey background on menus.
- **Font**: all-caps pixel font. Black ink text, blue for allies / info, green / blue for rarity, red for danger.
- **Dividers**: thin ink line with diamond end caps.
- **Buttons**: flat, ink-bordered. Grey = unavailable. No bevels.
- **Map HUD**: party cards (HP, Barrier, Armor) + run strip (round, roll, steps, flasks, Sigils, gold, toggles). Encounter cards at the bottom for every choice.
- **Battle HUD**: turn order strip, unit card, hotbar with AP tab, move tab, gear slots, weapon actions, spells, End Turn.

---

## Known gaps

- Forest has no **small** maps (`scenes/maps/forest/` holds only `medium`); small forest fights fall back to a medium map.
- Balance: in simulations the boss is rarely killed and the castle is too hard.
