const Shape = @import("../objects/shape.zig").Shape;

const CollisionSystem = @import("collision_system.zig").CollisionSystem;

pub const PhysicsWorld = struct {
    gravity: f32,
    substeps: u32,

    pub fn update(
        self: *PhysicsWorld,
        shapes: []Shape,
        dt: f32,
        gravity: bool,
        integrate_position: bool,
        handle_collision: bool,
        width: f32,
        height: f32,
    ) void {
        const sub_dt = dt / @as(f32, @floatFromInt(self.substeps));

        for (0..self.substeps) |_| {
            if (gravity)
                self.applyGravity(shapes, sub_dt);

            if (integrate_position)
                self.integratePositions(shapes, sub_dt);

            if (handle_collision)
                CollisionSystem.handleCollisions(shapes, width, height);
        }
    }

    fn applyGravity(self: *PhysicsWorld, shapes: []Shape, dt: f32) void {
        for (shapes) |*shape| {
            const body = shape.getBody();

            body.velocity.y += self.gravity * body.mass * dt; // !!
        }
    }

    fn integratePositions(self: *PhysicsWorld, shapes: []Shape, dt: f32) void {
        _ = self;

        for (shapes) |*shape| {
            const body = shape.getBody();

            body.position.x += body.velocity.x * dt;
            body.position.y += body.velocity.y * dt;
        }
    }
};
