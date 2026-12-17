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

## v0.4.0 — Arcane Arts
### Magic and world interaction
**Status: Proposed**

Expand the spellcasting system into a flexible and tactical magic framework.

- [ ] Data-driven spell definitions
- [ ] Reusable spellcasting architecture
- [ ] Multiple selectable spells
- [ ] Spell selection interface
- [ ] Configurable spell costs and cooldowns
- [ ] Area-of-effect spells
- [ ] Defensive spells
- [ ] Utility spells
- [ ] Status effects
- [ ] Damage types and resistances
- [ ] Spell-specific visual and audio effects
- [ ] Combat and mana balancing

## v0.5.0 — The Bestiary
### Dungeon and level design
**Status: Proposed**

Introduce enemy variety and more sophisticated combat encounters.

- [ ] Reusable enemy architecture
- [ ] Data-driven enemy definitions
- [ ] Melee enemy variants
- [ ] Ranged enemies
- [ ] Spellcasting enemies
- [ ] Defensive enemy behaviours
- [ ] Enemy-specific perception settings
- [ ] Enemy reactions to damage
- [ ] Coordinated group combat
- [ ] Elite enemies
- [ ] First boss encounter
- [ ] Encounter balancing

## v0.6.0 — Relics and Ruin
### Characters and animation
**Status: Proposed**

Introduce character progression, equipment and rewards.

- [ ] Item definitions and rarity
- [ ] Inventory system
- [ ] Equipment slots
- [ ] Enemy loot drops
- [ ] Lootable containers
- [ ] Consumable items
- [ ] Health and mana potions
- [ ] Equipment modifiers
- [ ] Character attributes
- [ ] Experience and levelling
- [ ] Spell unlocks and progression
- [ ] Inventory and character interfaces
- [ ] Progression balancing

## v0.7.0 — A World Unfolds
### Audio and atmosphere
**Status: Proposed**

Expand Mana beyond its prototype dungeon into a connected fantasy world.

- [ ] Original world lore and setting
- [ ] Narrative foundations
- [ ] Modular environment assets
- [ ] Outdoor environments
- [ ] Caves and underground environments
- [ ] Buildings and interiors
- [ ] Interactive doors and mechanisms
- [ ] Traps and environmental hazards
- [ ] Non-player characters
- [ ] Dialogue system
- [ ] Quest framework
- [ ] Level transitions
- [ ] Checkpoints
- [ ] Save and load systems

## v0.8.0 — From Grey to Glory
### Inventory and character progression
**Status: Proposed**

Establish the game's visual and audio identity.

- [ ] Original character models
- [ ] Character rigging and animations
- [ ] Enemy models and animations
- [ ] Environmental textures and materials
- [ ] Lighting and atmospheric effects
- [ ] Refined spell effects
- [ ] Combat impact effects
- [ ] Environmental sound design
- [ ] Character and enemy audio
- [ ] Original soundtrack
- [ ] Main menu
- [ ] Pause and settings menus
- [ ] Refined HUD and interface design
- [ ] Accessibility options
- [ ] Performance optimisation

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
