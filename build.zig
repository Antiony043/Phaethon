const builtin = @import("builtin");
const std = @import("std");

const expected_zig_version: std.SemanticVersion = .{ .major = 0, .minor = 17, .patch = 1 };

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
    const proto_pruner = b.addExecutable(.{
        .name = "prune-proto",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/prune_proto.zig"),
            .target = b.graph.host,
            .optimize = .ReleaseSmall,
        }),
    });
    const prune_proto = b.addRunArtifact(proto_pruner);
    prune_proto.addFileArg(b.path("vendor/remielle/rmpb/src/pb.main.zig"));
    prune_proto.addFileArg(b.path("vendor/remielle/rmpb/src/pb.main.desc.zig"));
    const pruned_wire_types = prune_proto.addOutputFileArg("pb.main.zig");
    const pruned_wire_desc = prune_proto.addOutputFileArg("pb.main.desc.zig");
    _ = prune_proto.addDepFileOutputArg("prune_proto.d");
    prune_proto.addDirectoryArg(b.path("src/protocol"));
    prune_proto.addDirectoryArg(b.path("src/game"));
    prune_proto.addDirectoryArg(b.path("src/storage"));
    prune_proto.addDirectoryArg(b.path("src/server"));
    prune_proto.addFileArg(b.path("tools/benchmarks/packet_head.zig"));
    const wire_types = b.createModule(.{
        .root_source_file = pruned_wire_types,
        .target = target,
        .optimize = optimize,
    });
    const wire_desc = b.createModule(.{
        .root_source_file = pruned_wire_desc,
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
    const install_assets_bincfg = b.addInstallDirectory(.{
        .source_dir = b.path("assets/cnbeta350/bincfg"),
        .install_dir = .bin,
        .install_subdir = "assets/cnbeta350/bincfg",
    });
    const install_assets_graphs = b.addInstallDirectory(.{
        .source_dir = b.path("assets/cnbeta350/graphs"),
        .install_dir = .bin,
        .install_subdir = "assets/cnbeta350/graphs",
    });
    const install_assets_world = b.addInstallDirectory(.{
        .source_dir = b.path("assets/cnbeta350/world"),
        .install_dir = .bin,
        .install_subdir = "assets/cnbeta350/world",
    });
    const install_assets_xorpad = b.addInstallFile(b.path("assets/cnbeta350/initial_xorpad.bytes"), "bin/assets/cnbeta350/initial_xorpad.bytes");
    const template_compiler = b.addExecutable(.{
        .name = "compile-templates",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/compile_templates.zig"),
            .target = b.graph.host,
            .optimize = .ReleaseSmall,
            .imports = &.{.{
                .name = "assets",
                .module = b.createModule(.{
                    .root_source_file = b.path("src/game/assets.zig"),
                    .target = b.graph.host,
                    .optimize = .ReleaseSmall,
                }),
            }},
        }),
    });
    const compile_templates = b.addRunArtifact(template_compiler);
    compile_templates.addDirectoryArg(b.path("assets/cnbeta350"));
    const compiled_templates = compile_templates.addOutputFileArg("templates.bin");
    _ = compile_templates.addDepFileOutputArg("compile_templates.d");
    const install_templates = b.addInstallFile(compiled_templates, "bin/assets/cnbeta350/templates.bin");
    const install_presets = b.addInstallDirectory(.{
        .source_dir = b.path("assets/presets"),
        .install_dir = .bin,
        .install_subdir = "assets/presets",
    });

    const build_server = b.step("build-server", "Build and install Phaethon and assets");
    build_server.dependOn(&install_server.step);
    build_server.dependOn(&install_assets_bincfg.step);
    build_server.dependOn(&install_assets_graphs.step);
    build_server.dependOn(&install_assets_world.step);
    build_server.dependOn(&install_assets_xorpad.step);
    build_server.dependOn(&install_templates.step);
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
        wire: bool = false,
        protocol: bool = false,
        game: bool = false,
        store: bool = false,
        phaethon: bool = false,
        logging: bool = false,
        release: bool = false,
        net_libs: bool = false,
        integration: bool = false,
    };
    for ([_]TestSpec{
        .{ .path = "src/protocol/tests.zig", .wire = true },
        .{ .path = "src/game/tests.zig", .protocol = true },
        .{ .path = "src/storage/tests.zig", .protocol = true, .game = true },
        .{ .path = "src/server/tests.zig", .protocol = true, .game = true, .store = true, .logging = true, .release = true, .net_libs = true },
        .{ .path = "src/logging_test.zig" },
        .{ .path = "src/server/core_test.zig", .protocol = true, .game = true, .store = true, .phaethon = true, .integration = true },
    }) |spec| {
        const unit = b.addTest(.{ .root_module = b.createModule(.{
            .root_source_file = b.path(spec.path),
            .target = target,
            .optimize = optimize,
        }) });
        if (spec.wire) {
            unit.root_module.addImport("wire_types", wire_types);
            unit.root_module.addImport("wire_desc", wire_desc);
            unit.root_module.addImport("wire_stable", wire_stable);
            unit.root_module.addAnonymousImport("initial_xorpad", .{
                .root_source_file = b.path("assets/cnbeta350/initial_xorpad.bytes"),
            });
        }
        if (spec.protocol) unit.root_module.addImport("protocol", protocol);
        if (spec.game) unit.root_module.addImport("game", game);
        if (spec.store) unit.root_module.addImport("store", store);
        if (spec.phaethon) unit.root_module.addImport("phaethon", phaethon);
        if (spec.logging) unit.root_module.addImport("logging", logging);
        if (spec.release) unit.root_module.addImport("release", release_module);
        if (spec.net_libs) {
            unit.root_module.linkSystemLibrary("ws2_32", .{});
            unit.root_module.linkSystemLibrary("winhttp", .{ .use_pkg_config = .no });
        }
        const test_group = if (spec.integration) integration_tests else unit_tests;
        test_group.dependOn(&b.addRunArtifact(unit).step);
    }
}
