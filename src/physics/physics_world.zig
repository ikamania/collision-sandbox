const std = @import("std");

const Shape = @import("../objects/shape.zig").Shape;
const Vec2 = @import("body.zig").Vec2;
const Body = @import("body.zig").Body;

const CollisionSystem = @import("collision_system.zig").CollisionSystem;

const GRAVITY: f32 = 9.8;

pub const PhysicsWorld = struct {
    pub fn update(
        shapes: []Shape,
        dt: f32,
        substeps: u32,
        gravity: bool,
        integrate_position: bool,
        handle_collision: bool,
        width: f32,
        height: f32,
    ) void {
        const sub_dt = dt / @as(f32, @floatFromInt(substeps));

        for (0..substeps) |_| {
            if (gravity)
                applyGravity(shapes, sub_dt);

            if (integrate_position)
                integratePositions(shapes, sub_dt);

            if (handle_collision)
                CollisionSystem.handleCollisions(shapes, width, height);
        }
    }

    pub fn applyGravity(shapes: []Shape, dt: f32) void {
        for (shapes) |*shape| {
            const body = shape.getBody();

            body.velocity.y += GRAVITY * body.mass * dt; // !!
        }
    }

    pub fn integratePositions(shapes: []Shape, dt: f32) void {
        for (shapes) |*shape| {
            const body = shape.getBody();

            body.position.x += body.velocity.x * dt;
            body.position.y += body.velocity.y * dt;
        }
    }
};
