extends RefCounted
## What a rival buys, in order, for each class (docs/inventory/itemization.md "Enemies and rivals"). At a shop a rival buys
## the next affordable step for each member (BoardAI.buy_next); an upgrade buys its missing parts and combines. Each list
## ends in one artifact, which only the party's first member buys. A weapon step is bought only when it hits harder than
## the Primary. A piece with armor or barrier comes first, so the first buy always counts.

const D := "res://data/items/"

const FOR_CLASS: Dictionary = {
	&"fighter": [D + "iron_plates.tres", D + "bastard_sword.tres", D + "chain_shirt.tres", D + "bastion_coat.tres", D + "hearty_belt.tres", D + "giants_heart.tres", D + "warband_bracer.tres", D + "gravewarden_plate.tres"],
	&"knight": [D + "iron_plates.tres", D + "bastard_sword.tres", D + "chain_shirt.tres", D + "bastion_coat.tres", D + "hearty_belt.tres", D + "giants_heart.tres", D + "warband_bracer.tres", D + "gravewarden_plate.tres"],
	&"champion": [D + "iron_plates.tres", D + "greataxe.tres", D + "chain_shirt.tres", D + "bastion_coat.tres", D + "hearty_belt.tres", D + "giants_heart.tres", D + "warband_bracer.tres", D + "gravewarden_plate.tres"],
	&"scout": [D + "iron_plates.tres", D + "longbow.tres", D + "fox_slippers.tres", D + "skirmisher_band.tres", D + "stout_boots.tres", D + "marching_boots.tres", D + "dodgers_leathers.tres", D + "deserters_boots.tres"],
	&"assassin": [D + "iron_plates.tres", D + "stiletto.tres", D + "fox_slippers.tres", D + "skirmisher_band.tres", D + "stout_boots.tres", D + "marching_boots.tres", D + "dodgers_leathers.tres", D + "deserters_boots.tres"],
	&"marksman": [D + "iron_plates.tres", D + "arbalest.tres", D + "fox_slippers.tres", D + "skirmisher_band.tres", D + "stout_boots.tres", D + "marching_boots.tres", D + "dodgers_leathers.tres", D + "deserters_boots.tres"],
	&"mage": [D + "warding_thread.tres", D + "tidal_rod.tres", D + "scribes_quill.tres", D + "scholars_band.tres", D + "silk_mantle.tres", D + "warded_mantle.tres", D + "frostglass_wand.tres", D + "winters_crown.tres"],
	&"battlemage": [D + "warding_thread.tres", D + "cinder_rod.tres", D + "scribes_quill.tres", D + "scholars_band.tres", D + "silk_mantle.tres", D + "warded_mantle.tres", D + "frostglass_wand.tres", D + "winters_crown.tres"],
	&"stormcaller": [D + "warding_thread.tres", D + "swift_staff.tres", D + "scribes_quill.tres", D + "scholars_band.tres", D + "silk_mantle.tres", D + "warded_mantle.tres", D + "frostglass_wand.tres", D + "winters_crown.tres"],
	&"acolyte": [D + "warding_thread.tres", D + "war_hammer.tres", D + "hearty_belt.tres", D + "menders_censer.tres", D + "silk_mantle.tres", D + "ward_banner.tres", D + "last_light.tres"],
	&"druid": [D + "warding_thread.tres", D + "briar_rod.tres", D + "hearty_belt.tres", D + "menders_censer.tres", D + "silk_mantle.tres", D + "ward_banner.tres", D + "last_light.tres"],
	&"war_priest": [D + "warding_thread.tres", D + "war_hammer.tres", D + "hearty_belt.tres", D + "menders_censer.tres", D + "silk_mantle.tres", D + "ward_banner.tres", D + "last_light.tres"],
}
