const Shape = @import("../objects/shape.zig").Shape;
const Circle = @import("../objects/circle.zig").Circle;
const Rectangle = @import("../objects/rectangle.zig").Rectangle;

const Vec2 = @import("body.zig").Vec2;
const Body = @import("body.zig").Body;

const Collision = struct {
    normal: Vec2,
    penetration: f32,
};

pub const CollisionSystem = struct {
    pub fn handleCollisions(shapes: []Shape, width: f32, height: f32) void {
        // resolving the collision between A and B can affect the collision between B and C!!
        for (shapes, 0..) |*shape_a, i| {
            for (shapes[i + 1 ..]) |*shape_b| {
                const body_a: *Body = shape_a.getBody();
                const body_b: *Body = shape_b.getBody();

                if (detectCollision(shape_a, shape_b)) |collision| {
                    separateBodies(body_a, body_b, collision);
                    resolveCollision(body_a, body_b, collision);
                }
                // !!
                resolveBounds(body_a, width, height);
                resolveBounds(body_b, width, height);
            }
        }
    }

    fn detectCollision(a: *Shape, b: *Shape) ?Collision {
        return switch (a.*) {
            .circle => |*circle_a| switch (b.*) {
                .circle => |*circle_b| circleToCircle(circle_a, circle_b),
                .rectangle => |*rect_b| circleToRectangle(circle_a, rect_b),
            },
            .rectangle => |*rect_a| switch (b.*) {
                .circle => |*circle_b| rectangleToCircle(rect_a, circle_b),
                .rectangle => |*rect_b| rectangleToRectangle(rect_a, rect_b),
            },
        };
    }

    fn rectangleToRectangle(rect_a: *Rectangle, rect_b: *Rectangle) ?Collision {
        const a_top_left = rect_a.getCorner(.top_left);
        const a_bottom_right = rect_a.getCorner(.bottom_right);

        const b_top_left = rect_b.getCorner(.top_left);
        const b_bottom_right = rect_b.getCorner(.bottom_right);

        const overlap_x = @min(a_bottom_right.x, b_bottom_right.x) - @max(a_top_left.x, b_top_left.x);
        const overlap_y = @min(a_bottom_right.y, b_bottom_right.y) - @max(a_top_left.y, b_top_left.y);

        if (overlap_x <= 0 or overlap_y <= 0) return null;

        const center_a = rect_a.getCenter();
        const center_b = rect_b.getCenter();

        if (overlap_x < overlap_y) {
            return .{
                .normal = .{
                    .x = if (center_a.x < center_b.x) -1 else 1,
                    .y = 0,
                },
                .penetration = overlap_x,
            };
        }
        return .{
            .normal = .{
                .x = 0,
                .y = if (center_a.y < center_b.y) -1 else 1,
            },
            .penetration = overlap_y,
        };
    }

    fn circleToCircle(circle_a: *Circle, circle_b: *Circle) ?Collision {
        const center_a = circle_a.getCenter();
        const center_b = circle_b.getCenter();

        const dx = center_a.x - center_b.x;
        const dy = center_a.y - center_b.y;

        const radius_sum = circle_a.radius + circle_b.radius;
        const distance_squared = dx * dx + dy * dy;

        if (distance_squared >= radius_sum * radius_sum) return null;

        const distance = @sqrt(distance_squared);

        if (distance == 0) {
            return .{
                .normal = .{ .x = 1, .y = 0 },
                .penetration = radius_sum,
            };
        }
        return .{
            .normal = .{
                .x = dx / distance,
                .y = dy / distance,
            },
            .penetration = radius_sum - distance,
        };
    }

    fn circleToRectangle(circle: *Circle, rect: *Rectangle) ?Collision {
        const center = circle.getCenter();

        const top_left = rect.getCorner(.top_left);
        const bottom_right = rect.getCorner(.bottom_right);

        const closest = Vec2{
            .x = @max(top_left.x, @min(center.x, bottom_right.x)),
            .y = @max(top_left.y, @min(center.y, bottom_right.y)),
        };

        const dx = center.x - closest.x;
        const dy = center.y - closest.y;

        const distance_squared = dx * dx + dy * dy;

        if (distance_squared > circle.radius * circle.radius) return null;

        const distance = @sqrt(distance_squared);

        // center is inside the rectangle.
        if (distance == 0) {
            const rect_center = rect.getCenter();

            const diff_x = center.x - rect_center.x;
            const diff_y = center.y - rect_center.y;

            const distance_x = rect.width / 2 - @abs(diff_x);
            const distance_y = rect.height / 2 - @abs(diff_y);

            // push the circle out through its nearest rectangle edge.
            if (distance_x < distance_y) {
                return .{
                    .normal = .{
                        .x = if (diff_x >= 0) 1 else -1,
                        .y = 0,
                    },
                    .penetration = circle.radius + distance_x,
                };
            }
            return .{
                .normal = .{
                    .x = 0,
                    .y = if (diff_y >= 0) 1 else -1,
                },
                .penetration = circle.radius + distance_y,
            };
        }
        return .{
            .normal = .{
                .x = dx / distance,
                .y = dy / distance,
            },
            .penetration = circle.radius - distance,
        };
    }

    fn rectangleToCircle(rect: *Rectangle, circle: *Circle) ?Collision {
        if (circleToRectangle(circle, rect)) |collision| {
            return .{
                .normal = .{
                    .x = -collision.normal.x,
                    .y = -collision.normal.y,
                },
                .penetration = collision.penetration,
            };
        }
        return null;
    }

    fn separateBodies(
        body_a: *Body,
        body_b: *Body,
        collision: Collision,
    ) void {
        const inv_mass_a = 1.0 / body_a.mass;
        const inv_mass_b = 1.0 / body_b.mass;

        const total_inv_mass = inv_mass_a + inv_mass_b;

        const correction = collision.penetration / total_inv_mass;

        body_a.position.x += collision.normal.x * correction * inv_mass_a;
        body_a.position.y += collision.normal.y * correction * inv_mass_a;

        body_b.position.x -= collision.normal.x * correction * inv_mass_b;
        body_b.position.y -= collision.normal.y * correction * inv_mass_b;
    }

    fn resolveCollision(
        body_a: *Body,
        body_b: *Body,
        collision: Collision,
    ) void {
        const relative_velocity = Vec2{ .x = body_a.velocity.x - body_b.velocity.x, .y = body_a.velocity.y - body_b.velocity.y };
        const velocity_along_normal = relative_velocity.x * collision.normal.x + relative_velocity.y * collision.normal.y;

        if (velocity_along_normal >= 0) return;

        const inv_mass_a = 1.0 / body_a.mass;
        const inv_mass_b = 1.0 / body_b.mass;

        const restitution = @min(body_a.restitution, body_b.restitution); // !

        const j = -(1.0 + restitution) * velocity_along_normal / (inv_mass_a + inv_mass_b);

        body_a.velocity.x += j * collision.normal.x * inv_mass_a;
        body_a.velocity.y += j * collision.normal.y * inv_mass_a;

        body_b.velocity.x -= j * collision.normal.x * inv_mass_b;
        body_b.velocity.y -= j * collision.normal.y * inv_mass_b;
    }

    fn resolveBounds(
        body: *Body,
        width: f32,
        height: f32,
    ) void {
        if (body.position.x < 0) {
            body.position.x = 0;
            body.velocity.x = -body.velocity.x * body.restitution;
        }

        if (body.position.x + body.width > width) {
            body.position.x = width - body.width;
            body.velocity.x = -body.velocity.x * body.restitution;
        }

        if (body.position.y < 0) {
            body.position.y = 0;
            body.velocity.y = -body.velocity.y * body.restitution;
        }

        if (body.position.y + body.height > height) {
            body.position.y = height - body.height;
            body.velocity.y = -body.velocity.y * body.restitution;
        }
    }
};
