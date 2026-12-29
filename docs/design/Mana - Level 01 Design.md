# Project Mana — Level 01 Design

**Working title:** The Forgotten Sanctum  
**Version:** 0.2 · 29 December 2026  
**Status:** Initial design / greybox reference

## 1. Purpose

The first level introduces the player to Mana through a contained underground adventure. It establishes movement, spellcasting, mana management, combat, exploration and the beginnings of magical progression without overwhelming the player.

The level should feel mysterious, enclosed and unfamiliar. Its conclusion opens into the outside world, creating a deliberate contrast between confinement and freedom.

### Opening narrative

The protagonist awakens in the Forgotten Sanctum with no memory of the events that brought them there. A dead mage lies beside them, dressed in torn, official-looking robes. Nearby is a partially burnt scroll containing directions and text. Its map is damaged beyond recognition, but the College of Magic's emblem survives and matches the emblem on the dead mage's robes.

This creates two immediate objectives:

1. Escape the sanctum.
2. Reach the College of Magic to investigate the clues and learn more about what happened.

The protagonist's identity, the dead mage's identity, the events preceding the awakening and the cause of the damage remain deliberately unresolved. Whether the College is trustworthy is also undecided.

The player begins without a known usable spell. During their escape, they discover an ancient scroll describing Arcane Bolt, learn their first offensive spell and begin to engage with mana.

## 2. Rough layout

Top-down connectivity sketch; not to scale.

```text
[Starting Chamber]
         |
    [Outer Hall]
  Arcane Bolt scroll
         |
 [Central Atrium]--------[Guard Room]----[Ritual Room]---[Hidden Vault]
   Pillars/cover                              |
         |                              [Rear Passage]
         |                                    |
         +--------[Archives]-----------[Collapsed Wing]
         |
   == LOCKED GATE ==
         |
 [Heal command lore]
         |
[Chamber of Awakening]
     Acquire Mend
         |
  [Inner Sanctum]
   Final encounter
         |
 [Ascending Passage]
         |
         v
 LEVEL 2: OUTSIDE WORLD
```

The atrium provides a central hub. The player can explore either wing first, but the ritual mechanism must unlock the main gate before the healing spell chamber and final encounter can be reached. The hidden vault is an optional discovery.

The rear passage is a proposed connection between the wings: it preserves the interconnected layout without allowing players to bypass the locked gate. Exact architecture and dimensions remain open.

## 3. Rooms and progression

| Area | Gameplay purpose | Notes |
|---|---|---|
| Starting Chamber | Safe introduction | Awaken beside the dead mage; discover the burnt scroll and matching College emblems. No usable spell yet. |
| Outer Hall | Movement and casting | Proposed location of the mandatory ancient Arcane Bolt scroll, before first combat. Introduce aiming, mana consumption and regeneration. |
| Central Atrium | First combat | Hollows and pillars provide opportunities to use cover and break line of sight. |
| Guard Room | Escalating combat | Multiple enemies; teach positioning and resource management. |
| Archives | Discovery and worldbuilding | Lore, supplies and potential clues about mana and the sanctum. |
| Ritual Room | Progression mechanism | Activate the mechanism that unlocks the inner gate; exact interaction TBD. |
| Collapsed Wing | Combat and exploration | Broken sightlines and an ambush opportunity. |
| Hidden Vault | Optional reward | Reward exploration and curiosity; contents TBD. |
| Inner approach | Command discovery | Proposed mandatory location of a lore book introducing the healing command, Sano, before Mend is acquired. |
| Chamber of Awakening | Spell acquisition | Safe space immediately before the final encounter; discover the complete self-healing spell, Mend. |
| Inner Sanctum | Final encounter | Encourage the combined use of offensive magic, healing and movement. Enemy design TBD. |
| Ascending Passage | Transition | Gradual introduction of daylight and outdoor ambience. |
| Exit | Level 2 begins | An elevated reveal of the wider world; player retains control. |

## 4. Spell progression

The player acquires exactly two spells in Level 1.

| Spell | Arcane recipe | Acquisition | Effect |
|---|---|---|---|
| Arcane Bolt | Sagitta Vis | Ancient scroll found during escape (proposed Outer Hall) | Basic offensive projectile. |
| Mend | Ego Sano | Complete spell discovered in Chamber of Awakening, after learning Sano | Self-cast healing spell restoring 30% of maximum health. |

These recipes follow the working arcane command vocabulary. The player first learns existing spells and commands; they do not yet know how to bind an original spell.

### Discovery through written knowledge

Books and scrolls are a recurring source of magical knowledge throughout the game. They may contain:

- Lore relating to mana, attunement, commands, magical history and practitioners.
- Direct instruction in an arcane command, adding it to the player's known vocabulary.
- Clues to a location where a command can be learned.
- Instruction in a complete existing spell that the player can learn to cast, subject to any relevant requirements.

