# Taiyaki — Architecture and Development Rules

This guide is for contributors working on the game in parallel. It describes the current shared code and proposes integration rules for upcoming gameplay modules. Proposed interfaces and memory allocations must be agreed on before implementation; they are not completed features.

## 1. Platform and build

- Target: Atari 2600, MOS 6502-compatible 6507 CPU, using DASM assembly.
- The current ROM uses the entry address `$F000` and vectors at `$FFFA`.
- Clone or initialize the existing Rosetta-6502 submodule rather than copying its source into this repository.
- From the repository root:

```sh
git submodule update --init --recursive
bash build.sh
bash rosetta_run.sh game.bin
```

The build script requires DASM and generates `game.bin` and `game.lst`. The Rosetta script builds the emulator and runs the ROM with its listing. Do not commit generated binaries, listings, or emulator build artifacts.

## 2. Module boundaries

### Current shared code

| Path | Responsibility |
| --- | --- |
| `main.asm` | Includes, reset, initialization, main loop and ROM vectors. |
| `hardware/tia.inc` | Hardware register definitions. |
| `engine/video.asm` | VSYNC, VBLANK, visible kernel, overscan and frame rendering. |
| `engine/playfield.asm` | Playfield state and drawing events; writes PF0/PF1/PF2. |
| `rooms/rooms.asm` | Room offset table; room data layout is evolving. |
| `entities/player.asm` | Player initialization, sprite drawing and TIA positioning. |
| `vendor/Rosetta-6502` | External emulator submodule. |

### Proposed gameplay modules

| Path | Responsibility |
| --- | --- |
| `engine/input.asm` | Sample controller input once per frame. |
| `entities/player_movement.asm` | Calculate horizontal movement. |
| `engine/physics.asm` | Vertical velocity, gravity and vertical movement. |
| `entities/player_jump.asm` | Jump request and impulse; no duplicate gravity calculation. |
| `engine/collision.asm` | Solid geometry queries and axis-by-axis collision resolution. |

These names are suggested to minimize merge conflicts. If a different organization is needed, discuss it in the related issue first.

## 3. Rendering and gameplay must stay separate

- The graphics developer owns the video kernel, sprite rendering, horizontal TIA positioning and room/playfield format while that work is in progress.
- Gameplay operates on logical coordinates, velocities, input state and collision state, not directly on GRP0, RESP0, HMP0, HMOVE or playfield registers.
- Do not add gameplay logic inside the visible scanline loop or modify WSYNC, VSYNC, VBLANK or scanline counts without agreement.
- The visible kernel currently counts scanlines down in X and uses Y to index the active playfield events. Do not clobber these registers from code invoked by the renderer.
- Plan for a consistent once-per-frame gameplay update during non-visible time. The graphics developer must integrate it into a measured VBLANK/overscan budget; do not simply append arbitrary work between frames.
- At the Atari 2600's scanline timing, every branch path matters. Verify the complete frame length and worst-case cycle count after integration, including taken branches, page crossings and subroutine calls.

## 4. Shared state and coordinates

The following addresses are present on the shared main branch at the time of writing:

| Symbol | Address | Ownership |
| --- | --- | --- |
| `video_bg_color` | `$80` | Video |
| `playfield_room` | `$81` | Playfield |
| `player_x` | `$82` | Player |

The graphics work may already be adding `player_y` and `player_bottom`. Treat `$83` and `$84` as provisionally reserved until the graphics developer confirms their final allocation. Do not assume any remaining byte is free; the stack shares the limited RIOT RAM through mirroring.

Before allocating new RAM:

1. Check both the current integration branch and the graphics branch.
2. Agree on ownership, address, size, initialization, valid range and signedness of each state variable.
3. Document each allocation in the module and update the shared memory map. Never define the same variable or address independently in two modules.

The player sprite currently has a hard-coded vertical drawing interval on main; dynamic Y is being developed. Agree on an anchor (e.g. top of the sprite), the direction in which Y increases, and inclusive/exclusive sprite bounds before using vertical coordinates. Do not confuse a logical Y position with the hardware kernel's X scanline counter.

