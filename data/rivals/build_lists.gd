extends RefCounted
## What a rival buys, in order, for each class (docs/inventory/itemization.md "Enemies and rivals"). At a shop a rival buys
## the next affordable step for each member (BoardAI.buy_next); an upgrade buys its missing parts and combines. Each list
## ends in one artifact, which only the party's first member buys. Steps name only items that exist today: Task 16 of
## docs/superpowers/plans/2026-11-05-itemization.md rewrites them with the full catalog.

const D := "res://data/items/"

## A piece with armor or barrier comes first, so the first buy always counts; the weapon upgrade second; the artifact's parts, then the
## artifact, last, so a rival saves up through steps it can use on the way.
const FOR_CLASS: Dictionary = {
	&"fighter": [D + "iron_greaves.tres", D + "bastard_sword.tres", D + "steel_plate.tres", D + "iron_helm.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"knight": [D + "iron_greaves.tres", D + "bastard_sword.tres", D + "steel_plate.tres", D + "iron_helm.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"champion": [D + "iron_greaves.tres", D + "greataxe.tres", D + "steel_plate.tres", D + "iron_helm.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"scout": [D + "leather_brace.tres", D + "longbow.tres", D + "boots_of_haste.tres", D + "iron_helm.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"assassin": [D + "leather_brace.tres", D + "stiletto.tres", D + "boots_of_haste.tres", D + "iron_helm.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"marksman": [D + "iron_greaves.tres", D + "arbalest.tres", D + "steel_plate.tres", D + "iron_helm.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"mage": [D + "jade_ring.tres", D + "swift_staff.tres", D + "silver_ring.tres", D + "copper_ring.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"battlemage": [D + "iron_greaves.tres", D + "swift_staff.tres", D + "steel_plate.tres", D + "iron_helm.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"stormcaller": [D + "jade_ring.tres", D + "swift_staff.tres", D + "silver_ring.tres", D + "copper_ring.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"acolyte": [D + "jade_ring.tres", D + "war_hammer.tres", D + "silver_ring.tres", D + "copper_ring.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"druid": [D + "jade_ring.tres", D + "war_hammer.tres", D + "silver_ring.tres", D + "copper_ring.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
	&"war_priest": [D + "iron_greaves.tres", D + "war_hammer.tres", D + "steel_plate.tres", D + "iron_helm.tres", D + "sun_amulet.tres", D + "warded_cloak.tres", D + "last_light.tres"],
}
