# Casino Royale

A first-person casino set in Las Vegas in 1966. Play solo or join a Party with up to eight players. All games use play money.

**[Download the latest Windows x64 build](https://github.com/cerberya/Casino-Royale/releases/latest/download/Casino-Royale-Windows-x64.zip)** · [Release notes and checksums](https://github.com/cerberya/Casino-Royale/releases/latest)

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
