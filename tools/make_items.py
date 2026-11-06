"""Writes the item catalog of docs/inventory/itemization.md ("Catalog") as data/items/*.tres, the actives as
data/abilities/items/*.tres, and the new weapon tiers' attacks as data/abilities/*.tres. Safe to rerun: every file it
owns is rewritten whole. Run from anywhere:  python tools/make_items.py

Prices are totals, as in the spec. An upgrade lists its parts and its combine fee; the tool checks that the parts plus
the fee make the stated total, and stops on any mismatch before writing. Old items the catalog replaces are kept for
the units, events and tests that still name them, with their shop category cleared (NONE: never sold, never a card).

It also writes the starting kits in KITS into data/units/*.tres. Items have no icon: the UI shows their name.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ITEMS = "data/items"
ABIL = "data/abilities"
ITEM_ABIL = "data/abilities/items"

CAT = {"CONSUMABLE": 1, "ATTRIBUTE": 2, "EQUIPMENT": 3, "MISC": 4, "ACCESSORY": 5, "SUPPORT": 6, "MAGICAL": 7,
       "ARMOR": 8, "WEAPONS": 9, "ARTIFACT": 10, "CURSED": 11, "WEAPON_LINE": 12}
MAIN, CONSUMABLE, WEAPON = 1, 7, 0

# --- actives -------------------------------------------------------------------------------------------------------

def act(effect, amount=0, ap=1.0, cd=0, rng=0, radius=0, surface="", once=False):
    return {"effect": effect, "amount": amount, "ap": ap, "cd": cd, "range": rng, "radius": radius, "surface": surface, "once": once}

def aim_text(a):
    e, r, rad = a["effect"], a["range"], a["radius"]
    if e in ("gain_pip", "still", "reflect", "haste_walk", "spend_charges", "lifesteal_up"):
        return "Target: yourself."
    if e in ("heal", "restore_armor", "restore_barrier", "rally_ap", "cleanse", "obscure"):
        if rad > 0:
            return "Target: allies within %d of you." % rad if r == 0 else "Target: a tile within %d; allies within %d of it." % (r, rad)
        return "Target: yourself." if r == 0 else "Target: an ally within %d." % r
    if e == "rescue":
        return "Target: a Down ally within %d." % r
    if e == "push":
        return "Target: a unit in a straight line within %d." % r
    if e == "silence_save":
        return "Target: an enemy within %d." % r
    if e == "place_surface":
        return "Target: a tile within %d." % r if r > 0 else "Target: around you, radius %d." % rad
    return ""

# --- passives ------------------------------------------------------------------------------------------------------

def pas(pid, amount=0.0, radius=0, every=0, max_charges=0, surface=""):
    return {"id": pid, "amount": amount, "radius": radius, "every": every, "max_charges": max_charges, "surface": surface}

# --- rows: (file, name, category, price, stats, passives, active, extra fields, flavor) ------------------------------
# A basic's price is a number; an upgrade's is (["part file", ...], combine fee, stated total).

ROWS = [
    # Consumables
    ("healing_draught", "Healing Draught", "CONSUMABLE", 15, {}, [], act("heal", 10), {}, "Bitter, red, and better than nothing."),
    ("patch_kit", "Patch Kit", "CONSUMABLE", 15, {}, [], act("restore_armor", 8), {}, "Rivets, cord and a hammer the size of a thumb."),
    ("warding_chalk", "Warding Chalk", "CONSUMABLE", 15, {}, [], act("restore_barrier", 8), {}, "Draw the circle. Step inside. Breathe."),
    ("spark_vial", "Spark Vial", "CONSUMABLE", 25, {}, [], act("gain_pip", 1), {}, "It hums against the teeth."),
    ("smelling_salts", "Smelling Salts", "CONSUMABLE", 20, {}, [], act("cleanse", 1), {}, "One sniff and the world is loud again."),
    ("oil_flask", "Oil Flask", "CONSUMABLE", 15, {}, [], act("place_surface", rng=4, radius=1, surface="oil"), {}, "Lamp oil, mostly. The smell says otherwise."),
    ("water_skin", "Water Skin", "CONSUMABLE", 10, {}, [], act("place_surface", rng=4, radius=1, surface="water"), {}, "Stream water, carried a long way."),
    ("smoke_pot", "Smoke Pot", "CONSUMABLE", 20, {}, [], act("place_surface", rng=4, radius=1, surface="smoke"), {}, "Clay, pitch, and wet straw."),
    ("fire_pot", "Fire Pot", "CONSUMABLE", 25, {}, [], act("place_surface", rng=4, surface="fire"), {}, "Sealed with wax. Throw it far."),
    # Attributes
    ("pilgrims_token", "Pilgrim's Token", "ATTRIBUTE", 12, {"hp_bonus": 2, "physical_armor": 1, "magic_barrier": 1}, [], None, {}, "Pressed tin from a shrine nobody visits now."),
    ("bull_gauntlet", "Bull Gauntlet", "ATTRIBUTE", 30, {"str_bonus": 1}, [], None, {}, "Stitched for a hand broader than yours."),
    ("fox_slippers", "Fox Slippers", "ATTRIBUTE", 30, {"dex_bonus": 1}, [], None, {}, "Soft soles. Quiet floors."),
    ("ox_belt", "Ox Belt", "ATTRIBUTE", 30, {"con_bonus": 1}, [], None, {}, "Thick enough to stop a knife, nearly."),
    ("scribes_quill", "Scribe's Quill", "ATTRIBUTE", 30, {"int_bonus": 1}, [], None, {}, "Its last owner copied laws for forty years."),
    ("owl_feather", "Owl Feather", "ATTRIBUTE", 30, {"wis_bonus": 1}, [], None, {}, "Found at a crossroads, at dusk."),
    # Equipment
    ("whetstone", "Whetstone", "EQUIPMENT", 25, {"damage_flat": 1}, [], None, {}, "Worn into a saddle by ten thousand edges."),
    ("war_pick_head", "War Pick Head", "EQUIPMENT", 50, {"damage_flat": 2}, [], None, {}, "Lashed to anything, it makes it worse to be hit by."),
    ("iron_plates", "Iron Plates", "EQUIPMENT", 25, {"physical_armor": 4}, [], None, {}, "Laced under a tabard. Heavy, honest."),
    ("chain_shirt", "Chain Shirt", "EQUIPMENT", 50, {"physical_armor": 8}, [], None, {}, "Every ring closed by hand."),
    ("warding_thread", "Warding Thread", "EQUIPMENT", 25, {"magic_barrier": 4}, [], None, {}, "Blue thread, knotted in a pattern older than the town."),
    ("silk_mantle", "Silk Mantle", "EQUIPMENT", 50, {"magic_barrier": 8}, [], None, {}, "Spells slide off silk. So the saying goes."),
    ("hearty_belt", "Hearty Belt", "EQUIPMENT", 25, {"hp_bonus": 6}, [], None, {}, "Let out twice, by the look of it."),
    ("stout_boots", "Stout Boots", "EQUIPMENT", 40, {"move_bonus": 1}, [], None, {}, "Hobnailed, resoled, and still walking."),
    ("climbing_hooks", "Climbing Hooks", "EQUIPMENT", 20, {"jump_bonus": 1}, [], None, {}, "For walls, cliffs, and the odd window."),
    ("round_shield", "Round Shield", "EQUIPMENT", 45, {"physical_armor": 6, "ac_bonus": 1}, [], None, {"off_hand_kind": "shield"}, "Limewood and hide. The boss is dented."),
    ("field_primer", "Field Primer", "EQUIPMENT", 45, {"memory_bonus": 1, "magic_barrier": 2}, [], None, {"off_hand_kind": "tome"}, "Twelve spells, three of them spelled right."),
    # Miscellaneous
    ("quick_ring", "Quick Ring", "MISC", 30, {"spd_bonus": 1}, [], None, {}, "Light as a fingernail."),
    ("breath_charm", "Breath Charm", "MISC", 60, {"ap_max_bonus": 1.0}, [], None, {}, "A reed whistle that makes no sound."),
    ("mind_knot", "Mind Knot", "MISC", 45, {"memory_bonus": 1}, [], None, {}, "Tie it, and remember why."),
    ("mending_moss", "Mending Moss", "MISC", 25, {"hp_regen": 1}, [], None, {}, "Packed in a tin. Keep it damp."),
    ("scrap_kit", "Scrap Kit", "MISC", 25, {"armor_regen": 1}, [], None, {}, "Spare links, a pick, and patience."),
    ("ward_pebble", "Ward Pebble", "MISC", 25, {"barrier_regen": 1}, [], None, {}, "Warm in the hand on cold nights."),
    ("focus_lens", "Focus Lens", "MISC", 25, {"charge_bonus": 0.1}, [], None, {}, "Ground glass in a brass ring."),
    ("steady_grip", "Steady Grip", "MISC", 30, {"accuracy_bonus": 5}, [], None, {}, "Wrapped leather, dark with old sweat."),
    ("hide_patch", "Hide Patch", "MISC", 30, {"physical_resist": 0.05}, [], None, {}, "Boar hide, sewn over the heart."),
    ("salt_charm", "Salt Charm", "MISC", 30, {"magic_resist": 0.05}, [], None, {}, "A pinch of sea salt in a cloth bag."),
    ("tally_stick", "Tally Stick", "MISC", 30, {}, [pas("charge_on_enemy_skill", 1.0, radius=3, max_charges=6)], act("spend_charges", 1, cd=3), {}, "A notch for every spell it has heard."),
    # Accessories
    ("warband_bracer", "Warband Bracer", "ACCESSORY", (["bull_gauntlet", "pilgrims_token"], 18, 60), {"str_bonus": 1, "hp_bonus": 4, "damage_flat": 1}, [], None, {}, "The warband's mark, burned into the strap."),
    ("skirmisher_band", "Skirmisher Band", "ACCESSORY", (["fox_slippers", "pilgrims_token"], 18, 60), {"dex_bonus": 1, "hp_bonus": 4, "accuracy_bonus": 5}, [], None, {}, "Worn by those who strike and are gone."),
    ("scholars_band", "Scholar's Band", "ACCESSORY", (["scribes_quill", "pilgrims_token"], 18, 60), {"int_bonus": 1, "magic_barrier": 4, "charge_bonus": 0.05}, [], None, {}, "Ink-stained, and proud of it."),
    ("ox_hide_cord", "Ox-Hide Cord", "ACCESSORY", (["ox_belt", "pilgrims_token"], 18, 60), {"con_bonus": 1, "hp_bonus": 8}, [], None, {}, "A drover's knot that never slips."),
    ("vigil_band", "Vigil Band", "ACCESSORY", (["owl_feather", "pilgrims_token"], 18, 60), {"wis_bonus": 1, "magic_barrier": 4, "barrier_regen": 1}, [], None, {}, "For those who keep the night watch."),
    ("tally_rod", "Tally Rod", "ACCESSORY", (["tally_stick", "pilgrims_token", "pilgrims_token"], 16, 70), {"hp_bonus": 4}, [pas("charge_on_enemy_skill", 1.0, radius=3, max_charges=10)], act("spend_charges", 1, cd=3), {}, "Every notch filled, and room cut for more."),
    ("marching_boots", "Marching Boots", "ACCESSORY", (["stout_boots", "hearty_belt"], 25, 90), {"move_bonus": 1, "hp_bonus": 6}, [], act("haste_walk", 2, cd=3), {}, "Thirty miles a day, and the drummer behind."),
    ("ironshod_greaves", "Ironshod Greaves", "ACCESSORY", (["stout_boots", "iron_plates"], 25, 90), {"move_bonus": 1, "physical_armor": 6}, [], None, {}, "Loud on stone. Nobody argues."),
    # Support
    ("menders_censer", "Mender's Censer", "SUPPORT", (["mending_moss", "hearty_belt"], 50, 100), {"hp_bonus": 4}, [pas("aura_hp_regen", 1.0, radius=2)], act("heal", 6, ap=2.0, cd=4, radius=2), {}, "Its smoke smells of pine and clean bandages."),
    ("ward_banner", "Ward Banner", "SUPPORT", (["ward_pebble", "silk_mantle"], 55, 130), {"magic_barrier": 4}, [pas("aura_magic_resist", 0.05, radius=2)], act("restore_barrier", 6, cd=4, radius=2), {}, "Blue cloth on an ash pole, sewn with old words."),
    ("war_standard", "War Standard", "SUPPORT", (["scrap_kit", "chain_shirt"], 55, 130), {"physical_armor": 4}, [pas("aura_physical_resist", 0.05, radius=2)], act("restore_armor", 6, cd=4, radius=2), {}, "Plant it. Hold the line around it."),
    ("rally_horn", "Rally Horn", "SUPPORT", (["breath_charm", "quick_ring"], 50, 140), {"spd_bonus": 1}, [], act("rally_ap", 1, cd=4, radius=2), {}, "One long note, and tired legs remember."),
    ("silver_bell", "Silver Bell", "SUPPORT", (["owl_feather", "ward_pebble"], 55, 110), {"wis_bonus": 1}, [], act("cleanse", 0, cd=3, rng=3), {}, "Its note clears the head like cold water."),
    ("veil_cloak", "Veil Cloak", "SUPPORT", (["silk_mantle", "fox_slippers"], 50, 130), {"dex_bonus": 1, "magic_barrier": 4}, [], act("obscure", 1, cd=4, rng=4), {}, "Grey as fog, and as hard to hold."),
    # Magical
    ("gale_rod", "Gale Rod", "MAGICAL", (["focus_lens", "scribes_quill"], 65, 120), {"int_bonus": 1}, [], act("push", 2, cd=3, rng=4), {}, "Point it, and the wind takes an interest."),
    ("hush_censer", "Hush Censer", "MAGICAL", (["owl_feather", "warding_thread"], 95, 150), {"wis_bonus": 1, "magic_barrier": 4}, [], act("silence_save", 1, ap=2.0, cd=4, rng=4), {}, "Temple incense. Even the birds go quiet."),
    ("stillheart_sigil", "Stillheart Sigil", "MAGICAL", (["ox_belt", "chain_shirt"], 100, 180), {"con_bonus": 1, "physical_armor": 4}, [], act("still", cd=4), {}, "Press it to the chest. The heart slows."),
    ("memory_codex", "Memory Codex", "MAGICAL", (["mind_knot", "scribes_quill", "pilgrims_token"], 93, 180), {"memory_bonus": 1, "int_bonus": 1}, [pas("tier_discount", 1.0)], None, {}, "Every page in a different hand."),
    ("sages_lens", "Sage's Lens", "MAGICAL", (["scribes_quill", "scribes_quill", "focus_lens"], 55, 140), {"int_bonus": 2, "charge_bonus": 0.15}, [], None, {}, "Through it, a spell's shape is plain."),
    ("cinder_wand", "Cinder Wand", "MAGICAL", (["focus_lens", "whetstone"], 70, 120), {"damage_flat": 1}, [], act("place_surface", cd=3, rng=4, surface="fire"), {}, "Charred at the tip, warm to the end."),
    ("frostglass_wand", "Frostglass Wand", "MAGICAL", (["focus_lens", "warding_thread"], 70, 120), {"magic_barrier": 2}, [], act("place_surface", cd=3, rng=4, radius=1, surface="ice"), {}, "Clear as a winter pond, and as cold."),
    ("thornroot_wand", "Thornroot Wand", "MAGICAL", (["focus_lens", "hearty_belt"], 70, 120), {"hp_bonus": 3}, [], act("place_surface", cd=3, rng=4, radius=1, surface="brambles"), {}, "Still putting out shoots."),
    # Armor
    ("bastion_coat", "Bastion Coat", "ARMOR", (["chain_shirt", "iron_plates"], 45, 120), {"physical_armor": 14, "physical_resist": 0.05}, [], None, {}, "Mail over plate over padding. Hot in summer."),
    ("spined_mail", "Spined Mail", "ARMOR", (["chain_shirt", "whetstone"], 55, 130), {"physical_armor": 8}, [], act("reflect", 30, cd=3), {}, "Every ring filed to a point."),
    ("wardens_shield", "Warden's Shield", "ARMOR", (["round_shield", "scrap_kit"], 60, 130), {"physical_armor": 10, "ac_bonus": 1}, [pas("first_hit_less", 3.0)], None, {"off_hand_kind": "shield"}, "Banded oak. The warden's last post held."),
    ("warded_mantle", "Warded Mantle", "ARMOR", (["silk_mantle", "salt_charm"], 50, 130), {"magic_barrier": 10, "magic_resist": 0.1}, [], None, {}, "Salt sewn into the hem."),
    ("dodgers_leathers", "Dodger's Leathers", "ARMOR", (["fox_slippers", "hide_patch"], 60, 120), {"dex_bonus": 1, "ac_bonus": 2}, [], None, {}, "Cut close. Nothing to grab."),
    ("giants_heart", "Giant's Heart", "ARMOR", (["hearty_belt", "hearty_belt", "ox_belt"], 80, 160), {"hp_bonus": 16, "con_bonus": 1, "hp_regen": 2}, [], None, {}, "A stone that beats, slowly, in the dark."),
    ("warded_tome", "Warded Tome", "ARMOR", (["field_primer", "silk_mantle"], 45, 140), {"memory_bonus": 1, "magic_barrier": 10}, [], None, {"off_hand_kind": "tome"}, "Bound in silk, shut with a silver clasp."),
    # Weapons (main slot)
    ("reavers_brand", "Reaver's Brand", "WEAPONS", (["war_pick_head", "bull_gauntlet"], 60, 140), {"str_bonus": 1, "damage_flat": 3}, [], None, {}, "Raiders wore it on the arm they swung with."),
    ("rust_talisman", "Rust Talisman", "WEAPONS", (["war_pick_head", "hide_patch"], 70, 150), {"damage_flat": 2}, [pas("resist_down_on_hit", 0.05, every=2, max_charges=3)], None, {}, "Iron flakes off at its touch."),
    ("breaker_charm", "Breaker Charm", "WEAPONS", (["war_pick_head", "steady_grip"], 70, 150), {"damage_flat": 2}, [pas("slow_every_n", 1.0, every=3)], None, {}, "Knuckle bones on a cord."),
    ("keen_edge", "Keen Edge", "WEAPONS", (["war_pick_head", "steady_grip"], 90, 170), {"damage_flat": 2, "crit_range": 1}, [], None, {}, "Honed on the stone of a ruined chapel."),
    ("hunters_eye", "Hunter's Eye", "WEAPONS", (["steady_grip", "fox_slippers"], 80, 140), {"dex_bonus": 1, "accuracy_bonus": 10}, [pas("ignore_obscured")], None, {}, "A hawk's eye set in amber."),
    ("leech_knot", "Leech Knot", "WEAPONS", (["whetstone", "mending_moss"], 80, 130), {"damage_flat": 1}, [pas("lifesteal", 0.2)], None, {}, "Dark red cord. It is never dry."),
    ("ripper_hook", "Ripper Hook", "WEAPONS", (["whetstone", "steady_grip"], 75, 130), {"damage_flat": 1}, [pas("shred_first_hit", 1.0)], None, {}, "A meat hook, sharpened on both sides."),
    # Artifacts
    ("gravewarden_plate", "Gravewarden Plate", "ARTIFACT", (["bastion_coat", "giants_heart"], 120, 400), {"physical_armor": 24, "hp_bonus": 12, "physical_resist": 0.15, "move_bonus": -1}, [pas("first_hit_no_shred")], None, {}, "Forged for the keeper of the old barrow. It kept him."),
    ("last_light", "Last Light", "ARTIFACT", (["ward_banner", "menders_censer"], 170, 400), {"ap_max_bonus": 1.0, "magic_barrier": 8}, [pas("aura_hp_regen", 1.0, radius=2)], act("rescue", ap=2.0, rng=3, once=True), {}, "A lantern from the last watchtower to fall. Its wick was never trimmed."),
    ("the_hollow_thought", "The Hollow Thought", "ARTIFACT", (["memory_codex", "sages_lens"], 130, 450), {"memory_bonus": 2, "int_bonus": 2, "hp_bonus": -5}, [pas("tier_discount", 1.0)], None, {}, "A skull of glass. Something thinks in it."),
    ("deserters_boots", "Deserter's Boots", "ARTIFACT", (["marching_boots", "dodgers_leathers"], 140, 350), {"move_bonus": 2, "dex_bonus": 1, "ac_bonus": -1}, [pas("no_opportunity")], None, {}, "They have left more battles than most men have seen."),
    ("bloodwake", "Bloodwake", "ARTIFACT", (["leech_knot", "reavers_brand"], 130, 400), {"str_bonus": 1, "damage_flat": 4}, [pas("lifesteal", 0.3)], act("lifesteal_up", 2, cd=4), {}, "The blade is clean. The hand that holds it is not."),
    ("winters_crown", "Winter's Crown", "ARTIFACT", (["frostglass_wand", "warded_mantle"], 150, 400), {"magic_barrier": 12, "int_bonus": 1, "magic_resist": 0.1}, [pas("aura_enemy_slow", 1.0, radius=2)], act("place_surface", ap=2.0, cd=4, rng=0, radius=2, surface="water"), {}, "Frost forms on it in high summer."),
    # Weapon-variant tier 3 (item_design.md rule 5): one passive each, read by scripts/battle/weapon_variants.gd per wielded weapon
    ("fury_engine", "Focus Engine", "ARTIFACT", (["reavers_brand", "keen_edge"], 90, 400), {"str_bonus": 1, "damage_flat": 3, "crit_range": 1}, [pas("fury_engine")], None, {}, "Every blow winds it tighter."),
    ("reapers_meter", "Reaper's Meter", "ARTIFACT", (["hunters_eye", "ripper_hook"], 130, 400), {"dex_bonus": 1, "accuracy_bonus": 5, "damage_flat": 1}, [pas("reapers_meter")], None, {}, "A tally of notches, kept in the open."),
    ("stormcoil", "Stormcoil", "ARTIFACT", (["rust_talisman", "cinder_wand"], 130, 400), {"dex_bonus": 1, "damage_flat": 2}, [pas("stormcoil")], None, {}, "Copper wound round a nail. It bites the hand on cold days."),
    ("ember_edge", "Ember Edge", "ARTIFACT", (["skirmisher_band", "memory_codex"], 160, 400), {"dex_bonus": 1, "int_bonus": 1, "memory_bonus": 1, "accuracy_bonus": 5}, [pas("ember_edge")], None, {}, "A spell leaves a spark. The blade finds it."),
    ("twinstrike_bracer", "Twinstrike Bracer", "ARTIFACT", (["marching_boots", "breaker_charm"], 160, 400), {"move_bonus": 1, "damage_flat": 2}, [pas("twinstrike")], None, {}, "The arm swings twice before the mind does."),
    ("cleaver_teeth", "Cleaver Teeth", "ARTIFACT", (["spined_mail", "rust_talisman"], 120, 400), {"physical_armor": 8, "damage_flat": 2}, [pas("cleaver_teeth")], None, {}, "A jaw of hooks along the haft."),
    ("radiant_brazier", "Radiant Brazier", "ARTIFACT", (["bastion_coat", "cinder_wand"], 160, 400), {"physical_armor": 14, "damage_flat": 1}, [pas("radiant_brazier")], None, {}, "It is never lit. It is never cold."),
    ("sundering_chain", "Sundering Chain", "ARTIFACT", (["stillheart_sigil", "breaker_charm"], 70, 400), {"con_bonus": 1, "physical_armor": 4, "damage_flat": 2}, [pas("sundering_chain")], None, {}, "Each link was a buckle once."),
    ("spellsurge_crown", "Spellsurge Crown", "ARTIFACT", (["sages_lens", "gale_rod"], 140, 400), {"int_bonus": 2, "charge_bonus": 0.15}, [pas("spellsurge_crown")], None, {}, "Wearing it, the air tastes of lightning."),
    ("anvil_plate", "Anvil Plate", "ARTIFACT", (["bastion_coat", "rust_talisman"], 130, 400), {"physical_armor": 14, "damage_flat": 1}, [pas("anvil_plate")], None, {}, "Struck so often it rings when you breathe."),
    ("challengers_mark", "Challenger's Mark", "ARTIFACT", (["wardens_shield", "hunters_eye"], 130, 400), {"physical_armor": 10, "ac_bonus": 1, "dex_bonus": 1, "accuracy_bonus": 10}, [pas("challengers_mark")], None, {"off_hand_kind": "shield"}, "A red hand painted on the boss. They always look."),
    ("rampart_ledger", "Rampart Ledger", "ARTIFACT", (["ironshod_greaves", "war_standard"], 180, 400), {"move_bonus": 1, "physical_armor": 10}, [pas("rampart_ledger")], None, {}, "Every enemy that stood close is written in it."),
    ("spite_plate", "Spite Plate", "ARTIFACT", (["spined_mail", "ripper_hook"], 140, 400), {"physical_armor": 8, "damage_flat": 1, "move_bonus": -1}, [pas("spite_plate")], None, {}, "The hooks face outward. Mostly."),
    ("standfast_greaves", "Standfast Greaves", "ARTIFACT", (["ironshod_greaves", "stillheart_sigil"], 130, 400), {"con_bonus": 1, "physical_armor": 10, "move_bonus": -1}, [pas("standfast_greaves")], None, {}, "Heavy enough to plant a flag in."),
    ("guardians_pledge", "Guardian's Pledge", "ARTIFACT", (["wardens_shield", "spined_mail"], 140, 400), {"physical_armor": 12, "ac_bonus": 1}, [pas("guardians_pledge")], None, {"off_hand_kind": "shield"}, "Two names are cut into the rim. One is crossed out."),
    ("grudgekeeper", "Grudgekeeper", "ARTIFACT", (["dodgers_leathers", "breaker_charm"], 130, 400), {"dex_bonus": 1, "ac_bonus": 2, "damage_flat": 2}, [pas("grudgekeeper")], None, {}, "It remembers every hand that marked it."),
    ("gatekeepers_chain", "Gatekeeper's Chain", "ARTIFACT", (["ironshod_greaves", "breaker_charm"], 160, 400), {"move_bonus": 1, "physical_armor": 6, "damage_flat": 2}, [pas("gatekeepers_chain")], None, {}, "Once it barred a gate. Now it bars a step."),
    ("lodestone_aegis", "Lodestone Aegis", "ARTIFACT", (["warded_mantle", "ward_banner"], 140, 400), {"magic_barrier": 14, "magic_resist": 0.10}, [pas("lodestone_aegis")], None, {}, "Spells bend toward it like iron to a magnet."),
    ("shieldwall_standard", "Shieldwall Standard", "ARTIFACT", (["war_standard", "rally_horn"], 130, 400), {"physical_armor": 4, "spd_bonus": 1}, [pas("shieldwall_standard")], None, {}, "Where it is planted, the line holds."),
    ("overwound_spring", "Overwound Spring", "ARTIFACT", (["gale_rod", "warded_tome"], 120, 380), {"int_bonus": 1, "memory_bonus": 1, "magic_barrier": 10}, [pas("overwound_spring")], None, {}, "Wound past the click. It hums."),
    ("spillway_cup", "Spillway Cup", "ARTIFACT", (["cinder_wand", "thornroot_wand"], 130, 370), {"damage_flat": 1, "hp_bonus": 3}, [pas("spillway_cup")], None, {}, "It is never quite full and never quite empty."),
    ("smolderglass", "Smolderglass", "ARTIFACT", (["cinder_wand", "sages_lens"], 100, 360), {"int_bonus": 2, "charge_bonus": 0.15, "damage_flat": 1}, [pas("smolderglass")], None, {}, "A coal caught in glass. It never cools."),
    ("longshot_prism", "Longshot Prism", "ARTIFACT", (["gale_rod", "scholars_band", "mind_knot"], 135, 360), {"int_bonus": 2, "memory_bonus": 1, "magic_barrier": 4, "charge_bonus": 0.05}, [pas("longshot_prism")], None, {}, "Look through it and the far hill is close."),
    ("groundreaders_lens", "Groundreader's Lens", "ARTIFACT", (["thornroot_wand", "warded_mantle"], 120, 370), {"magic_barrier": 10, "magic_resist": 0.10, "hp_bonus": 3, "move_bonus": -1}, [pas("groundreaders_lens")], None, {}, "Held low, it shows what the soil remembers."),
    ("reprisal_veil", "Reprisal Veil", "ARTIFACT", (["ward_banner", "vigil_band"], 160, 350), {"magic_barrier": 8, "wis_bonus": 1, "barrier_regen": 1}, [pas("reprisal_veil")], None, {}, "Each spell it stops, it keeps."),
    ("quickwhisper_locket", "Quickwhisper Locket", "ARTIFACT", (["silver_bell", "veil_cloak"], 130, 370), {"dex_bonus": 1, "wis_bonus": 1, "magic_barrier": 8}, [pas("quickwhisper_locket")], None, {}, "It answers before the question ends."),
    ("spectrum_prism", "Spectrum Prism", "ARTIFACT", (["gale_rod", "frostglass_wand", "scholars_band"], 100, 400), {"int_bonus": 2, "magic_barrier": 6, "charge_bonus": 0.05}, [pas("spectrum_prism")], None, {}, "No two faces throw the same colour."),
    ("concord_thurible", "Concord Thurible", "ARTIFACT", (["menders_censer", "silver_bell"], 150, 360), {"wis_bonus": 1, "hp_bonus": 4}, [pas("concord_thurible")], None, {}, "Two can breathe its smoke. Never one."),
    ("shatterbell", "Shatterbell", "ARTIFACT", (["hush_censer", "cinder_wand"], 100, 370), {"wis_bonus": 1, "magic_barrier": 4, "damage_flat": 1}, [pas("shatterbell")], None, {}, "Struck once, every cracked thing nearby answers."),
    ("overflow_phial", "Overflow Phial", "ARTIFACT", (["warded_tome", "tally_rod", "mind_knot"], 125, 380), {"memory_bonus": 2, "magic_barrier": 10, "hp_bonus": 4}, [pas("overflow_phial")], None, {}, "Brimming, and it means to stay that way."),
    ("windstep_boots", "Windstep Boots", "ARTIFACT", (["gale_rod", "veil_cloak"], 120, 370), {"int_bonus": 1, "dex_bonus": 1, "magic_barrier": 4}, [pas("windstep_boots")], None, {}, "The laces are tied with a breath."),
    ("openers_gauntlet", "Opener's Gauntlet", "ARTIFACT", (["veil_cloak", "hunters_eye"], 130, 400), {"dex_bonus": 1, "accuracy_bonus": 5}, [pas("openers_gauntlet")], None, {}, "It never lands the last blow, only the first."),
    ("sandglass_rivet", "Sandglass Rivet", "ARTIFACT", (["rally_horn", "breaker_charm"], 110, 400), {"dex_bonus": 1, "spd_bonus": -1}, [pas("sandglass_rivet")], None, {}, "Struck, the sand inside runs slow."),
    ("wide_chalice", "Wide Chalice", "ARTIFACT", (["ward_banner", "sages_lens"], 130, 400), {"int_bonus": 1, "wis_bonus": 1}, [pas("wide_chalice")], None, {}, "What spills from it knows its friends."),
    ("drovers_crook", "Drover's Crook", "ARTIFACT", (["gale_rod", "hunters_eye"], 140, 400), {"int_bonus": 1, "accuracy_bonus": 5, "move_bonus": -1}, [pas("drovers_crook")], None, {}, "Bent to bring strays home."),
    ("watchmans_lantern", "Watchman's Lantern", "ARTIFACT", (["war_standard", "ward_banner"], 140, 400), {"wis_bonus": 1, "spd_bonus": -1}, [pas("watchmans_lantern")], None, {}, "It flares before the blow, never after."),
    ("hunting_horn", "Hunting Horn", "ARTIFACT", (["rally_horn", "ripper_hook"], 130, 400), {"dex_bonus": 1, "damage_flat": 1}, [pas("hunting_horn")], None, {}, "One note, and every head turns the same way."),
    ("spite_pennant", "Spite Pennant", "ARTIFACT", (["silver_bell", "spined_mail"], 160, 400), {"wis_bonus": 1, "physical_armor": 4, "magic_barrier": -2}, [pas("spite_pennant")], None, {}, "Torn, it only flies higher."),
    ("oathbond_cord", "Oathbond Cord", "ARTIFACT", (["giants_heart", "warded_mantle"], 110, 400), {"con_bonus": 1, "magic_barrier": 4, "physical_armor": -2}, [pas("oathbond_cord")], None, {}, "Two wrists, one knot."),
    ("couriers_satchel", "Courier's Satchel", "ARTIFACT", (["rally_horn", "memory_codex"], 80, 400), {"memory_bonus": 1, "wis_bonus": 1, "spd_bonus": -1}, [pas("couriers_satchel")], None, {}, "Whatever goes in comes out faster."),
]

# --- weapon lines: T2 rods from a T1 staff, and every T3 from its T2 plus War Pick Head --------------------------
# T2 = T1 + 60 (90 in all); T3 = T2 + War Pick Head + 100 (240). A rod's attack is its staff's +1 damage; a T3's is its
# T2's one die size up and +1 damage, plus its effect.
RODS = [
    ("cinder_rod", "Cinder Rod", "ember_staff", "Blackened oak, banded with copper."),
    ("tidal_rod", "Tidal Rod", "quarterstaff", "Driftwood, always faintly damp."),
    ("briar_rod", "Briar Rod", "thorn_staff", "Thorns grow back after every cut."),
    ("quake_rod", "Quake Rod", "stone_staff", "Heavy at the head, like a mason's maul."),
]
T3 = [
    ("oathblade", "Oathblade", "bastard_sword", [pas("advantage_damage", 2.0)], {}, "Sworn on, broken over, sworn on again."),
    ("sentinel_pike", "Sentinel Pike", "halberd", [pas("free_opportunity")], {}, "It has stood at one gate for a hundred years."),
    ("kingsbane", "Kingsbane", "greataxe", [], {"damage_flat": 5, "ap_max_bonus": -1.0}, "Heavier than a crown, and it knows it."),
    ("gravel_maul", "Gravel Maul", "war_hammer", [pas("push_extra", 1.0), pas("bump_damage", 5.0)], {}, "A quarry stone on a quarry handle."),
    ("the_widows_edge", "The Widow's Edge", "stiletto", [], {"damage_flat": 4, "hp_bonus": -6}, "Thin enough to slip between two vows."),
    ("stormwatch_bow", "Stormwatch Bow", "longbow", [pas("range_bonus", 1.0)], {}, "Strung with gut from the cliff-goats."),
    ("siegebreaker", "Siegebreaker", "arbalest", [pas("shred_each_bolt", 1.0)], {}, "Built to crack doors. It cracks other things."),
    ("ashheart", "Ashheart", "cinder_rod", [pas("spell_leaves_surface", surface="fire")], {}, "Its core still glows under the bark."),
    ("deepwater", "Deepwater", "tidal_rod", [pas("spell_leaves_surface", surface="water")], {}, "Brine drips from it on dry days."),
    ("stormglass", "Stormglass", "swift_staff", [], {"charge_bonus": 0.3, "hp_bonus": -5}, "A bead of lightning, caught in glass."),
    ("elderroot", "Elderroot", "briar_rod", [pas("spell_leaves_surface", surface="brambles")], {}, "Cut from a tree older than the kingdom."),
    ("mountains_word", "Mountain's Word", "quake_rod", [pas("spell_leaves_surface", surface="rubble")], {}, "Spoken once, the hill came down."),
]
## The existing T2 weapons (90 in all); every other existing line weapon is a T1 at 30.
T2_EXISTING = ["rapier", "bastard_sword", "halberd", "greataxe", "war_hammer", "stiletto", "longbow", "arbalest", "swift_staff"]

## Starting kits (spec "Starting kit" and "Enemies and rivals"): unit file -> item files, a repeated file stacks.
## Plain enemies carry 0 to 2 stat items; the elite heavies and the boss carry 1 or 2 actives.
KITS = {
    "fighter": ["longsword", "iron_plates", "healing_draught", "healing_draught"],
    "ranger": ["shortbow", "stout_boots", "oil_flask", "oil_flask"],
    "mage": ["quarterstaff", "field_primer", "spark_vial"],
    "acolyte": ["mace", "warding_thread", "healing_draught", "healing_draught"],
    "goblin": ["goblin_blade", "pilgrims_token"],
    "goblin_archer": ["shortbow"],
    "bandit": ["dagger", "fox_slippers"],
    "deserter": ["spear", "iron_plates"],
    "crossbowman": ["crossbow", "steady_grip"],
    "hedge_mage": ["ember_staff", "warding_thread"],
    "orc": ["greataxe", "iron_plates", "hearty_belt"],
    "knight": ["mace", "round_shield", "spined_mail"],
    "war_priest": ["mace", "iron_plates", "menders_censer"],
    "orc_warlord": ["greataxe", "bastion_coat", "stillheart_sigil", "war_standard"],
}

## Old items the catalog replaces. They stay for the files and tests that name them, but are never sold or dealt.
RETIRED = ["chain_coat", "iron_cuirass", "steel_plate", "tower_shield", "warded_cloak", "iron_helm", "iron_greaves",
           "leather_brace", "boots_of_haste", "copper_ring", "jade_ring", "mind_ring", "quickening_ring", "silver_ring",
           "stamina_charm", "sun_amulet", "spellbook", "health_potion", "mana_potion"]

# --- writing -------------------------------------------------------------------------------------------------------

def q(s):
    return '"%s"' % s.replace("\\", "\\\\").replace('"', '\\"')

def num(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, float):
        return repr(round(v, 4))
    return str(v)

def path(rel):
    return os.path.join(ROOT, rel.replace("/", os.sep))

def write(rel, text):
    with open(path(rel), "w", newline="\n", encoding="utf-8") as f:
        f.write(text)

def read(rel):
    with open(path(rel), encoding="utf-8") as f:
        return f.read()

def ability_text(file, name, a):
    lines = ['[gd_resource type="Resource" format=3]', "",
             '[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="1_ability"]', "", "[resource]",
             'script = ExtResource("1_ability")', "display_name = %s" % q(name), "ap_cost = %s" % num(float(a["ap"])),
             "range_tiles = %d" % a["range"], "roll = 2", "cooldown_turns = %d" % a["cd"], "aim_text = %s" % q(aim_text(a)),
             'item_effect = &"%s"' % a["effect"], "effect_amount = %d" % a["amount"], "effect_radius = %d" % a["radius"]]
    if a["surface"]:
        lines.append('surface = &"%s"' % a["surface"])
    if a["once"]:
        lines.append("uses_per_battle = 1")
    lines.append("earns_energy = false")
    return "\n".join(lines) + "\n"

def item_text(name, cat, item_type, price, parts, fee, stats, passives, ability_path, extra, flavor, tier):
    ext = ['[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]']
    if passives:
        ext.append('[ext_resource type="Script" path="res://scripts/inventory/item_passive.gd" id="2_passive"]')
    if ability_path:
        ext.append('[ext_resource type="Resource" path="%s" id="3_ability"]' % ability_path)
    part_ids = []
    for p in parts:
        pid = "part_%s" % p
        if pid not in part_ids:
            ext.append('[ext_resource type="Resource" path="res://%s/%s.tres" id="%s"]' % (ITEMS, p, pid))
        part_ids.append(pid)
    subs = []
    for i, p in enumerate(passives):
        body = ['[sub_resource type="Resource" id="passive_%d"]' % i, 'script = ExtResource("2_passive")', 'id = &"%s"' % p["id"]]
        for k in ("radius", "every", "max_charges"):
            if p[k]:
                body.append("%s = %d" % (k, p[k]))
        if p["amount"]:
            body.append("amount = %s" % num(float(p["amount"])))
        if p["surface"]:
            body.append('surface = &"%s"' % p["surface"])
        subs.append("\n".join(body))
    res = ["[resource]", 'script = ExtResource("1_item")', "display_name = %s" % q(name), "item_type = %d" % item_type]
    if ability_path:
        res.append('ability = ExtResource("3_ability")')
    res.append("description = %s" % q(flavor))
    for k, v in extra.items():
        res.append("%s = %s" % (k, '&"%s"' % v if k in ("school", "off_hand_kind") else num(v)))
    res += ["category = %d" % CAT[cat], "tier = %d" % tier, "price = %d" % price]
    if parts:
        res.append('recipe = Array[ExtResource("1_item")]([%s])' % ", ".join('ExtResource("%s")' % p for p in part_ids))
        res.append("combine_gold = %d" % fee)
    for k, v in stats.items():
        res.append("%s = %s" % (k, num(v)))
    if passives:
        res.append('passives = Array[ExtResource("2_passive")]([%s])' % ", ".join('SubResource("passive_%d")' % i for i in range(len(passives))))
    return '[gd_resource type="Resource" format=3]\n\n' + "\n".join(ext) + "\n\n" + "".join(s + "\n\n" for s in subs) + "\n".join(res) + "\n"

def field(text, key):
    m = re.search(r"^%s = (.+)$" % key, text, re.M)
    return m.group(1) if m else None

def derived_attack(src_file, name, die_step, plus):
    """A new weapon's attack: its source's attack under a new name, `die_step` die sizes up and `plus` more damage."""
    text = read("%s/%s.tres" % (ABIL, src_file))
    text = re.sub(r'^(\[gd_resource [^\]]*?) uid="[^"]*"', r"\1", text, flags=re.M)
    text = re.sub(r"^display_name = .+$", "display_name = %s" % q(name), text, count=1, flags=re.M)
    n, sides = field(text, "damage_dice").strip('"').split("d")
    text = re.sub(r"^damage_dice = .+$", 'damage_dice = "%sd%d"' % (n, int(sides) + 2 * die_step), text, count=1, flags=re.M)
    bonus = field(text, "damage_bonus")
    if bonus is None:
        text = re.sub(r"^(damage_dice = .+)$", r"\1\ndamage_bonus = %d" % plus, text, count=1, flags=re.M)
    else:
        text = re.sub(r"^damage_bonus = .+$", "damage_bonus = %d" % (int(bonus) + plus), text, count=1, flags=re.M)
    return text

def weapon_extra(src_item_file):
    text = read("%s/%s.tres" % (ITEMS, src_item_file))
    extra = {"weapon_type": int(field(text, "weapon_type") or 0)}
    school = field(text, "school")
    if school:
        extra["school"] = school.split('"')[1]
    return extra

def main():
    totals = {}
    out = {}   # rel path -> text, written only when every price checks out
    bad = []
    for file, name, cat, price, stats, passives, active, extra, flavor in ROWS:
        if isinstance(price, tuple):
            parts, fee, total = price
            got = fee + sum(totals[p] for p in parts)
            if got != total:
                bad.append("%s: parts + fee = %d, spec says %d" % (name, got, total))
            own, tier = 0, 3 if cat == "ARTIFACT" else 2
        else:
            parts, fee, own, tier, total = [], 0, price, 1, price
        totals[file] = total
        ability_path = ""
        if active is not None:
            out["%s/%s.tres" % (ITEM_ABIL, file)] = ability_text(file, name, active)
            ability_path = "res://%s/%s.tres" % (ITEM_ABIL, file)
        item_type = CONSUMABLE if cat == "CONSUMABLE" else MAIN
        out["%s/%s.tres" % (ITEMS, file)] = item_text(name, cat, item_type, own, parts, fee, stats, passives, ability_path, extra, flavor, tier)
    for file, name, src, flavor in RODS:
        out["%s/%s.tres" % (ABIL, file)] = derived_attack(src, name, 0, 1)
        out["%s/%s.tres" % (ITEMS, file)] = item_text(name, "WEAPON_LINE", WEAPON, 0, [src], 60, {}, [], "res://%s/%s.tres" % (ABIL, file), weapon_extra(src), flavor, 2)
    for file, name, src, passives, stats, flavor in T3:
        src_abil = src if src not in [r[0] for r in RODS] else None
        attack = derived_attack(src, name, 1, 1) if src_abil else None
        if attack is None:   # a rod's attack is written above, not on disk yet
            rod_text = out["%s/%s.tres" % (ABIL, src)]
            n, sides = field(rod_text, "damage_dice").strip('"').split("d")
            attack = re.sub(r"^display_name = .+$", "display_name = %s" % q(name), rod_text, count=1, flags=re.M)
            attack = re.sub(r"^damage_dice = .+$", 'damage_dice = "%sd%d"' % (n, int(sides) + 2), attack, count=1, flags=re.M)
            attack = re.sub(r"^damage_bonus = .+$", "damage_bonus = %d" % (int(field(rod_text, "damage_bonus")) + 1), attack, count=1, flags=re.M)
            extra = weapon_extra([r[2] for r in RODS if r[0] == src][0])
        else:
            extra = weapon_extra(src)
        out["%s/%s.tres" % (ABIL, file)] = attack
        out["%s/%s.tres" % (ITEMS, file)] = item_text(name, "WEAPON_LINE", WEAPON, 0, [src, "war_pick_head"], 100, stats, passives, "res://%s/%s.tres" % (ABIL, file), extra, flavor, 3)
    if bad:
        print("PRICE MISMATCH, nothing written\n" + "\n".join(bad))
        sys.exit(1)
    for rel, text in out.items():
        write(rel, text)
    for file in RETIRED:
        rel = "%s/%s.tres" % (ITEMS, file)
        text = read(rel)
        text = re.sub(r"^category = \d+\n", "", text, flags=re.M)
        text = re.sub(r"^tier = \d+\n", "", text, flags=re.M)
        with open(path(rel), "w", newline="\n", encoding="utf-8") as f:
            f.write(text)
    write_kits()
    print("wrote %d catalog items, %d rods, %d T3 weapons; retired %d; %d kits" % (len(ROWS), len(RODS), len(T3), len(RETIRED), len(KITS)))

def write_kits():
    for unit, files in KITS.items():
        rel = "data/units/%s.tres" % unit
        text = read(rel)
        text = re.sub(r'^\[ext_resource type="Resource"[^\n]*path="res://data/items/[^\n]*\n', "", text, flags=re.M)
        ids = []
        lines = []
        for f in files:
            iid = "kit_%s" % f
            if iid not in ids:
                lines.append('[ext_resource type="Resource" path="res://%s/%s.tres" id="%s"]' % (ITEMS, f, iid))
            ids.append(iid)
        last_ext = list(re.finditer(r"^\[ext_resource [^\n]*\]\n", text, flags=re.M))[-1]
        text = text[:last_ext.end()] + "\n".join(lines) + "\n" + text[last_ext.end():]
        m = re.search(r"^starting_equipment = (Array\[ExtResource\(\"[^\"]+\"\)\]\(\[|\[)(.*?)(\]\)|\])$", text, flags=re.M)
        if m is None:
            print("no starting_equipment in %s" % rel)
            sys.exit(1)
        items = ", ".join('ExtResource("%s")' % i for i in ids)
        text = text[:m.start()] + "starting_equipment = %s%s%s" % (m.group(1), items, m.group(3)) + text[m.end():]
        with open(path(rel), "w", newline="", encoding="utf-8") as fh:
            fh.write(text)

if __name__ == "__main__":
    main()
