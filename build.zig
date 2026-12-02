const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const day01 = b.addExecutable(.{
        .name = "day01",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/day01.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{},
        }),
    });

    const day02 = b.addExecutable(.{
        .name = "day02",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/day02.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{},
        }),
    });

    b.installArtifact(day01);
    b.installArtifact(day02);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(day01);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    run_cmd.addPassthruArgs();

    const day01_tests = b.addTest(.{
        .root_module = day01.root_module,
    });

    const run_day01_tests = b.addRunArtifact(day01_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_day01_tests.step);
}
