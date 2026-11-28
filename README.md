# collision sandbox

A 2D collision simulation built from scratch in Zig and rendered with CSFML. The project implements a physics system with gravity, AABB collision detection, and impulse-based collision response.

**The collision system can also be used to calculate the digits of π by simulating elastic collisions between two bodies and a wall. 
It's a neat demonstration of how a simple physics simulation can produce a surprisingly mathematical result.**

## Build and run

```sh
zig build        # Build the project
zig build run    # Build and launch the simulation
```

Requires Zig 0.17.1+ and the CSFML development libraries (`csfml-graphics`, `csfml-window`, `csfml-system`).
