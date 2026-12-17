# Project Mana — Spell Catalogue

Living design document | 17 December 2026 | [Development roadmap](../../README.md)

This catalogue records spell concepts and agreed magic-system requirements. Only the original Arcane Bolt is implemented as of v0.3.0; the rest are planned. Names, numbers, unlock methods and balance values are provisional unless explicitly recorded as decisions.

## Magic system design decisions

- Mana is magical vitality, not simply spell ammunition. All spells scale in strength with the caster's current mana reserve.
- Low reserves gradually weaken magic; severe depletion causes physical fatigue and slower movement. Avoid a death spiral through excessive penalties.
- Innate abilities remain available even when exhausted. They consume available mana; at zero, a weakened fallback may cast without payment. The exact zero-mana implementation is a proposed design; an innate reserve is an alternative.
- More demanding spells have configurable minimum mana requirements. Calculate strength from the caster's pre-cast reserve; tune the scaling properties individually.
- Mana is restored by crystals, potions and small passive regeneration. Support mana drain, regeneration suppression and sustained spell costs.
- Learned spells are stored in a spellbook. Players can customise their active spell set at any time. Support hotkey selection plus mouse casting and direct hotkey casting. Cooldowns belong to spells, not slots.
- Spells are learned through discoveries, trainers and character progression.
- Spell progression is hybrid: usage XP/mastery and allocated upgrades. Mastery improves mana efficiency, with configurable cost floors and per-spell progression curves. Avoid XP farming through meaningless casts.
- Offensive spells can damage any character, including friendly and neutral NPCs. Self-damage is permitted only for spells explicitly configured to harm their caster. Character protection (essential, invulnerable, damage-type immunity) is configurable.
- Record attack attribution for possible future factions, witnesses, reputation and justice systems.
- v0.4.0 focuses on magic; physical combat is deferred.
- Environmental interaction supports both mouse interaction and a dedicated interaction key.

## Spell catalogue

| Spell | Category | Proposed behaviour | Availability / milestone |
| --- | --- | --- | --- |
| Arcane Bolt | Innate / projectile | Direct magical projectile. Damage scales with mana; candidate for a weak exhaustion fallback. | Existing v0.3.0 spell; migrate in v0.4.0. Innate designation proposed. |
| Fireball | Offensive / area | Projectile explodes on impact, damaging nearby characters; possible burning effect and environmental ignition. | Proposed v0.4.0 |
| Frost Nova | Control / area | Radial frost effect around the caster; slows nearby characters. Strength and/or duration scale with reserves. | Proposed v0.4.0 |
| Arcane Ward | Defensive | Temporarily absorbs damage; absorption and/or duration scale with reserves. | Proposed v0.4.0 |
| Mend | Restoration | Restores health; amount scales with reserves. | Proposed v0.4.0 |
| Lightning Strike | Offensive / targeted | Strikes a valid target with electrical damage. | Proposed v0.4.0 |
| Arcane Anchor | Utility / conjuration | Places a magical return anchor and creates a linked Recall Gem in the caster's inventory. | Planned v0.5.0; foundations in v0.4.0 |
| Poison Cloud | Offensive / area | Potential persistent poisonous area and damage-over-time effect. | Idea only; timing unassigned |
| Teleport | Utility / movement | Potential short-distance repositioning or exploration/puzzle magic; distinct from Recall Gem. | Idea only; timing unassigned |
| Mana Drain | Disruption | Potential spell stealing or depleting another character's mana, reducing their magical effectiveness. | Idea only; timing unassigned |

## Arcane Anchor and Recall Gem

**Agreed:** Arcane Anchor is a learnable spell. Casting it places an anchor at a valid location and conjures an associated Recall Gem into inventory. The gem, not a separate Recall spell, is used to teleport to its anchor. It requires no mana and occupies no spell slot, so it remains available during magical exhaustion.

### Proposed implementation

- Anchor placement consumes a significant amount of mana and may involve a brief cast.
- A gem is linked to an anchor using a persistent identifier, level identity and ownership.
- Begin with one personal anchor and one associated gem; mastery could reduce placement cost or allow additional anchors or gems.
- Gem is single-use and is consumed only after successful teleportation.
- Replacing or destroying an anchor invalidates its linked gems; exact behaviour, duration and destructibility remain open.
- Provide a consumable quick-use slot to access the gem without opening inventory in combat.
- Recalling does not automatically heal, refill mana or reset combat/world state.
- Determine cross-level travel, restricted areas, unsafe destinations, interruption, and boss encounter behaviour during implementation.
- World-provided safe anchors may also exist; their exact interaction with personal anchors remains open.

**Superseded concept:** Arcane Recall as a second learnable spell. Recall is now a magical effect stored in the conjured gem.

## Supporting systems and roadmap

| Version | Scope |
| --- | --- |
| v0.4.0 — Arcane Arts | Modular spell definitions, spellbook, custom spell sets, XP/mastery foundations, vitality scaling, damage attribution and friendly fire, status effects, crystals, potions, item/consumable quick-use foundations, and the six initial spell concepts. |
| v0.5.0 | Arcane Anchor, Recall Gem, safe destinations, teleportation and level transitions. |
| v0.8.0 | Full progression and inventory, save/load of learned spells, mastery, anchors, linked gems, and justice/reputation integration. |
| v0.9.0 | Integrate and balance spells, mana economy and recall in the complete adventure. |

Status effects to support: burning, poison, chilled, frozen, stunned, shielded, regeneration, haste, mana drain and regeneration suppression. Not every effect needs its own spell in v0.4.0.

Environmental magic ideas: ignite flammable objects, activate mechanisms remotely, solve exploration puzzles.

## Proposed initial mana balance (not locked)

| Parameter | Prototype v0.3.0 | Proposed v0.4.0 starting point |
| --- | --- | --- |
| Maximum mana | 100 | 100 |
| Passive recharge | 5 mana/s | 0.5 mana/s |
| Delay after casting | None | 3 seconds |
| Crystal recharge | Not implemented | 20 mana/s while nearby |
| Mana potion | Not implemented | Up to 40 mana |
| Minimum magical strength at exhaustion | Not implemented | 35% for eligible innate effects |
| Movement penalty | Not implemented | Begins below 30% reserve; capped at 25% |

Calculate strength from reserves immediately before a successful cast. These values are examples to test, not fixed requirements. Advanced spell minimums and costs are distinct configurable properties; low reserve does not automatically prevent every cast. Reserve-based scaling should affect appropriate spell properties without compounding penalties excessively.

## Open balancing decisions

- Exact innate fallback and mana reserve scaling curves.
- Mana thresholds, spell effects, cooldowns, damage, healing and range.
- Passive mana regeneration and crystal recharge/reserve capacities.
- XP award rules, upgrade currency and anti-farming safeguards.
- Minimum physical speed during mana exhaustion.
- Spell acquisition and progression curves for each spell.
- Anchor placement limits, persistence and safety rules.

Update this catalogue whenever a spell is proposed, revised, implemented or retired. Keep game logic and numerical balance in data-driven resources rather than treating this document as executable configuration.
