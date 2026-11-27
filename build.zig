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
        .root_source_file = b.path("assets/cnbeta345/initial_xorpad.bytes"),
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
        .source_dir = b.path("assets/cnbeta345"),
        .install_dir = .bin,
        .install_subdir = "assets/cnbeta345",
    });

    const build_server = b.step("build-server", "Build and install Phaethon and assets");
    build_server.dependOn(&install_server.step);
    build_server.dependOn(&install_assets.step);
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

    for ([_][]const u8{
        "src/protocol/prng.zig",
        "src/protocol/xorpad_test.zig",
        "src/protocol/frame_test.zig",
        "src/protocol/crypto_test.zig",
        "src/protocol/kcp_test.zig",
        "src/protocol/protobuf_test.zig",
        "src/game/ext_proto.zig",
        "src/game/world.zig",
        "src/game/assets_test.zig",
        "src/game/player_test.zig",
        "src/game/messages_test.zig",
        "src/server/http_test.zig",
        "src/server/transport_test.zig",
        "src/storage/store_test.zig",
        "src/storage/backups_test.zig",
        "src/storage/lease_test.zig",
        "src/server/core.zig",
        "src/server/config_test.zig",
        "src/logging_test.zig",
        "src/server/core_test.zig",
    }) |path| {
        const unit = b.addTest(.{ .root_module = b.createModule(.{
            .root_source_file = b.path(path),
            .target = target,
            .optimize = optimize,
        }) });
        unit.root_module.addImport("wire_types", wire_types);
        unit.root_module.addImport("wire_desc", wire_desc);
        unit.root_module.addImport("wire_stable", wire_stable);
        unit.root_module.addImport("protocol", protocol);
        unit.root_module.addImport("game", game);
        unit.root_module.addImport("store", store);
        unit.root_module.addImport("phaethon", phaethon);
        unit.root_module.addImport("logging", logging);
        unit.root_module.addImport("release", release_module);
        unit.root_module.linkSystemLibrary("ws2_32", .{});
        unit.root_module.addAnonymousImport("initial_xorpad", .{
            .root_source_file = b.path("assets/cnbeta345/initial_xorpad.bytes"),
        });
        const test_group = if (std.mem.eql(u8, path, "src/server/core_test.zig")) integration_tests else unit_tests;
        test_group.dependOn(&b.addRunArtifact(unit).step);
    }
}
