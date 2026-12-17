# Project Mana — Development Roadmap

Project Mana is a single-player, isometric action RPG built with Godot Engine. Inspired by classic action RPGs, Mana aims to combine tactical spellcasting, intelligent enemies, atmospheric exploration and responsive combat within an original fantasy world.

Development follows an incremental, gameplay-first approach, establishing solid technical foundations before expanding into content, progression and world-building.

## v0.1.0 — First Light
**Status: Complete**

Establish the fundamental gameplay systems and technical foundations.

- [x] Isometric camera
- [x] Mouse-driven player movement
- [x] Directional spellcasting
- [x] Arcane Bolt spell
- [x] Projectile collision and impact effects
- [x] Training dummy
- [x] Hollow enemy prototype
- [x] Player health and mana
- [x] Mana regeneration
- [x] Spell costs and cooldowns
- [x] Player HUD
- [x] Enemy health bars
- [x] Floating damage numbers
- [x] Basic fog of war
- [x] Git version control
- [x] Standalone game export

## v0.1.1 — The Hunt
**Status: Complete**

Introduce intelligent enemy movement and behavioural state management.

- [x] Navigation mesh and pathfinding
- [x] Enemy behavioural state machine
- [x] Player detection and line of sight
- [x] Enemy pursuit
- [x] Last known player position
- [x] Enemy memory
- [x] Search behaviour
- [x] Configurable patrol routes
- [x] Return to patrol
- [x] Static obstacle navigation

## v0.2.0 — The Awakening
**Status: Complete**

Establish a complete, playable combat and exploration experience.

### Visibility

- [x] Extended player viewing distance
- [x] Environmental occlusion
- [x] Dedicated vision-blocking collision layer
- [x] Enemy visibility integration
- [x] Hidden enemy health bars
- [x] Hidden enemy damage number suppression

### Enemy AI and combat

- [x] Multiple simultaneous enemies
- [x] Independent enemy patrol routes
- [x] Dynamic enemy avoidance
- [x] Attack wind-up
- [x] Attack recovery
- [x] Visual attack telegraphs
- [x] Dodgeable enemy attacks
- [x] Player death handling
- [x] Death screen and level restart

### Environment and architecture

- [x] Reusable configurable walls
- [x] Independent mesh and collision dimensions
- [x] Spawn-independent camera positioning
- [x] First playable greybox dungeon
- [x] Initial dungeon acceptance testing
- [x] Environmental prop visibility refinement
- [x] Final regression testing
- [x] Standalone release builds

## v0.3.0 — Into the Shadows
**Status: Complete**

Develop atmospheric exploration and tactical enemy perception.

### Exploration and visibility

- [x] Centralised visibility system
- [x] Persistent exploration memory
- [x] Three-state fog of war
  - Unexplored areas remain concealed
  - Previously explored areas remain dimly visible
  - Currently visible areas are fully revealed
- [x] Persistent static environment visibility
- [x] Dynamic entity visibility
- [x] Improved wall and environmental prop concealment
- [x] Interior and exterior visibility transitions
- [x] Visibility performance optimisation

### Enemy perception

- [x] Configurable directional vision cones
- [x] Enemy front and rear awareness
- [x] Close-range proximity detection
- [x] Directional enemy searching
- [x] Improved enemy turning behaviour
- [x] Stealth and tactical positioning
- [x] Enemy perception debugging tools
- [x] Exploration and stealth testing

### Release and architectural foundations

- [x] On-screen instructions and developer debug controls
- [x] Damage awareness, repeated search scans and patrol scanning
- [x] Scanline rasterisation and fog texture optimisation
- [x] Smooth visibility transitions and fog boundary smoothing
- [x] GDScript documentation and Inspector organisation
- [x] Final gameplay regression (31/31)
- [x] Post-release feature-based directory refactor (85/85 migration tests)

## v0.4.0 — Arcane Arts
### Magic and world interaction
**Status: Design agreed; implementation pending**

Establish a flexible, tactical magic framework and interactive world foundations. Magic is the primary player combat method for this milestone; physical combat is deferred.

See the [Spell Catalogue](docs/design/SPELL_CATALOGUE.md) for the spell concepts, agreed rules and outstanding balance decisions.

### 1. Health, mana and damage architecture
- [ ] Reusable health and mana components, healing, damage and death signals
- [ ] Structured damage information, damage types, resistances and immunities
- [ ] Configurable mana restoration, depletion and slow natural regeneration
- [ ] Magical vitality: spell effectiveness scales with current mana reserves
- [ ] Physical fatigue and movement penalties at very low mana, without making escape impossible

