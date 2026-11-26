# Frogger II Threeedeep — Game Design Document

| | |
|---|---|
| **Document** | Game Design Document (GDD), retrospective |
| **Game** | Frogger II Threeedeep (Atari 5200) |
| **Version** | 1.0, 2026-11-26 |
| **Status** | Final |
| **Coverage** | 56 of 56 game functions matched; last name pass 2026-11-26T08:39:47Z |
| **Source of truth** | The matched source in `src/` and the original's records. Where this document and the source disagree, the source wins |

| Version | Date | Change |
|---|---|---|
| 0.1 | 2026-11-26 | Skeleton |
| 1.0 | 2026-11-26 | Final: the whole game from the 56 matched functions: three screens and their movement rules, berths and levels, clock, score and bonus, the hurt matrix, the level tables, the status text read in the game's own codes |

**Contents.** [1 About this document](#1-about-this-document) · [2 One-page design](#2-one-page-design) ·
[3 Game concept](#3-game-concept) · [4 Core gameplay](#4-core-gameplay) · [5 Player character and controls](#5-player-character-and-controls) ·
[6 Systems](#6-systems) · [7 Gameplay elements](#7-gameplay-elements) · [8 Bosses](#8-bosses) · [9 Story](#9-story) ·
[10 Level design](#10-level-design) · [11 User interface](#11-user-interface) · [12 Art direction](#12-art-direction) ·
[13 Audio](#13-audio) · [14 Technical summary](#14-technical-summary) · [15 Design analysis](#15-design-analysis) ·
[16 Open questions](#16-open-questions) · [17 References](#17-references)

---

## 1. About this document

This document describes Frogger II Threeedeep as a design: what the player does, why it works the way it does, and how the content is
paced. It is written for designers, porters and students of the game. How the code is organised is the job of the
[architecture page](../ARCHITECTURE.md); this document is the game as a player and a designer see it.

The game shipped long before this document was written, so it records a finished design rather than proposing one. Every
statement carries one of four levels of certainty:

| Label | Meaning | Where it comes from |
|---|---|---|
| **Implemented** | The game does this. Unlabelled statements are at this level | The matched source and the original's records |
| **Stated** | The author's text says this; the code may or may not do it | The game's own text |
| **Derived** | Calculated from implemented values; nobody has measured it | Arithmetic shown with its inputs |
| **Inferred** | A reading of intent by the writer of this document | The layouts and the content order |

**Not play-tested.** The game has not been run for this document. Timings are Derived from frame counts at the console's
60 frames a second, routes are read from the code's tests, and difficulty is reported as counts and speeds rather than a
measured result. The game keeps no names, so its RAM locations are cited by their systematic names (`D_00A1`), and the
objects it moves are described by what the code does with them, not by what they depict.

**Left out on purpose.** Market analysis, budget, schedule, team and monetisation sections are normal in a proposal, but no
record of them exists for this game, and inventing them would add nothing. No concept art or screenshots appear, because this
repository publishes no game assets. Diagrams are Mermaid source, not rendered here.

**Companion pages.** Each subject has one home, and this document links to it rather than repeating it.

| Subject | Page |
|---|---|
| Boot, code structure | [ARCHITECTURE.md](../ARCHITECTURE.md) |
| Terms | [GLOSSARY.md](../GLOSSARY.md) |
| Each function's purpose | [functions.tsv](../functions.tsv) |
| The hardware the game uses | [PLATFORM.md](../../PLATFORM.md) |
| The cartridge's tables and text | [FORMATS.md](../../FORMATS.md) |

---

## 2. One-page design

**Hook (Inferred).** Hop a small figure up through rows that slide sideways, across three different screens it moves
between, to fill the berths at the top of each, against a clock.

| Fact | Value |
|---|---|
| Platform | Atari 5200, a 16 KB cartridge on the two-chip board; the console's title screen is skipped ($FF at $BFFD) |
| Players | One |
| Screens | Three play screens, each eleven rows tall, with three berths on its top row (section 6.4) |
| Levels | Six level tables; past level 6 the rows run one step faster, up to level 9 (section 10) |
| Tries | Five: four in reserve at the start, at most six in reserve (section 6.3) |
| Clock | 96 units, one every 32 frames: about 51 s per berth (Derived, section 6.1) |
| Text | The status words BERTHS, LEVEL, TIME and BONUS; SUPER; GAME OVER; the demo's two KEY items, for JOYSTICK or KEYPAD and for LEVEL |
| Input | The analog stick and its fire button, or the keypad alone (section 5.2) |
| Set-piece encounters | None |

**Core loop.**

```mermaid
flowchart LR
    A["Start code on the keypad"] --> B["Screen 1, clock full"]
    B --> C["Hop up the rows; ride, collect, avoid"]
    C --> D{"Berth reached?"}
    D -->|"Yes"| E["1,000 points; tally: bonus and time into the score"]
    E --> F{"Berths filled for the level?"}
    F -->|"Yes"| G["Next level; berths cleared"]
    F -->|"No"| B
    G --> B
    C --> H{"Hit, swept off or out of time?"}
    H -->|"Yes"| I["One try used"]
    I --> J{"Tries left?"}
    J -->|"Yes"| B
    J -->|"No"| K["GAME OVER and the tune"]
    C --> L["Move to another screen (section 6.5)"]
    L --> C
```

**Pillars (Inferred).**

1. **Three screens, one goal.** Each screen has its own rules of movement and its own three berths, and a level needs more
   berths than one screen holds, so the player has to travel between them.
2. **The clock pays.** Every unit of time left when a berth is filled is worth two points, and the clock starts full for
   every berth.
3. **Rewards for staying.** Pick-ups and catches fill a bonus counter that is paid only when a berth is filled on the same
   visit to that screen, and is lost at any change of screen, so a detour pays only if it ends in a berth there.

---

## 3. Game concept

### 3.1 Introduction

Frogger II Threeedeep is a 16 KB Atari 5200 cartridge that starts straight into an unattended demo cycling its three
screens. The player guides one small figure up through eleven rows of sliding scenery on each screen, filling berths at the
top, against a clock, with five tries. The title's "Threeedeep" and the three screens with their own rules suggest three
depths of one place (Inferred); the code does not name them.

### 3.2 Description

You start a game from the keypad and the figure appears on the bottom row of screen 1, the clock bar full. Each press of
the fire button hops it one row up or down, or a short step sideways, in the direction you hold the stick. Each row you
reach higher than before on this screen is worth 15 points. On this screen most rows' scenery is deadly to touch, and off
the bottom row the figure is pushed sideways ever faster, so you keep hopping. Something rises from the bottom of the screen
in one of three lanes: touch it while you are above the top of its column and it is yours for 100 points; touch it lower
down and you lose a try.
Another shape crosses from left to right, rising and falling as it goes; touch it and you travel on it, safe from the
scenery. At the top, three berths slide past with the top row; reach one and it is drawn filled, 1,000 points are added,
and the bonus you have gathered on this screen and every unit of clock you have left are counted into your score.

Step onto the top row outside a berth where something is drawn and the screen changes to screen 0, where you ride whatever
row you touch and collect marked places for the bonus; where nothing holds you, you return to screen 1, and any bonus not
yet paid is gone. Land on one row's moving shape and it carries you off to screen 2, where you stand on the scenery, fall
where there is none, and can jump on row 8.

### 3.3 Key features

- Three screens with different movement rules: deadly scenery and a sideways push (screen 1), rows you ride and places you
  collect (screen 0), and standing, falling and jumping (screen 2).
- Nine berths in all, three per screen; a level needs five to nine of them.
- A clock per berth, a bonus counter paid at a berth filled on the same visit to a screen, and a SUPER award for collecting
  a quota of places in one visit to screen 0.
- An extra try from the third screen's top row, while the life-giving form is shown.
- A choice of control: the stick with its fire button, or the keypad alone; and a choice of starting level, 1 or 3.

### 3.4 Genre, platform and audience

**Genre (Inferred):** an action game of crossing rows of moving scenery to reach goals, from the rows, the berths and the
title. **Platform:** Atari 5200, one 16 KB cartridge, the analog joystick controller with its keypad. **Audience:** none is
recorded.

---

## 4. Core gameplay

A game is a run of berths: each berth is one crossing against a full clock, each level asks for a number of berths, and the
game goes on until the tries run out.

**Objectives.** Within a crossing: reach a berth on the top row of any screen (`func_8302`), moving between screens as
section 6.5 describes. Within a level: fill as many berths as the level's table asks (5, 6, 7, 8, 9 and 9 for levels 1 to 6).
Across levels: the level advances to 6 and then the rows run one step faster for up to three more levels.

**Win state.** None: after level 9 the game repeats level 9's tables until the tries run out (Inferred: an endless game
played for a score).

**Lose state.** A try is lost when the figure is hit (section 6.7), is swept or drifts off the side of the screen, or when the
clock runs out. A short figure sequence plays, one try is taken, and the crossing starts again on screen 1 with a full clock.
After the last try GAME OVER is written on the status rows and the tune plays.

**Game flow.** Power on: the demo cycles the three screens, one every 256 frames (about 4.3 s, Derived: 256 ÷ 60), with
JOYSTICK or KEYPAD and the starting level on the status rows. A start code begins a game on screen 1 at the chosen level.
After GAME OVER the demo resumes.

---

## 5. Player character and controls

### 5.1 The figure

The figure is drawn by two players side by side, the right half a mirror of the left: standing, a symmetric shape 10 pixels
wide and 10 lines tall within a 16-by-22 frame; its hop frames are up to 12 lines tall or 16 pixels wide, and the frames of a
lost try up to 16 lines. Its position is the horizontal `D_00E3` and the vertical `D_00E4`; rows are 16 lines
apart (`func_82E2`).

### 5.2 Controls

| Input | Effect |
|---|---|
| Stick direction, then the fire button | One hop per press in the held direction (the button must be released between hops) |
| Keypad, in keypad mode | The direction keys hop at once, without the fire button |
| Keypad code $09 or $19 | Starts a game |
| Keypad code $07 | Switches between stick and keypad control; ends a game in progress |
| Keypad code $03 | Switches the starting level between 1 and 3; ends a game in progress |

The keypad's interrupt keeps a key's code only when two frames have passed since the last (`func_8F17`). Which keys give
these codes is the console's matter (section 16).

### 5.3 Movement

A hop takes four steps, one every other frame: 4 lines a step up or down (one row, 16 lines) and 3 colour clocks a step
left or right (12 in all). Each row reached higher than before since the screen was entered adds 15 points. The screens add their own
movement (section 6.6): carrying by a row or an object, the sideways push of screen 1, and falling and jumping on screen 2.

---

## 6. Systems

The systems are the clock, the score and bonus, the tries, the berths and levels, the moves between screens, the ways the
figure is carried, and what hurts it.

### 6.1 Clock

The clock `D_00F7` starts at 96 units for every crossing and loses one every 32 frames; a try is lost when it passes zero,
on the 97th count: about 51 to 52 s (Derived: 96 to 97 counts × 32 frames ÷ 60, by where the 32-frame cycle stands at the
start). It stops during the tally and during the carry to screen 2. It is drawn as a bar on the status rows. Below 20 units,
about 10.7 s left (Derived: 20 × 32 ÷ 60), a colour changes and a warning sound starts.

### 6.2 Score and bonus

| Event | Points |
|---|---|
| A row reached higher than before since the screen was entered | 15 to the score |
| A berth filled | 1,000 to the score |
| A marked place collected (screen 0) | 25 to the bonus |
| A quota of places collected in one visit to screen 0 (18 on levels 1 to 3, 21 from 4) | 1,500 more to the bonus, and SUPER on the status rows |
| An object caught (screens 1 and 2) | 100 to the bonus |
| The tally after a berth | The bonus into the score, then 2 points for each unit of clock left (up to 192, Derived: 96 × 2) |

The bonus is cleared every time a screen is built: at each change of screen, each lost try and each new crossing. So it is
paid only when a berth is filled on the same visit to the screen where it was gathered, and the places' count for SUPER
starts again at each visit to screen 0. The score has six digits. Each time its top two digits change (every 10,000 points), a sound plays and the third screen's top
object may take its life-giving form (section 7).

### 6.3 Tries

A game starts with four tries in reserve (`D_009C`), drawn as icons on the status rows; the try in play makes five. Touching
the life-giving form of the object on screen 2's top row adds one, up to six in reserve. A lost try with none in reserve ends
the game.

### 6.4 Berths and levels

Each screen has three berths on its top row, kept as bits of `D_0098` to `D_009A`, so nine in all; a filled berth stays drawn
filled when the screen is built again. Filling one counts it (`D_009B`) and starts the tally. When the count reaches the
level's figure (5, 6, 7, 8, 9, 9), the berths are cleared and the level advances: to 6, then three more steps that add one to
every moving row's speed. A level's figure counts berths on any screens, so from level 3 on, a level needs berths on all three
screens (Derived: 7, 8 or 9 > 2 × 3). The status rows show how many berths are left.

### 6.5 Moving between screens

Every crossing starts on screen 1. The code numbers the screens 0, 1 and 2; how they stand to each other in the game's world
is not stated (Inferred: three depths).

| From | How | To |
|---|---|---|
| Screen 1 | Step onto the top row outside a berth where a character is drawn | Screen 0 |
| Screen 0 | Stand where nothing holds the figure, or step onto the top row outside a berth | Screen 1, after a 42-frame sequence in which the figure is redrawn shorter and lower (Derived: 21 steps, one every other frame) |
| Screen 0 | Land on the moving shape on row 6 directly; a figure already standing on row 6's scenery is hurt by it instead | Screen 2, after a 128-frame carry (Derived: 64 steps, one every other frame) |
| Screen 2 | Reach the bottom row (row 10) touching scenery | Screen 0 |
| Screen 2 | Reach the bottom row without touching scenery | Screen 1 |

### 6.6 Carrying, pushing, falling

- **Screen 0:** the figure rides the row whose scenery it touches, moving with it as it slides; on row 3 the objects carry it
  too. Rows 1, 8 and 9 hold marked places (character $27): landing near one snaps the figure to it, and moving off collects it.
- **Screen 1:** on every row but the bottom one, the figure is pushed sideways, hops included, faster as time passes (the
  speed `D_00BE` grows to a cap; a hop sets it back to the level's starting value and a nudge on row 1 or 7 to zero); the push
  goes left on levels 1 and 2 and in a random direction from level 3. Touching the crossing
  shape lets the figure travel on it, and while it does, the scenery and the rising object cannot hurt it.
- **Screen 2:** the figure stands on the scenery and rides it; without scenery under it, it falls, and on row 9 it always
  falls. Touching scenery on row 8, or on rows 6 and 7 above line $7D, it moves by a velocity: up sets a jump, the stick
  pushes it sideways by 2, and it settles back. Row 10 changes the screen at once (section 6.5).

### 6.7 Who can be hurt by what

Threats down the side, the figure's state on each screen across the top. "Hurt" is a lost try.

| Threat | Screen 0 | Screen 1 | Screen 1, travelling on the shape | Screen 2 |
|---|---|---|---|---|
| The clock reaching zero | Hurt | Hurt | Hurt | Hurt |
| Carried or pushed off the side | Hurt | Hurt | — (it wraps with the shape) | Hurt |
| Scenery on rows 1 to 7 | Carries | Hurt, except rows 1 and 7, which nudge it one colour clock left | Unharmed | Carries; hurt on rows 6 and 7 below line $7D |
| The objects (players 2 and 3) | Hurt, except row 3 (carries) and row 6 when landed on directly (carries to screen 2) | — | — | Caught for 100, except the first object from level 6, which hurts |
| The rising object | — | Caught above its column, hurt below | Caught above its column, unharmed below | — |
| The top-row object | — | — | — | An extra try in its life-giving form, hurt in its other |

The gaps are the finding: on screen 1 nothing but the clock threatens a figure travelling on the crossing shape, and
screen 0's scenery never hurts; besides the clock and the edges, only its objects do.

---

## 7. Gameplay elements

**Rows.** Every screen has eleven rows, each two display lines of a 48-byte window into the map, sliding sideways at a speed
from the level's table; a speed's top bit gives the direction (section 10).

**Screen 0.** Objects on players 2 and 3 and the missiles: one at line $90 that moves sideways, wrapping at the screen's
edges, and turns round when it meets scenery; from level 3, row 5 stops, wobbles and moves off again at a speed that grows
with the level; from level 4 a shape slides left one colour clock a frame and every 255 frames jumps, with a sound, to one of
three lines picked at random; a shape at line $62, drawn 16 lines tall at every level, from level 5 shrinks to one line and
grows back. Marked places on rows 1, 8 and 9.

**Screen 1.** The crossing shape, which moves right one colour clock every other frame and wraps from $D0 to $21 while it
rises and falls between lines $70 and $C0. A column in one of three lanes ($68, $80, $98), which from level 2 grows from the
bottom to a random height of up to 63 lines and sinks back, its pattern animated. The rising object, launched from the column's top in the same
lane with a sound and drifting at random as it climbs; once caught it is gone for a pause before the next.

**Screen 2.** Two objects that start at the right edge at a random line between $8C and $9B, wander up and down between $8C
and $A8 with a two-frame animation, and drift left until they leave and start again; the first is deadly from level 6.
Catching one clears two characters in four lines of the map, a step further along each time. The top-row object at line $32,
drawn with double-width missiles in its deadly form; from level 4, or after a 10,000 mark, it is redrawn every 256 frames.

---

## 8. Bosses

Not applicable: the game has no set-piece encounter. Every screen runs the same handful of objects at every level, and no code
path singles one out.

---

## 9. Story

Not applicable: the cartridge holds no story. Its only text is the status words, SUPER, GAME OVER and the demo's two lines,
and the manual is not part of the cartridge.

---

## 10. Level design

The level unit is the level table: an entry `D_00A0` from 0 to 5 selects, for each screen, the row speeds and the map pieces
`func_60B5` loads, and the berths needed. Past level 6, `D_00FC` adds one to every moving row's speed, up to three times.
The tables below are written from the matched loader's tables (`func_60B5`, `D_8F2A`); the pack's facts hold no levels, so
they carry no generated markers.

### 10.1 Structure

Levels 1 to 9 in a line; a game starts at level 1, or at 3 with the keypad option. Each level is a series of crossings until
its berths are filled. The three screens are the same places at every level, built from the same 7 or 8 map pieces; what
changes is the row speeds, the number of pieces placed, the berths needed and the objects switched on.

### 10.2 Beat chart

| Level | New | Berths needed | Places for SUPER |
|---|---|---|---|
| 1 | The three screens; screen 1's push to the left; screen 2's top object always life-giving | 5 | 18 |
| 2 | Screen 1's column starts to grow | 6 | 18 |
| 3 | Screen 0's row 5 stops and starts; screen 1's push in a random direction; berths on all three screens needed | 7 | 18 |
| 4 | Screen 0's sliding, jumping shape; screen 2's top object turns deadly | 8 | 21 |
| 5 | Screen 0's line-$62 shape starts to shrink and grow | 9 | 21 |
| 6 | Screen 2's first object deadly | 9 | 21 |
| 7 to 9 | Every moving row one step faster per level | 9 | 21 |

### 10.3 Pacing

The sum of the moving rows' speeds per screen, from the level tables (a speed's low seven bits):

| Level | Screen 0 | Screen 1 | Screen 2 |
|---|---|---|---|
| 1 | 30 | 17 | 27 |
| 2 | 40 | 21 | 27 |
| 3 | 40 | 27 | 30 |
| 4 | 44 | 27 | 52 |
| 5 | 44 | 36 | 52 |
| 6 | 53 | 36 | 67 |

Screen 2's rows run about two and a half times as fast at level 6 as at level 1, screen 1's about twice and screen 0's
about three-quarters faster (Derived: 67 ÷ 27 = 2.5, 36 ÷ 17 = 2.1, 53 ÷ 30 = 1.8). Screen 0's row 5 is the table's only
until level 3; from then on the stop-and-start of section 7 replaces it.

### 10.4 Element schedule

| Level | Pieces placed, screen 0 | Pieces placed, screen 1 | Pieces placed, screen 2 |
|---|---|---|---|
| 1 | **31** | **41** | **27** |
| 2 | 28 | 41 | 27 |
| 3 | 28 | 42 | 26 |
| 4 | 27 | 45 | 26 |
| 5 | 27 | 42 | 23 |
| 6 | 27 | 45 | 23 |

The counts are of placements, not of area: the pieces are 2 to 9 characters wide, so a falling count does not by itself mean
less scenery to stand on.

### 10.5 Level seeds

| Level | Seed |
|---|---|
| 1 | Five berths: one screen's three and two more; the slowest rows |
| 2 | Six berths: two screens' worth; screen 1's column grows |
| 3 | Seven berths: a third screen is needed; screen 0's row 5 stalls |
| 4 | Eight berths; the top object of screen 2 now hurts, unless a 10,000 mark turns it |
| 5 | Nine berths: every berth on every screen |
| 6 | Nine berths; screen 2's first object hurts; the fastest tables on screens 0 and 2 |

---

## 11. User interface

### 11.1 Screens

| Screen | What it shows | Leads to |
|---|---|---|
| Demo | The three play screens in turn; on the top status row two KEY items, one with JOYSTICK or KEYPAD, one with LEVEL and the starting level | A start code: screen 1 |
| Play screens 0, 1, 2 | The eleven rows and the status rows | Each other (section 6.5); GAME OVER |
| GAME OVER | The last play screen with GAME OVER on the status rows | The demo |

### 11.2 The in-game display

```text
top:     [berths left] BERTHS   LEVEL [n]    TIME [bar]
         (the eleven scrolling rows)
bottom:  [score, six digits]  [tries in reserve as icons]  BONUS [bonus, four digits]
```

The display list puts one 40-character text row above the eleven rows and one below. The sketch gives their order, not
exact columns. The top row's words come from one 24-byte run the status writer copies; the berths-left digit, the level
digit and the clock bar are written beside them. SUPER appears on the status rows when the places' quota is reached. In the
demo the top row reads KEY, a symbol and JOYSTICK or KEYPAD, then KEY, another symbol, LEVEL and the starting level.

### 11.3 Feedback

A sound for most events (section 13); a berth drawn filled; the clock bar shrinking and, below 20 units, a colour change; the
caught object redrawn as a different shape; SUPER.

---

## 12. Art direction

**Style.** Character graphics for the scenery, in rows that scroll smoothly sideways, with the colours rewritten band by band
down the screen by each screen's display list interrupt from a 25-colour table per screen. Player-missile graphics at
single-line resolution for the figure and the objects.

**Treatment by element.** The figure: standing, a symmetric shape 10 pixels wide and 10 lines tall in two players. The objects: 16
shapes from 6 to 15 lines tall, copied into players 2 and 3 and the missiles; the screen-2 top object has double-width
missiles in its deadly form. The scenery: 22 map pieces, each two character rows tall and 2 to 9 characters wide, placed 23
to 45 times per screen and level. The scenery's character set switches between $1000 and $1400 every 32 frames, and each
screen writes its own 9, 24 or 44 characters into the second, so those characters change in place (Inferred: animation). Screen 1's column
is an animated pattern up to 63 lines tall. The status rows use the console's own character shapes, copied from its BIOS at
power-on, with the game's four first characters.

**Asset budget.** The whole game is 16,384 bytes. Four data blocks hold 9,693 bytes: tables and shapes of 1,243 and 4,307
bytes, 4,119 bytes whose use beyond the first eight is not traced (section 15.2), and the 24-byte copy list.

---

## 13. Audio

Two engines share POKEY. The tune plays on channels 3 and 4, one note every eight frames: at power-on, when a game starts
and at GAME OVER. It stops at the end of its list, or as soon as any sound effect is called in a game, so the first hop cuts
the start of a game's tune short. The sound effects play on channels 1 and 2, numbered entries of one table; while one plays,
only a higher-numbered effect takes over. Outside a game an effect is started only by the two option keys, with $00.

| Effect | Starts | Stops |
|---|---|---|
| $00 | A hop; keypad code $07 or $03 | At the end of its data |
| $01 | A jump on screen 2, its pitch from the velocity; the rising object launched | At the end of its data |
| $02 | Screen 0's sliding object moving, at intervals, while the figure stands on row 6's scenery | At the end of its data |
| $03 | An object caught on screen 2 | At the end of its data |
| $04 | The rising object caught | At the end of its data |
| $05, $06 | Screen 2's top object, deadly or life-giving form, from level 4 or after a 10,000 mark | At the end of its data |
| $07 | A marked place collected | At the end of its data |
| $08 | The clock below 20 units, started again whenever it has ended | At the end of its data |
| $09 | Screen 0's sliding shape jumps to another line | At the end of its data |
| $0A | The sequence that takes the figure from screen 0 to screen 1 | At the end of its data |
| $0B | The carry to screen 2 | At the end of its data |
| $0C | A try lost | At the end of its data |
| $0D, $0E | The tally: the bonus, then the clock | When the tally moves to its next part |
| $0F | A berth filled | At the end of its data |
| $10 | A new level's first screen | At the end of its data |
| $11 | Every 10,000 points; an extra try | At the end of its data |
| $12 | SUPER | At the end of its data |

---

## 14. Technical summary

| Fact | Value |
|---|---|
| Cartridge | 16 KB on the two-chip board, assembled as $6000-$9FFF; start vector $6000; diagnostic header, so no console title screen |
| Code | 56 functions in 6502 assembly; 5 data blocks |
| Interrupts | Deferred vertical blank `func_63A9` (`func_877A` while a screen is built); one display list interrupt per screen; keypad `func_8F17` |
| Graphics | Character scenery in eleven scrolling rows; player-missile graphics at single-line resolution |
| Sound | POKEY, channels 1 and 2 for effects, 3 and 4 for the tune |
| Saving | None |

Boot, the frame and the interrupts are on the [architecture page](../ARCHITECTURE.md); the hardware the game uses is in
[PLATFORM.md](../../PLATFORM.md); the tables and the text are in [FORMATS.md](../../FORMATS.md).

---

## 15. Design analysis

### 15.1 Stated against implemented

The game's author's text is its status words, SUPER, GAME OVER and the demo's two KEY items; each agrees with what the code writes
beside it: BERTHS the berths left, LEVEL the level digit, TIME the clock bar, BONUS the bonus counter. The demo's items
(Stated, Inferred as instructions: a key, then the option it sets) name the two options the code has: JOYSTICK or KEYPAD,
which keypad code $07 switches, and LEVEL with the starting level, which code $03 switches between 1 and 3. Whether the two
symbols shown after KEY are the keys that give $07 and $03 is open (section 16).

### 15.2 Content that exists but is not used

The 4,119-byte block at $6FE9 is read by name only at its first eight bytes, and no table this document decoded points into
the rest; whether the rest is used is an open question (section 16). Of the code, every function is reached.

### 15.3 Behaviours worth knowing

- **One hop per press.** In stick mode the fire button must be released between hops; holding it does nothing more.
- **The two option codes end a game.** Keypad codes $07 and $03 clear the game in progress as they switch the option.
- **The clock is in frames.** It counts every 32nd frame, so a port that runs the game at another frame rate changes the
  time allowed.
- **The tally follows every berth,** and the clock starts full for the next crossing.
- **The push resets on a hop.** On screen 1 the sideways push grows while the figure stands still and starts again after
  every hop.
- **The life-giving form is luck from level 4.** After a 10,000 mark, each redraw of screen 2's top object is a coin toss
  between its two forms.

**What the design does well (Inferred).** Three screens with their own movement rules from one set of rows and one figure,
and a berth quota that grows past one screen, so the levels ask for travel as well as speed. **What a follow-up would
address (Inferred).** The game never ends; after level 9 nothing new arrives.

---

## 16. Open questions

1. Which symbols are the demo's characters $04 and $35, shown after KEY? They are drawn from the console's BIOS, which the
   cartridge does not hold; they matter because they are the game's only statement of its controls.
2. Which keypad keys give the codes $09 and $19, $07 and $03? The controls table names codes, not keys.
3. What do the three screens depict, and what are the objects? The code names none of them; a reader of the art in the
   repository's extracted shapes could say what they look like.
4. Is the rest of the block at $6FE9 used? No traced operand or decoded table reaches it; a full reading of every table's
   pointers would settle it, and a port could drop it if not.

---

## 17. References

There is no formal industry standard for a GDD, and studios adapt the form to the project. This document combines the parts of
the established guidance that apply to a finished game.

| Used for | Source |
|---|---|
| Concept layout: introduction, second-person description, key features, genre, platform | Tim Ryan, [The Anatomy of a Design Document, Part 1](https://www.gamedeveloper.com/design/the-anatomy-of-a-design-document-part-1-documentation-guidelines-for-the-game-concept-and-proposal), Gamasutra, 1999 |
| Functional layout: mechanics, elements, interface, art, sound, story, level diagram, asset revelation schedule, level seeds; a summary at the start of each section | Tim Ryan, [The Anatomy of a Design Document, Part 2](https://www.gamedeveloper.com/design/the-anatomy-of-a-design-document-part-2-documentation-guidelines-for-the-functional-and-technical-specifications), Gamasutra, 1999 |
| The one-page design, the flow chart, the timing diagram and the matrix of relationships | Stone Librande, [One-Page Designs](https://www.stonetronix.com/gdc-2010/), GDC 2010 |
| The beat chart | Scott Rogers, *Level Up! The Guide to Great Video Game Design*, Wiley; Nick Filatov, [Beat-chart: game designer's best friend](https://www.gamedeveloper.com/design/beat-chart-game-designer-s-best-friend), 2015 |
| A design document as reference material: a table of contents, a summary before each section, no back-story tome, no overkill, kept current | Richard Rouse III, [Game Design: Theory & Practice, 2nd ed., chapter 19](https://www.gamedeveloper.com/design/game-design-theory-practice-second-edition-not-all-game-design-documents-are-created-equal-) (excerpt) |

**Evidence.** The matched source in `src/`, the original's records as the repository's tools read them, and the asset manifest.
Nothing from the game's pictures is reproduced, and its text is paraphrased with short quotations.
