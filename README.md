# ATARI BREAKOUT – 16-bit x86 Assembly Game

<p align="center">
  <img src="screenshots/front.png" width="640" alt="Front screen: BREAKOUT in big rainbow letters, how to play, points guide and high score">
</p>

A fully playable Atari Breakout–style arcade game written in 16-bit x86 assembly (NASM) for MS-DOS / DOSBox.

It started as a solo university project for the course COAL (Computer Organization and Assembly Language), with the goal of practicing low-level programming, hardware interaction, and game logic in pure assembly. It has since been improved with new screens, paddle angle control, and a round of bug fixes.

| Gameplay | Game over |
| :---: | :---: |
| <img src="screenshots/gameplay.png" width="400" alt="Gameplay: bricks across the full width, the ball, the paddle and a falling power-up"> | <img src="screenshots/game-over.png" width="400" alt="Game over screen with the results box and the new high score message"> |

## Quick start

`COAL.COM` in this repo is ready to run. Download the repo, then type this in DOSBox, using your own folder path:

```
mount c C:\path\to\COAL-Project
c:
coal.com
```

## Controls

| Key | Action |
| --- | --- |
| ENTER | Start the game, or play again after game over |
| Left / Right arrow | Move the paddle |
| ESC | Exit |

## Features

**Bricks**
- 4 rows × 10 bricks = 40 bricks per level, across the full width of the screen
- Points depend on the row: red 40, yellow 30, green 20, cyan 10

**Paddle and ball**
- Where the ball lands on the paddle decides where it goes: the middle sends it up at the normal angle, the edges send it out wide
- The ball gets faster with every level, up to level 5

**Power-ups** (each broken brick has a 1 in 16 chance to drop one, one at a time)
- **Big Paddle** – paddle grows from 8 to 12 columns
- **Double Points** – bricks are worth ×2
- **Extra Life** – adds one life

Big Paddle and Double Points last until you lose a life or finish the level.

**Screens**
- Front screen with the controls, points guide and high score
- Score, lives, level and high score along the top during play
- Game over screen with the final score, high score and level reached, plus a message when you set a new record

**Also**
- The high score is kept in `HISCORE.DAT` between games
- PC speaker sounds for paddle hits, brick hits, losing a life and power-ups

## What's new (December 2026)

- Redesigned front and game over screens, and ENTER to play again
- Bricks fill the whole screen width
- The paddle controls the ball's angle
- Game speed follows the screen refresh, so a faster CPU setting in DOSBox no longer speeds it up
- Fixed: every power-up turned out to be Big Paddle
- Fixed: the paddle could not reach the last two columns on the right
- Fixed: pressing ESC during a game lost a new high score
- Fixed: scores above 32767 never counted as a high score
- Fixed: several drawing glitches with the big paddle, falling power-ups and the score line

## Build

You need [NASM](https://www.nasm.us/) and DOSBox (or MS-DOS / FreeDOS).

```
nasm -f bin coal.asm -o coal.com
```

Run it in a normal terminal if NASM is installed on your computer, or inside DOSBox if you have the DOS version of `nasm.exe` in the mounted folder.

## How it works

### Execution model
- 16-bit real mode, `.COM` executable (`org 0x100`)
- A single segment for code and data

### Main flow
1. `_start` sets 80×25 text mode, hides the cursor, loads the high score and shows the front screen.
2. ENTER seeds the random numbers and calls `init_game`, which resets the ball, paddle, score, lives, level and bricks.
3. `game_loop` repeats these steps once per screen refresh:
   - `handle_input` – read the arrow keys and ESC without blocking
   - `do_frame_delay` – wait for the next screen refresh
   - `update_powerup` – move a falling power-up
   - `update_ball` – move the ball and check for collisions
   - `check_game_state` – detect level complete or game over
4. The loop ends when `game_state` is no longer `STATE_PLAYING`. `STATE_REPLAY` starts a new game and `STATE_EXIT` returns to DOS.

### Graphics
- Everything is written directly to text mode video memory at segment `0xB800`. Each cell is 2 bytes: a character and a color attribute.
- The big letters are stored as bitmaps, one bit per column, and drawn with full block characters.
- Each brick is 7 full blocks and 1 half block, which leaves a thin gap between bricks.

### Timing
- `wait_frames` polls VGA port `3DAh` for the vertical retrace, about 70 times a second, so the game does not speed up on a faster CPU.

### Ball and paddle
- The paddle is split into quarters. A small table, `ball_angles`, gives the horizontal speed for each one: -2, -1, 1 or 2 columns per step.

### Input
- BIOS keyboard interrupt `INT 16h`: `AH=01h` checks for a key without blocking, and `AH=00h` reads it. Scan codes identify the arrows, ENTER and ESC.

### High score file
- DOS interrupt `INT 21h`: `3Dh` open, `3Ch` create, `3Fh` read, `40h` write, `3Eh` close.
- `HISCORE.DAT` holds one 16-bit number, so the highest possible score is 65535. Delete the file to reset the high score.

### Random power-ups
- `random` is a 16-bit linear congruential generator. It is seeded from the BIOS timer (`INT 1Ah`) at the moment you press ENTER.

### Sound
- Tones come from the PC speaker through the timer chip (ports `42h` and `43h`) and the speaker control port `61h`. `INT 15h / AH=86h` sets how long each one lasts.

## Project structure

| File | What it is |
| --- | --- |
| `coal.asm` | Full source code |
| `COAL.COM` | The game, ready to run |
| `HISCORE.DAT` | Saved high score |
| `screenshots/` | Pictures used in this README |

Main routines in `coal.asm`:

| Part | Routines |
| --- | --- |
| Game flow | `_start`, `init_game`, `reset_level`, `game_loop`, `check_game_state` |
| Input and timing | `handle_input`, `do_frame_delay`, `wait_frames` |
| Ball | `update_ball`, `move_ball`, `check_wall_x`, `check_wall_y`, `check_paddle_hit`, `check_brick_hit`, `check_ball_lost` |
| Power-ups | `try_spawn_powerup`, `random`, `move_powerup`, `activate_powerup` |
| Score | `get_brick_score`, `check_high_score`, `load_high_score`, `save_high_score` |
| Drawing | `draw_bricks`, `draw_paddle`, `draw_ball`, `draw_score`, `draw_lives`, `draw_level`, `draw_high_score` |
| Screens | `show_welcome_screen`, `show_level_complete`, `show_gameover_screen`, `show_new_high_score` |
| Screen building blocks | `draw_big_text`, `draw_box`, `draw_brick_strip`, `draw_text_list`, `write_string`, `write_number` |
| Sound | `sound_paddle`, `sound_brick`, `sound_life_lost`, `sound_powerup` |

## Educational focus

This project was created for COAL (Computer Organization and Assembly Language) to practice:

- Using CPU registers, memory and the stack in real mode
- Calling BIOS and DOS interrupts directly
- Working with hardware: PC speaker, timer and text mode video memory
- Building a complete game loop in pure assembly
- Managing state, collisions, scoring and saved data by hand
