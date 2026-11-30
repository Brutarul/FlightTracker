const std = @import("std");
const zz = @import("zigzag");

const Model = struct {
    origin: u8,
    departure_time: u8,
    arrival: u8,
    arrival_time: u8,
    flight_number: u8,
    aircraft: u8,
    aircraft_registration: u8,

    pub const Msg = union(enum) {
        key: zz.KeyEvent,
    };

    pub fn init(_: *Model, _: *zz.Context) zz.Cmd(Msg) {
        return .none;
    }

    pub fn update(_: *Model, msg: Msg, _: *zz.Context) zz.Cmd(Msg) {
        switch (msg) {
            .key => |k| {
                switch (k.key) {
                    .char => |c| switch (c) {
                        'q' => return .quit,
                        else => {},
                    },

                    .escape => return .quit,
                    else => {},
                }
            },
        }
        return .none;
    }

    pub fn view(_: *const Model, _: *const zz.Context) ![]const u8 {
        return "Hello World";
    }
};
pub fn main(init: std.process.Init) !void {
    var program = zz.Program(Model).init(init.gpa, init.io, init.environ_map);
    defer program.deinit();

    try program.run();
}
