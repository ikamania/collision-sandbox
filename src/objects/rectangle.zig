const c = @import("c");

const Body = @import("../physics/body.zig").Body;
const Vec2 = @import("../physics/body.zig").Vec2;
const Color = @import("color.zig").Color;

pub const Corner = enum {
    top_left,
    top_right,
    bottom_left,
    bottom_right,
};

pub const Rectangle = struct {
    body: Body,
    width: f32,
    height: f32,
    color: Color,

    pub fn init(position: Vec2, velocity: Vec2, width: f32, height: f32, color: Color, restitution: f32, mass: f32) Rectangle {
        return .{ .body = .{
            .position = position,
            .velocity = velocity,
            .width = width,
            .height = height,
            .restitution = restitution,
            .mass = mass,
        }, .width = width, .height = height, .color = color };
    }

    pub fn getCorner(self: *Rectangle, corner: Corner) Vec2 {
        const x = self.body.position.x;
        const y = self.body.position.y;

        return switch (corner) {
            .top_left => .{ .x = x, .y = y },
            .top_right => .{ .x = x + self.width, .y = y },
            .bottom_left => .{ .x = x, .y = y + self.height },
            .bottom_right => .{ .x = x + self.width, .y = y + self.height },
        };
    }

    pub fn getCenter(self: *Rectangle) Vec2 {
        return .{
            .x = self.body.position.x + self.width / 2,
            .y = self.body.position.y + self.height / 2,
        };
    }
};
