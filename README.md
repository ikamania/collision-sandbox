# collision sandbox

A 2D collision simulation built from scratch in Zig and rendered with CSFML. The project implements a physics system with gravity, AABB collision detection, and impulse-based collision response.

## Galperin billiards experiment

An experimental version featuring the Galperin billiards experiment is available on the [`experiment/pi-calculation`](../../tree/experiment/pi-calculation) branch.

Two blocks with different masses collide elastically with each other and a wall. The number of collisions corresponds to the digits of π.

Higher mass ratios require more physics substeps to accurately detect collisions. Increasing the number of substeps can significantly impact performance, causing the simulation to become laggy.

- G. Galperin, *Playing Pool with π (The Number π from a Billiard Point of View)*, 2003. [Read the paper (PDF)](https://www.maths.tcd.ie/~lebed/Galperin.%20Playing%20pool%20with%20pi.pdf)

## Build and run

Requires Zig 0.17.1+ and the CSFML development libraries (`csfml-graphics`, `csfml-window`, `csfml-system`).

```sh
zig build        # Build the project
zig build run    # Build and launch the simulation
```