Recommended shared concepts (names and representations to be confirmed): `player_x`, `player_y`, `player_bottom`, signed vertical velocity, grounded state, current input, and previous button state. One module owns each mutable value, and other modules use agreed routines/interfaces.

## 5. Gameplay integration contract (proposed)

The intended update flow is:

1. Sample input once.
2. Read input and grounded state to decide whether to jump.
3. Calculate horizontal intent and update vertical velocity from the jump/gravity rules.
4. Resolve horizontal and vertical movement against solid geometry separately.
5. Commit resolved coordinates and update grounded state.
6. Render the resulting player and room without changing physics state.

Input, gravity and collision queries can first be tested with simulated state. Final integration must use real module interfaces. Avoid circular dependencies: gravity calculates vertical motion, collision resolves motion, and the jump module requests an impulse.

The current playfield is event-driven: it changes PF0/PF1/PF2 only at selected scanlines, with room offsets indexing event arrays. Collision should query an abstract solid geometry interface. Start with a small test room, then agree on an adapter or collision representation for the final room format. Do not hardcode assumptions about the temporary graphics data or use TIA collision latches as the sole solution for directional collision resolution without discussing it.

## 6. Assembly conventions

- Use DASM-compatible 6502 instructions and directives. Do not introduce 65C02-only instructions.
- Follow existing four-space indentation, module-prefixed labels and English comments. Use descriptive lowercase `snake_case` labels; uppercase constants are recommended for fixed values.
- Put shared hardware address definitions in the hardware layer; do not scatter magic register addresses.
- For each public subroutine, document inputs, outputs, clobbered registers/flags (A, X, Y, carry as applicable), side effects, and whether it is safe during rendering.
- In particular, the current `playfield_prepare_line` uses carry to report whether a playfield event is ready. Preserve that interface unless the graphics developer agrees to a change.
- Initialize new RAM state explicitly. Use `CLC` before ordinary addition and `SEC` before ordinary subtraction where appropriate; account for signedness and overflow.
- Keep routines small, avoid unnecessary stack use, and account for ROM and RAM limits.

## 7. Git workflow and issues

- Continue graphics work on `graphics-edit`. Create individual gameplay feature branches from an agreed shared base (normally updated `main`).
- Use Conventional Commits, e.g. `feat(input): read joystick state`, `fix(physics): prevent vertical overflow`, `docs: update architecture rules`.
- Keep unrelated formatting and refactoring out of feature commits. Do not force-push shared branches.
- Use a pull request for integration. Discuss edits to shared interfaces, `main.asm`, graphics files, or RAM declarations before changing them.
- Link the issue in the PR. Work with stubs when dependencies are unfinished; do not close a dependent feature until all listed requirements and integration tests pass.

The label `needs another issue` means final integration is waiting on issue(s) listed under **Requirements** in the issue body. It does not prohibit independent development or testing. Update requirement checkboxes and remove the label once the prerequisites are completed.

| Issue | Requirements for final acceptance |
| --- | --- |
| #7 — Input | None. |
| #8 — Gravity | None for the standalone physics module. |
| #6 — Collision | None for the standalone solid geometry interface and collision logic; coordinate format and final geometry adapter with graphics. |
| #9 — Horizontal movement | #7 (real joystick input). |
| #5 — Jumping | #7 (button), #8 (vertical physics), #6 (grounded state). |

## 8. Definition of done

- DASM assembles the project without errors.
- The feature has been tested in isolation and in the emulator after integration.
- Inputs at rest and boundaries, arithmetic overflow, repeated input, and collision edge cases have been considered as applicable.
- Existing graphics and frame timing are not broken; verify worst-case timing for any new runtime path.
- New RAM, routine contracts and dependencies are documented.
- No generated artifacts or unrelated changes are committed.

Treat this document as a living agreement: update it when architecture decisions change rather than silently diverging from it.
