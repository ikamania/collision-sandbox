const std = @import("std");

const ObjectManager = @import("../core/object_manager.zig").ObjectManager;
const Circle = @import("../objects/circle.zig").Circle;
const Rectangle = @import("../objects/rectangle.zig").Rectangle;
const Color = @import("../objects/color.zig").Color;

pub fn addRandomShapes(
    objectManager: *ObjectManager,
    count: usize,
    size: f32,
    width: f32,
    height: f32,
) void {
    var prng = std.Random.DefaultPrng.init(42);
    const rand = prng.random();

    for (0..count) |i| {
        const x = rand.float(f32) * width;
        const y = rand.float(f32) * height;

        const velocity = 1000.0;
        const vx = (rand.float(f32) * 2 - 1) * velocity;
        const vy = (rand.float(f32) * 2 - 1) * velocity;

        const color = Color{
            .red = rand.int(u8),
            .green = rand.int(u8),
            .blue = rand.int(u8),
        };

        if (i % 2 == 0) {
            objectManager.addShape(.{
                .rectangle = Rectangle.init(
                    .{ .x = x, .y = y },
                    .{ .x = vx, .y = vy },
                    size,
                    size,
                    color,
                    0.7,
                    18.0,
                ),
            });
        } else {
            objectManager.addShape(.{
                .circle = Circle.init(
                    .{ .x = x, .y = y },
                    .{ .x = vx, .y = vy },
                    size / 2,
                    color,
                    0.7,
                    18.0,
                ),
            });
        }
    }
}
