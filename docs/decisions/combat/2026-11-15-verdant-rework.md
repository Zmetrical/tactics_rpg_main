# Verdant rework (Thornweaver, Mender): decisions

The owner replaced the Thornweaver and Mender kits on 2026-11-15 (`docs/backlog/thornweaver_skills.md` and `docs/backlog/mender_skills.md`, "Rework"). Built the same day. The owner gave the numbers of the full rows; the one-line ideas' numbers and the readings are Claude's, approved by the owner. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| One-line ideas (owner) | Variants are rules of their parent: Vine Reel (Reaching Vine), Double Leash (Leash), Acid Pitcher (Pitcher Bloom), Heal Link (Kindred Link). Mass Sprout, Rescue Vine, Bramble Bloom, Overgrowth and Parasite Seed are skills | | |
| Personal and role skills (owner) | Replaced: Mor's Seed Spit for Thorn Touch, Lume's Dewdrop for Soft Mend, Swift Bloom for Battle Hymn as the Divine role's Instant | | |
| War Priest (owner) | Kindred Link and Grasping Roots in place of Triage and Snag | | |
| Thorn Burst (owner) | Kept, so Mirror Thorn can echo it | | |
| Engine | `SkillDef.verdant`, run by `Battle._use_verdant`. Seeds, Sap, Leashes, Taproot marks and Sprout's beams are board objects. Pitcher Bloom and Cocoon share one hold: the unit is moved off the board and loses its turns | | |
| Off the board | A held unit stands on no tile, so nothing reaches it. If its holder falls it is put down on the nearest free tile. A boss in the pitcher is spat out after its first turn there | | |
| Sprout | Fires on its own when it fits (its AP and Energy), like Return Gust: when you damage an enemy near your Seeds, or push or pull one there. Using it by hand is refused | A hit can't wait for a prompt | The player wants to choose |
| "Its walk ends" | Walk cut: its next walk stops after one tile, until its turn ends | A hit lands between walks | |
| Seeds | Not hit by attacks; they go when used or when their ticks run out | | |
| Reaching Vine | Its line runs from you toward the aim. Across your Sap, the enemies on the line up to the Sap slide on, then you land at the Sap (or the last free tile before it). Otherwise you are reeled to the tile before the farthest enemy hit | | |
| Mirror Thorn | Hedge Line and Bramble Patch: the same shape again from the ally's tile, joining your channel. Thorn Burst: the burst again round the ally's matching tile, at half. 1 AP more, once | | |
| Overgrowth | Spreads onto empty tiles only, 1 / 2 / 3 tiles by tier | | |
| Kindred Link | +2 Armor (the game's word for AC) as Armor Up for 2 turns. Heal Link heals the linked ally for half of your other heals, rounded up | | |
| Leaf Leap | The pulled ally is the nearest within 3 that isn't already beside you | | |
| Grove Drift | The whole Grove shifts by the offset from its first tile to the aim | | |
| Swift Bloom | 2 AP like the other role Instants. The AI scores a healing Instant by the HP it gives | | |
| Tests changed | `reaction_test`'s Battle Hymn checks use Swift Bloom, and its reaction chain uses a test-built buff Instant; `surface_test`'s Triage and Purge checks use Kindred Link | | |
| Cooldowns (owner) | Leash, Mirror Thorn, Taproot, Sap Blob, Reaching Vine, Overgrowth, Parasite Seed, Burrow Step, Kindred Link, Leaf Leap and Grove Drift at 2, not 3, so the catalog's average stays under the 2.3 `energy_economy_test` allows. The 4s (Pitcher Bloom, Cocoon, Moonglow, Harvest) stay | It was 2.342 | Later archetypes push the average up again |

## Later
- 2026-11-17: Sapling cut (owner: "REMOVE SAPLING SKILL").
