# Firebrand skills: decisions

**Superseded 2026-11-15** by the duelist rework, `docs/decisions/combat/2026-11-15-firebrand-rework.md`. Kept for the record.

Owner's answers of 2026-11-12 on building the Firebrand ideas (`docs/backlog/firebrand_skills.md`), and the calls Claude made while building them. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog | | Playtests |
| Glare (owner) | Every Firebrand skill (`SkillDef.radiant`) meets its condition against a target facing the caster, in place of Cinder's ground: Advantage on an attack roll, Disadvantage on the target's save. Flash, the Firebrand's Instant, reads it too | The radiance record's proposal | |
| Blinded (owner) | The Firebrand's damaging skills skip its allies. An ally in the skill's shape (or near the aimed tile) that faces the caster is Blinded: its attacks have Disadvantage until it turns. Shaded Eyes stops it | The radiance record's proposal | |
| Flame Arc (owner) | Cut; the Hedge Mage uses Glare. Ember Lash, Ivo's own, moved to the Pyromancer. Flash stays. Tests that used Flame Arc build a copy of their own | | |
| Dazzle Turn and Transfix (owner) | Both kept | | |
| Cooldowns | Solar Flare, Noon Beam, Dazzle Turn, Shaded Eyes, Radiant Ward, Pincer Light and Warm Glow at 2, not 3, under the owner's keep-trimming rule | | |
| Facing | A unit faces a tile when the tile lies in the half of the board in front of it (`Unit.faces`) | | |
| Light | A surface. Nobody standing on it is Obscured or Concealed. Bound skills start from the Firebrand's light as from water or ice | | |
| Halo | Like Spring: light on and around the caster, re-laid where its walk ends | | |
| Lighthouse | A 5-tile beam toward the aimed tile beside the caster; at each of the caster's turn starts it turns 90 degrees clockwise | Steering it would need a new action | Players want to aim it |
| Glint | Asked like an opportunity attack when an enemy in the Firebrand's light ends a step facing it after not facing it | | |
| Noon Beam, Eclipse | Charged. Eclipse is cast on the caster's tile; when it lands it hits enemies within 3 of that tile that face the caster where it stands then | | |
| Dazzle Turn | Sets facings outright: not the enemies' own turns, so Stiff Neck doesn't stop it | | |
| Pincer Light | A guard: an ally's hit from behind an enemy that faces the Pincer holder is the tier's steps up | | |
| Warm Glow | Read at the holder's next turn start, before its guards clear | | |
| Transfixed | I and II turn the unit to face the Firebrand at its turn start; II also stops its turns that turn; III loses the turn | | |
| Washed Out | I: no weapon or ground condition; II: no Advantage from anything | | |
