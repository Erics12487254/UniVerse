# Galactic Mart — Godot Environment

This Godot 4 project contains the visual supermarket environment, a first-person store owner, simple shelf placement, and manual shelf restocking. The shopper and cashier models are static visual placeholders. There is no customer behavior, shopping or purchase logic, transaction inventory, machine learning, or cybersecurity system.

## Project structure

- `scenes/galactic_mart.tscn` — main scene, fixtures, visual characters, lighting, camera, waypoint nodes, and control panel.
- `scenes/store_owner.tscn` and `scripts/store_owner.gd` — first-person player, movement, mouse look, and restocking interaction.
- `scenes/stocked_display.tscn` and `scripts/stocked_display.gd` — fixture collision, stock labels, and example product visuals.
- `scripts/store_layout.gd` — builds the tiled floor, modular walls, and their collision.
- `scripts/layout_mode.gd` — grid-snapped fixture placement with bounds and overlap checks.
- `scripts/simulation_hud.gd` — handles Start, Pause, Reset, and keyboard shortcuts.
- `assets/models/` — GLB models used by this scene, copied from the supplied LowPolySupermarketKit Free Sampler.

The customer-simulation waypoint nodes are `StoreLayout/Locations/Entrance`, `StoreLayout/Locations/ShelfArea`, and `StoreLayout/Locations/Checkout`.

## Run

Open `project.godot` with Godot 4 and press **F6** to run the main scene, or **F5** to run the project. The first-person and stocking controls are shown in the upper-left panel:

- **WASD** or **arrow keys** to move; mouse to look.
- **V** toggles mouse capture; **Esc** releases it.
- Aim at a shelf or display and press **E** to add five units of stock. The stock label and example product row update; this does not implement purchases or transactions.
- **L** enters or exits layout mode. Click a shelf/display to move it, move the mouse to position it on the 1 m grid, and click again to confirm.
- **Q/E** rotate the selected display in 90-degree steps. Right-click or **Esc** cancels the current placement; **L** exits layout mode.
- **Start** resumes, **Pause** pauses, and **Reset** reloads the scene. **Space** toggles pause; **R** resets.

The shopper is a stationary visual placeholder only. Layout placement blocks positions beyond the store bounds and overlaps with other displays, walls, and the checkout.

## Headless smoke test

From this directory, run `Godot --headless --path . --script res://tests/test_environment.gd` to check scene setup, stocking visuals, waypoint nodes, and placement bounds/overlap rules.

The project is configured for Godot's Compatibility renderer.
