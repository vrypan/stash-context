const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const version = @import("build.zig.zon").version;
    const build_options = b.addOptions();
    build_options.addOption([]const u8, "version", version);

    const stash = b.dependency("stash", .{});
    const stash_mod = stash.module("stash");
    const zooi = b.dependency("zooi", .{});
    const zooi_mod = zooi.module("zooi");

    const is_release_small = optimize == .small;
    const strip = optimize != .debug;

    const exe = b.addExecutable(.{
        .name = "stash-context-tui",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .strip = strip,
            .single_threaded = true,
            .omit_frame_pointer = if (is_release_small) true else null,
            .unwind_tables = if (is_release_small) .none else null,
        }),
    });
    exe.root_module.addOptions("build_options", build_options);
    exe.root_module.addImport("stash", stash_mod);
    exe.root_module.addImport("zooi", zooi_mod);
    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    const run_step = b.step("run", "Run stash-context-tui");
    run_step.dependOn(&run_cmd.step);

    const tui_test = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    tui_test.root_module.addOptions("build_options", build_options);
    tui_test.root_module.addImport("stash", stash_mod);
    tui_test.root_module.addImport("zooi", zooi_mod);
    const run_tui_test = b.addRunArtifact(tui_test);

    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_tui_test.step);
}
