# Casino Royale

A first-person casino set in Las Vegas in 1966. Play solo or join a Party with up to eight players. All games use play money.

**[Download the latest Windows x64 build](https://github.com/cerberya/Casino-Royale/releases/latest/download/Casino-Royale-Windows-x64.zip)** · [Release notes and checksums](https://github.com/cerberya/Casino-Royale/releases/latest)

[![Casino floor with a red carpet between the gaming tables](docs/screenshots/casino-floor.png)](docs/screenshots/casino-floor.png)

| Blackjack | Roulette |
| :---: | :---: |
| [![A hand of blackjack facing the dealer](docs/screenshots/blackjack.png)](docs/screenshots/blackjack.png) | [![Roulette wheel and betting layout](docs/screenshots/roulette.png)](docs/screenshots/roulette.png) |
| **Billiards in the Green Room** | **PELIDES rooftop** |
| [![Pool table beside the bar overlooking the city](docs/screenshots/billiards.png)](docs/screenshots/billiards.png) | [![Rooftop fire pit beneath the night sky](docs/screenshots/rooftop.png)](docs/screenshots/rooftop.png) |

## System requirements

The Windows build runs on **64-bit Windows (x86-64)** and uses Godot’s Forward+ renderer. Use a current graphics driver with Vulkan support. The game starts in a 1280 × 720 window and uses a keyboard and mouse.

Allow **3 GB of free space** for the download and extraction together. The ZIP is about 1.2 GB, and the extracted game with both films takes about 1.34 GB.

These hardware targets are estimates. Minimum specifications and frame rates have not been benchmarked.

| Component | Suggested for 720p | Recommended for 1080p |
| --- | --- | --- |
| Windows | Windows 10 x64 | Windows 11 x64 |
| Processor | Intel Core i5-8400 or AMD Ryzen 5 2600 | Intel Core i5-12400 or AMD Ryzen 5 5600 |
| Memory | 8 GB RAM | 16 GB RAM |
| Graphics | GeForce GTX 1650 or Radeon RX 570 | GeForce RTX 3060 or Radeon RX 6600 XT |
| Video memory | 4 GB | 8 GB or more |

## Getting started

Anyone can download the game or [Godot source ZIP](https://github.com/cerberya/Casino-Royale/archive/refs/heads/main.zip) without signing in.

1. Download `Casino-Royale-Windows-x64.zip` from the release assets. The automatic source archives contain repository files only.
2. Extract the entire ZIP. Keep the `Films` folder beside `Casino Royale.exe`.
3. Launch `Casino Royale.exe` on 64-bit Windows. Look for the red and cream CR chip icon.

Single-player works offline. Online Party sessions and streamed films need internet access. Cinema playback uses Microsoft Edge WebView2. For Party mode, everyone should use the same build.

## Controls

| Key | Action |
| --- | --- |
| WASD and mouse | Move and look around |
| Shift | Hurry |
| E | Interact with a table, door, or button |
| Tab | Open the action wheel |
| Tab, then G | Open a beer |
| Esc | Open the menu |

To ride together, call the elevator with **E** and wait for everyone to step inside. Aim at a floor button and press **E**. Everyone inside travels together.

[Changelog](CHANGELOG.md) · [Development roadmap](TODO.md)

## Run from source

Clone the main branch or [download its source ZIP](https://github.com/cerberya/Casino-Royale/archive/refs/heads/main.zip). Extract the ZIP before opening the project. The earlier Windows release tags predate the source import.

1. Import `project.godot` in Godot 4.6.3 and let the editor finish importing the assets.
2. Press **F5** to run the game. The main scene builds the rooms at runtime.
3. To build for Windows, install the matching Godot export templates and export the **Windows Desktop** preset to `release/Casino Royale.exe`. For local film playback, copy the Films folder from the Windows release alongside the executable.

The project includes runtime models, textures, audio, shaders and the cinema helper. The optional art generation scripts need additional inputs, including the original Artemis and player models, which are omitted from Git. You can run and export the game without regenerating the art.

See the [game guide](GAME_GUIDE.md) for controls and tests, and the [relay guide](relay/README.md) for multiplayer hosting.