### 2. Friendly fire and damage attribution
- [ ] Record damage source, instigator and victim
- [ ] Offensive spells can damage friendly, neutral and hostile characters
- [ ] Self-damage only for explicitly configured spells
- [ ] Configurable invulnerability, essential NPC protection and damage-type immunity
- [ ] Faction and combat-event foundations for a future justice system

### 3. Modular spell architecture
- [ ] Data-driven spell definitions and reusable casting architecture
- [ ] Configurable costs, cooldowns, targeting and casting requirements
- [ ] Innate magic remains available during exhaustion
- [ ] Minimum mana requirements for more demanding spells
- [ ] Support sustained mana costs and distinct effect scaling per spell

### 4. Spellbook, learning and progression
- [ ] Store learned spells separately from equipped spells
- [ ] Acquisition foundations for discoveries, trainers and character progression
- [ ] Learn spells through collectable tomes in the test dungeon
- [ ] Hybrid progression: usage XP/mastery and allocated upgrades
- [ ] Mastery reduces mana consumption; configurable progression curves and cost floors
- [ ] Prevent meaningless casts from generating exploitable XP

### 5. Spell sets and controls
- [ ] Customisable active spell set, changeable at any time
- [ ] Hotbar and spell selection interface
- [ ] Hotkey selection with mouse casting and direct hotkey casting
- [ ] Spell cooldowns persist when changing the active set

### 6. Status effects
- [ ] Reusable timed effect architecture, stacking and immunity rules
- [ ] Burning, poison, chilled, frozen, stunned, shielding, regeneration and haste foundations
- [ ] Mana drain and regeneration suppression

### 7. Spell expansion
- [ ] Migrate Arcane Bolt and preserve its existing baseline behaviour before balancing
- [ ] Proposed initial additions: Fireball, Frost Nova, Arcane Ward, Mend and Lightning Strike
- [ ] Offensive, defensive, restoration, area and utility targeting/effect support
- [ ] Spell-specific visual and audio feedback
- [ ] Utility and conjuration foundations for Arcane Anchor and Recall Gems (full implementation in v0.5.0)

### 8. World interaction
- [ ] Reusable interaction interface, prompts and hover feedback
- [ ] Mouse interaction and a dedicated interaction key
- [ ] Mana crystals with configurable proximity recharge and reserves

### 9. Doors, mechanisms and hazards
- [ ] Doors, gates, locks, levers, switches and pressure plates
- [ ] Traps, destructible objects and environmental hazards
- [ ] Dynamic navigation and visibility changes, including exploration cache invalidation
- [ ] Foundations for magic interacting with environmental objects

### 10. Items and collectables
- [ ] Basic item definitions, pickups, storage and consumable use
- [ ] Keys, treasure chests, health and mana potions
- [ ] Consumable quick-use slots separate from the spell set
- [ ] Support conjured items; full inventory/equipment systems remain later milestones

### 11. Integrated dungeon demonstration
- [ ] Tactical encounters using multiple spells, mana management and interactive obstacles
- [ ] Test keys, locks, traps, mechanisms, crystals and rewards

### 12. Release preparation
- [ ] Combat, spell progression and mana economy balancing
- [ ] Performance benchmarking, regression testing and standalone exports

## v0.5.0 — The Bestiary
### Dungeon and level design
**Status: Proposed**

Introduce intentionally designed levels, expanded enemy variety and sophisticated encounters.

- [ ] Modular dungeon/environment assets, room and encounter design
- [ ] Interior/exterior areas, secret rooms, environmental puzzles and objectives
- [ ] Level transitions, spawn points, checkpoints and persistent entity identifiers
- [ ] Reusable enemy architecture and data-driven enemy definitions
- [ ] Melee enemy variants, ranged enemies and spellcasting enemies
- [ ] Defensive behaviours, configurable perception and damage reactions
- [ ] Coordinated group combat, elite enemies and first boss encounter
- [ ] Enemy-mage mana vitality and mana depletion
- [ ] Learnable Arcane Anchor spell and linked consumable Recall Gem
- [ ] Safe teleport destinations and world-provided anchors; no mana or spell slot required to use a gem
- [ ] Foundations for witness reactions, quests and save/load architecture
- [ ] Encounter balancing and first intentionally designed playable dungeon

