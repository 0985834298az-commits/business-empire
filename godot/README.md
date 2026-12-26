# BUSINESS EMPIRE — Godot prototype

This is the first native Godot 4 project for BUSINESS EMPIRE. The existing root-level web prototype remains unchanged.

## Open
1. Install Godot 4.x from https://godotengine.org/download/
2. Import this folder (godot/project.godot) as a project.
3. Press F6/F5 to run the scene/project.

## Prototype slice
- Isometric 6×6 plot grid rendered in 2D.
- Tap a free plot to build a shop, warehouse, factory, or office.
- One day per turn; buildings generate income and operating costs.
- Cash, day, reputation and building layout save locally with ConfigFile.

## Current limitations
This is an early gameplay slice. Art is placeholder vector drawing; production chains, staffing, suppliers, country markets, localization, audio, touch-optimized responsive layouts and iOS export are future milestones.

## iPhone
A signed iOS build requires Godot export templates and Apple's Xcode/signing workflow. The project is designed for landscape orientation and will be tuned on real-device builds.
