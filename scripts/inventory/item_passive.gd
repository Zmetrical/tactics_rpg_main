extends Resource
## One always-on effect of an item in a Primary or Main slot. `id` names it (ItemEffects reads and describes every id);
## the other fields are its numbers, and an id uses only those it needs.

@export var id: StringName = &""
## Auras and charges: how far it reaches, in tiles.
@export var radius: int = 0
## HP, damage, tiles, a fraction (0.2 = 20%) or stacks: whatever the id counts.
@export var amount: float = 0.0
## slow_every_n: every this many landed hits. resist_down_on_hit: how many of the target's turns it lasts.
@export var every: int = 0
## charge_on_enemy_skill: the most charges it holds. resist_down_on_hit: how many times it stacks.
@export var max_charges: int = 0
## spell_leaves_surface: what the basic spell leaves on its tile (Battlefield.apply).
@export var surface: StringName = &""
