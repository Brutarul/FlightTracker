const std = @import("std");
const zz = @import("zigzag");
const client = @import("./api/client.zig");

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

    pub fn view(_: *const Model, ctx: *const zz.Context) ![]const u8 {
        var title_style = zz.Style{};
        title_style = title_style.bold(true);
        title_style = title_style.fg(zz.Color.blue);
        title_style = title_style.inline_style(true);

        var box_style = zz.Style{};
        box_style = box_style.borderAll(zz.Border.rounded);
        box_style = box_style.borderForeground(zz.Color.gray(15));
        box_style = box_style.paddingAll(1);

        const title = try title_style.render(ctx.allocator, "TUI Flight Tracker");
        const box = try box_style.render(ctx.allocator, "Figure a way to insert the Flight data via the Simbrief API");

        // Help UI Element
        var help_style = zz.Style{};
        help_style = help_style.fg(zz.Color.gray(12));
        help_style = help_style.inline_style(true);
        const help_text = "Press Q or escape to Exit ";
        const help = try help_style.render(ctx.allocator, help_text);

        // Get the max width of all elements for proper centering
        const box_width = zz.measure.maxLineWidth(box);
        const help_width = zz.measure.width(help);
        const title_width = zz.measure.width(title);
        const max_width = @max(box_width, @max(help_width, title_width));

        // Center all elements to the max width
        const centered_title = try zz.place.place(
            ctx.allocator,
            max_width,
            1,
            .center,
            .top,
            title,
        );

        const centered_box = try zz.place.place(
            ctx.allocator,
            max_width,
            zz.measure.height(box),
            .center,
            .top,
            box,
        );

        const centered_help = try zz.place.place(
            ctx.allocator,
            max_width,
            1,
            .center,
            .top,
            help,
        );

        // Build content
        const content = try std.fmt.allocPrint(
            ctx.allocator,
            "{s}\n{s}\n{s}",
            .{ centered_title, centered_box, centered_help },
        );

        // Center the content in the terminal
        const centered = try zz.place.place(
            ctx.allocator,
            ctx.width,
            ctx.height,
            .center,
            .middle,
            content,
        );

        return centered;
    }
};
pub fn main(init: std.process.Init) !void {
    var program = zz.Program(Model).init(init.gpa, init.io, init.environ_map);
    defer program.deinit();

    try program.run();
}