## v0.6.0 — Relics and Ruin
### Characters and animation
**Status: Proposed; title provisional**

Establish the visual identity and animated gameplay presentation.

- [ ] Original player, Hollow, enemy and NPC character models
- [ ] Character rigging, animation blending and equipment attachment points
- [ ] Idle, walk/run, directional movement, casting, attacks, hit reactions and death animations
- [ ] Synchronise animation with combat and casting timing
- [ ] Environmental textures and materials
- [ ] Original fantasy art direction, improved spell and combat impact effects
- [ ] Lighting, shadows and environmental decoration

## v0.7.0 — A World Unfolds
### Audio and atmosphere
**Status: Proposed**

Build atmospheric environments and immersive feedback.

- [ ] Original world lore and narrative foundations
- [ ] Outdoor environments, caves, buildings and interiors
- [ ] Centralised audio management, positional audio and environmental acoustics
- [ ] Surface-aware footsteps, spell effects, combat feedback and character/enemy audio
- [ ] Environmental sound design and original soundtrack
- [ ] Exploration/combat themes and dynamic music transitions
- [ ] Ambient lighting, fog, mist, particles, weather, torches and environmental atmosphere

## v0.8.0 — From Grey to Glory
### Inventory and character progression
**Status: Proposed; title provisional**

Complete the character, rewards, progression and persistent-world systems.

- [ ] Item definitions, rarity, full inventory interface and equipment slots
- [ ] Weapon/armour systems, equipment modifiers and character attributes
- [ ] Enemy loot drops, lootable containers, consumables and reward balancing
- [ ] Experience, levelling, spell unlocks, mastery and allocated upgrades
- [ ] Character specialisation, spell acquisition through trainers and progression
- [ ] Physical combat design and implementation (deferred from v0.4.0; exact scope to be agreed)
- [ ] NPCs, dialogue, quests, merchants, currency and economy
- [ ] Factions, reputation, witnesses, crimes, justice and bounties
- [ ] Save/load, multiple save slots, format versioning and world-state persistence
- [ ] Persist spellbook, spell mastery, inventory, active set, anchors and linked Recall Gems
- [ ] Progression balancing and character interfaces

## v0.9.0 — The First Chapter
### First complete adventure
**Status: Proposed**

Deliver a cohesive vertical slice representing the intended final game experience.

- [ ] First complete story chapter
- [ ] Connected playable environments
- [ ] Narrative-driven objectives
- [ ] Complete combat encounters
- [ ] Boss encounter
- [ ] Character progression
- [ ] Environmental storytelling
- [ ] Gameplay onboarding
- [ ] Main menu, new game, continue, pause and settings menus
- [ ] Refined HUD, configurable controls and accessibility options
- [ ] Balance recall restrictions, justice consequences and mana economy across encounters
- [ ] Performance optimisation
- [ ] Difficulty balancing
- [ ] Save game compatibility
- [ ] Comprehensive regression testing
- [ ] External playtesting
- [ ] Feedback-driven improvements

## v1.0.0 — Full Release
**Status: Long-term goal**

Deliver a complete, polished and standalone action RPG experience.

- [ ] Complete campaign
- [ ] Finalised story and world
- [ ] Complete enemy roster
- [ ] Complete spell catalogue
- [ ] Character progression and equipment
- [ ] Final art and audio assets
- [ ] Gameplay and difficulty balancing
- [ ] Accessibility and quality-of-life features
- [ ] Performance and stability testing
- [ ] Supported platform builds
- [ ] Release documentation
- [ ] Final release

---

## Core Design Principles

- **Gameplay first:** Establish enjoyable mechanics before investing heavily in presentation.
- **Tactical combat:** Reward positioning, timing, movement and intelligent spell selection.
- **Atmospheric exploration:** Reveal the world naturally through exploration and environmental visibility.
- **Intelligent adversaries:** Enemies perceive, remember, investigate and react rather than possessing perfect knowledge.
- **Persistent discovery:** The player remembers previously explored environments without gaining knowledge of hidden enemy activity.
- **Modular architecture:** Build reusable, configurable systems that support future expansion.
- **Original identity:** Draw inspiration from classic action RPGs while developing an original world, characters, environments and gameplay identity.
- **Incremental development:** Each milestone should produce a stable, playable build.

---

*This roadmap is a living document. Future milestones, features and release scopes may evolve as development progresses.*