Command knowledge and usable spells are distinct. Knowing Sano (Heal) does not by itself give the player Mend (Ego Sano). The player first encounters the healing command in a book, then discovers the complete self-healing spell before the final encounter.

Proposed implementation distinction: learning an existing spell from a scroll or other instruction does not require learning the art of creating and binding a new spell. How written instruction conveys a usable spell within the world's magic rules remains to be decided.

The mandatory placement of Arcane Bolt and the Sano lore book should prevent players from missing foundational progression. Their exact room locations are proposed, not fixed. Optional books in the Archives can introduce other lore and clues.

### Initial balance reference

| Statistic | Working value |
|---|---:|
| Maximum player health | 100 |
| Maximum player mana | 100 |
| Mana regeneration | 5 per second |
| Arcane Bolt mana cost | 10 |
| Arcane Bolt cooldown | 0.35 seconds |
| Mend healing | 30% maximum health |
| Mend mana cost | 40 (provisional) |
| Mend cooldown | 5 seconds (provisional) |

Mend should encourage a choice between offence and survival, without replacing Arcane Bolt. With the provisional values, one Mend costs the same mana as four Arcane Bolts. Recovery of 40 mana takes eight seconds at the current regeneration rate.

Mend is acquired through discovery of a complete spell; the precise instructional object and interaction are undecided. The safe chamber allows the player to practise or understand healing before entering the final encounter.

## 5. Level design principles

- Introduce mechanics gradually through play rather than lengthy mandatory tutorials.
- Use fog of war, corners, doorways and pillars to create uncertainty and meaningful exploration.
- Give the player room to reposition and break line of sight.
- Include branching routes and optional discoveries while keeping the critical path clear.
- Increase combat pressure progressively; the starting and spell-acquisition chambers should be safe.
- Use environmental storytelling to introduce the world's natural mana, attunement and the existence of constructed spells without explaining the entire magic system immediately.
- Keep the first level compact and achievable for the initial development scope.

Initial proposed pacing: 15–20 minutes, approximately 8–12 ordinary enemies and a final encounter. These are playtest targets, not fixed requirements.

## 6. Transition into Level 2

The final encounter opens access to an ascending passage leading outside.

The player should experience the transition in their own control:

1. Leave the enclosed inner sanctum.
2. Ascend towards increasing natural light.
3. Hear wind, birds or running water as dungeon ambience fades.
4. Step out onto an elevated viewpoint overlooking the surrounding region.
5. Begin the journey towards the College of Magic, the destination established by the opening clues.

A subtle camera pullback and outdoor musical or ambient theme are proposed, subject to camera design and playtesting. The reveal should not require a mandatory cutscene.

### Level 2 direction

Level 2 is intended as a large semi-open outdoor region rather than a fully open-world map. The player has a clear main destination but is free to explore on the way.

Potential optional discoveries include ruins, caves, camps, NPCs, faction encounters, equipment and magical knowledge. The main objective is now to reach the College of Magic; its precise location, geography and route are undecided.

### The College of Magic

At the College, the player learns how to bind spells. This comes after learning to cast Arcane Bolt and Mend and discovering their first written magical knowledge. It is the transition from learning existing magic to creating new magic.

A Mana Well at or accessible through the College is a proposed implementation. Healing Bolt (Sagitta Sano) remains a candidate for the first player-crafted spell, combining knowledge acquired in Level 1. The College's teaching sequence, Well location and binding requirements remain undecided.

## 7. Greybox implementation direction

Use existing Godot systems and simple geometry before investing in finished artwork:

- Modular walls, floors, pillars and passageways.
- Navigation regions and existing Hollow behaviour.
- Existing visibility and fog-of-war systems.
- Arcane Bolt, health, mana and combat systems.
- Opening narrative props and interactable scroll/book discoveries.
- Distinct command-learning and existing-spell-learning interactions, with binding deferred until the College.
- A locked gate and progression interaction.
- A safe spell-acquisition location and final encounter.
- A level transition trigger and temporary outdoor vista.

Greybox validation should confirm that both wings are accessible, the gate cannot be bypassed, Arcane Bolt is learned before first combat, Sano is discovered before Mend, Mend is obtained before the final encounter, and the exit provides a distinct transition.

## 8. Outstanding decisions

- Final level and room names; identity of the dead mage, cause of the awakening and the College's connection to the incident.
- Exact text surviving on the burnt scroll and how the player identifies the College and finds the route.
- How scrolls or other instruction impart usable spells without the player already understanding spell binding.
- Exact dimensions, elevation changes, visual theme and assets.
- Number, placement and types of enemies.
- Gate mechanism and optional vault discovery method/reward.
- Mend acquisition mechanism and final balancing.
- Final encounter design and whether it requires a new enemy type.
- Transition/loading method, outdoor geography and the route to the College.
- Death, checkpoints and save/load behaviour.

## Related design reference

Arcane command dictionary — the living vocabulary for spell forms, effects, modifiers and recipes.
