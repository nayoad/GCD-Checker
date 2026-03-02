# GCD Checker

A lightweight World of Warcraft addon that **logs and displays your Global Cooldown (GCD) durations** in real-time as a scrolling on-screen list.

## Features

- Detects the GCD after each successful player spell cast using `UNIT_SPELLCAST_SUCCEEDED`.
- Reads the GCD length via `GetSpellCooldown(61304)` (the hidden GCD reference spell), deferred by one tick with `C_Timer.After(0, ...)` to ensure cooldown data is up-to-date.
- Ignores non-GCD cooldowns (durations > 1.6 s).
- Displays up to 30 entries (configurable) newest-first in a draggable, semitransparent frame.
- Pure Lua — no external libraries required.

## Installation

1. **Download** or clone this repository.
2. Copy the **`GCD-Checker`** folder (the one that contains `GCD-Checker.toc` and `GCD-Checker.lua`) into your WoW addons directory:
   - **Windows:** `C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns\`
   - **macOS:** `/Applications/World of Warcraft/_retail_/Interface/AddOns/`
3. Launch (or reload) World of Warcraft.
4. On the character-select screen click **AddOns** and make sure *GCD Checker* is enabled.
5. Log in — the GCD Checker frame will appear in the centre of your screen and begin logging immediately.

## Configuration

Open `GCD-Checker/GCD-Checker.lua` and adjust the constant near the top of the file:

```lua
-- Maximum number of GCD entries to keep in the list.
local MAX_ENTRIES = 30
```

Change `30` to any positive integer and reload your UI (`/reload`).

## Interface Version

The `.toc` file currently targets **Interface 110007** (The War Within 11.0.7).  
If you are playing a different WoW version, update the `## Interface:` line in `GCD-Checker.toc` to match your client's interface number (visible in the game's system panel or via `/dump select(4, GetBuildInfo())`).

## Usage

- **Drag** the frame anywhere on your screen by left-click-dragging.
- Cast spells normally; each GCD will be logged and shown in the list (newest at the top).

## License

This project is released into the public domain. Use freely.
