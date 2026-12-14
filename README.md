# Farming Simulator 2 — Roblox

A faithful-mechanics 3D Roblox recreation of the original Farming Simulator 2.

## Current prototype

- Fixed camera framing rather than a freely rotating player camera.
- A small 3D farm with nine carrot plots.
- Click a ripe crop to harvest it.
- Harvesting awards server-controlled Money and EXP.
- Crops regrow after a short delay.
- HUD shows Money, Diamonds, Farm Level, and EXP.

## Project layout

- `src/shared/GameConfig.lua` — shared game and camera settings.
- `src/server/GameServer.server.lua` — builds the farm and validates harvest rewards on the server.
- `src/client/CameraController.client.lua` — locks the camera to the fixed view.
- `src/client/GameClient.client.lua` — HUD and crop-click input.

## Syncing with Roblox Studio

Run Rojo from the project folder:

```powershell
.\rojo.exe serve
```

Then connect the Rojo Studio plugin to `localhost:34872`. Pull the latest `main` branch first so the new `src` files are present locally.

This is the first playable foundation. Saving, shops, plot expansion, crafting, upgrades, achievements, and the other original systems will be ported in later steps.
