# 微型GAME1-Won't Leave the Toilet

Play as a stubborn piece of poo that refuses to be flushed. Survive for **15 seconds** with at least one heart left. When the plunger marks your position, move away from the mark or jump to splash the hand. The splash interrupts the attack for 1.8 seconds and takes 4.5 seconds to recharge.

## Run the game

1. [Download the project ZIP](https://github.com/yangjiji233-ctrl/Microgame1-Wont-Leave-the-Toilet/archive/refs/heads/main.zip) and extract it.
2. Open the Godot Project Manager. Choose **Import**, select the extracted `project.godot` and wait for the artwork to import.
3. Press **F5** to play. The game starts in full screen. Click **English** on the left of the paper roll to switch to Chinese.

Tested on Windows with **Godot 4.7.2**, standard GDScript build, Compatibility renderer. No add-ons are required.

## Controls

| Action | Keyboard / mouse | Gamepad |
| --- | --- | --- |
| Navigate the menu | Arrow keys or mouse | D-pad |
| Select / skip instructions | Enter, Space or click | A |
| Swim left and right | A / D | Left stick or D-pad |
| Rise and dive | W / S | Left stick or D-pad |
| Jump and splash | Shift or left click | A |
| Return to menu | Esc | B |

Dive over the narrow opening on the right side of the bowl. The plunger cannot fit down the pipe, but the pressure can still hit you. Each hit costs one heart. After the result appears, the game returns to the menu automatically.

## Project guide

This repository contains the first microgame. The three scenes have matching scripts.

| Scene | What to look for |
| --- | --- |
| [main.tscn](scenes/main.tscn) · [main.gd](scripts/main.gd) | Menu buttons, language selection and starting a fresh round |
| [player.tscn](scenes/player.tscn) · [player.gd](scripts/player.gd) | Movement, the two collision shapes and the jump |
| [arena.tscn](scenes/arena.tscn) · [arena.gd](scripts/arena.gd) | Countdown, warning marker, plunger hit boxes, hearts and results |

The `art` folder includes PNGs and their Godot import settings. Godot generates its local `.godot` cache on first import.

## Development note

ChatGPT and Codex assisted with GDScript, scene setup, artwork integration, debugging and testing. The project was reviewed against the Week 1–9 materials. Tests covered both languages, winning and losing a round, switching collision shapes, splash timing and returning to the menu. Gamepad controls were checked with simulated input.
