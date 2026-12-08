const builtin = @import("builtin");
const std = @import("std");

const expected_zig_version: std.SemanticVersion = .{ .major = 0, .minor = 17, .patch = 0 };

comptime {
    if (builtin.zig_version.major != expected_zig_version.major or
        builtin.zig_version.minor != expected_zig_version.minor or
        builtin.zig_version.patch != expected_zig_version.patch)
    {
        @compileError(std.fmt.comptimePrint(
            "Phaethon requires Zig {f}, found {f}",
            .{ expected_zig_version, builtin.zig_version },
        ));
    }
}

pub fn build(b: *std.Build) void {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .x86_64,
        .cpu_model = .baseline,
        .os_tag = .windows,
        .abi = .gnu,
    });
    const optimize = b.standardOptimizeOption(.{});

    const release = b.addOptions();
    release.addOption([]const u8, "version", @import("build.zig.zon").version);
    const release_module = release.createModule();

    const logging = b.createModule(.{
        .root_source_file = b.path("src/logging.zig"),
        .target = target,
        .optimize = optimize,
    });
    const wire_types = b.createModule(.{
        .root_source_file = b.path("vendor/remielle/rmpb/src/pb.main.zig"),
        .target = target,
        .optimize = optimize,
    });
    const wire_desc = b.createModule(.{
        .root_source_file = b.path("vendor/remielle/rmpb/src/pb.main.desc.zig"),
        .target = target,
        .optimize = optimize,
    });
    const wire_stable = b.createModule(.{
        .root_source_file = b.path("vendor/remielle/rmpb/src/pb.stable.zig"),
        .target = target,
        .optimize = optimize,
    });

    const protocol = b.createModule(.{
        .root_source_file = b.path("src/protocol/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    protocol.addImport("wire_types", wire_types);
    protocol.addImport("wire_desc", wire_desc);
    protocol.addImport("wire_stable", wire_stable);
    protocol.addAnonymousImport("initial_xorpad", .{
        .root_source_file = b.path("assets/cnbeta350/initial_xorpad.bytes"),
    });

    const game = b.createModule(.{
        .root_source_file = b.path("src/game/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    game.addImport("protocol", protocol);

    const store = b.createModule(.{
        .root_source_file = b.path("src/storage/store.zig"),
        .target = target,
        .optimize = optimize,
    });
    store.addImport("game", game);
    store.addImport("protocol", protocol);

    const phaethon = b.createModule(.{
        .root_source_file = b.path("src/server/core.zig"),
        .target = target,
        .optimize = optimize,
    });
    phaethon.addImport("protocol", protocol);
    phaethon.addImport("game", game);
    phaethon.addImport("store", store);
    phaethon.addImport("release", release_module);
    phaethon.linkSystemLibrary("ws2_32", .{});
    phaethon.linkSystemLibrary("winhttp", .{ .use_pkg_config = .no });

    const server_module = b.createModule(.{
        .root_source_file = b.path("src/server/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    server_module.addImport("phaethon", phaethon);
    server_module.addImport("game", game);
    server_module.addImport("store", store);
    server_module.addImport("release", release_module);
    server_module.addImport("logging", logging);

    const server = b.addExecutable(.{
        .name = "Phaethon",
        .root_module = server_module,
    });
    const install_server = b.addInstallArtifact(server, .{});
    const install_assets = b.addInstallDirectory(.{
        .source_dir = b.path("assets/cnbeta350"),
        .install_dir = .bin,
        .install_subdir = "assets/cnbeta350",
    });
    const install_presets = b.addInstallDirectory(.{
        .source_dir = b.path("assets/presets"),
        .install_dir = .bin,
        .install_subdir = "assets/presets",
    });

    const build_server = b.step("build-server", "Build and install Phaethon and assets");
    build_server.dependOn(&install_server.step);
    build_server.dependOn(&install_assets.step);
    build_server.dependOn(&install_presets.step);
    b.getInstallStep().dependOn(build_server);

    const run_server = b.addRunArtifact(server);
    run_server.step.dependOn(build_server);
    run_server.addPassthruArgs();
    b.step("run", "Build and run Phaethon").dependOn(&run_server.step);
    b.step("serve", "Alias of run").dependOn(&run_server.step);

    const codec = b.createModule(.{
        .root_source_file = b.path("src/protocol/protobuf.zig"),
        .target = target,
        .optimize = optimize,
    });
    codec.addImport("wire_types", wire_types);
    codec.addImport("wire_desc", wire_desc);
    codec.addImport("wire_stable", wire_stable);
    const packet_head_bench = b.addExecutable(.{
        .name = "bench-packet-head",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/benchmarks/packet_head.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "codec", .module = codec }},
        }),
    });
    packet_head_bench.root_module.linkSystemLibrary("kernel32", .{ .use_pkg_config = .no });
    const run_bench = b.addRunArtifact(packet_head_bench);
    run_bench.has_side_effects = true;
    b.step("bench-packet-head", "Run PacketHead protobuf round-trip microbenchmark").dependOn(&run_bench.step);

    const tests = b.step("test", "Run all unit and fixed-port integration tests");
    const unit_tests = b.step("test-unit", "Run unit tests without fixed server ports");
    const integration_tests = b.step("test-integration", "Run core integration tests using fixed server ports");
    tests.dependOn(unit_tests);
    tests.dependOn(integration_tests);

    unit_tests.dependOn(&b.addRunArtifact(b.addTest(.{ .root_module = server_module })).step);

    const TestSpec = struct {
        path: []const u8,
        protocol: bool = true,
        game: bool = true,
        store: bool = true,
        phaethon: bool = true,
        integration: bool = false,
    };
    for ([_]TestSpec{
        .{ .path = "src/protocol/tests.zig", .protocol = false, .game = false, .store = false, .phaethon = false },
        .{ .path = "src/game/tests.zig", .game = false, .store = false, .phaethon = false },
        .{ .path = "src/storage/tests.zig", .store = false, .phaethon = false },
        .{ .path = "src/server/tests.zig", .phaethon = false },
        .{ .path = "src/logging_test.zig", .protocol = false, .game = false, .store = false, .phaethon = false },
        .{ .path = "src/server/core_test.zig", .integration = true },
    }) |spec| {
        const unit = b.addTest(.{ .root_module = b.createModule(.{
            .root_source_file = b.path(spec.path),
            .target = target,
            .optimize = optimize,
        }) });
        unit.root_module.addImport("wire_types", wire_types);
        unit.root_module.addImport("wire_desc", wire_desc);
        unit.root_module.addImport("wire_stable", wire_stable);
        if (spec.protocol) unit.root_module.addImport("protocol", protocol);
        if (spec.game) unit.root_module.addImport("game", game);
        if (spec.store) unit.root_module.addImport("store", store);
        if (spec.phaethon) unit.root_module.addImport("phaethon", phaethon);
        unit.root_module.addImport("logging", logging);
        unit.root_module.addImport("release", release_module);
        unit.root_module.linkSystemLibrary("ws2_32", .{});
        unit.root_module.linkSystemLibrary("winhttp", .{ .use_pkg_config = .no });
        unit.root_module.addAnonymousImport("initial_xorpad", .{
            .root_source_file = b.path("assets/cnbeta350/initial_xorpad.bytes"),
        });
        const test_group = if (spec.integration) integration_tests else unit_tests;
        test_group.dependOn(&b.addRunArtifact(unit).step);
    }
}
