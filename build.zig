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
    const default_assets_subdir = "assets/phlegon";

    const release = b.addOptions();
    release.addOption([]const u8, "version", @import("build.zig.zon").version);
    const release_module = release.createModule();

    const logging = b.createModule(.{
        .root_source_file = b.path("src/logging.zig"),
        .target = target,
        .optimize = optimize,
    });

    const protocol = b.createModule(.{
        .root_source_file = b.path("src/protocol/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    protocol.addAnonymousImport("initial_xorpad", .{
        .root_source_file = b.path(default_assets_subdir ++ "/initial_xorpad.bytes"),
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
    phaethon.linkSystemLibrary("ws2_32", .{ .use_pkg_config = .no });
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
    configurePhaethonResources(b, server_module);

    const server = b.addExecutable(.{
        .name = "Phaethon",
        .root_module = server_module,
    });
    const install_server = b.addInstallArtifact(server, .{});
    const install_config = b.addInstallFile(b.path("packaging/phaethon.zon"), "bin/phaethon.zon");
    const install_license = b.addInstallFile(b.path("LICENSE"), "bin/LICENSE");
    const install_third_party = b.addInstallFile(b.path("THIRD_PARTY.md"), "bin/THIRD_PARTY.md");
    const install_assets_bincfg = b.addInstallDirectory(.{
        .source_dir = b.path(default_assets_subdir ++ "/bincfg"),
        .install_dir = .bin,
        .install_subdir = default_assets_subdir ++ "/bincfg",
    });
    const install_assets_graphs = b.addInstallDirectory(.{
        .source_dir = b.path(default_assets_subdir ++ "/graphs"),
        .install_dir = .bin,
        .install_subdir = default_assets_subdir ++ "/graphs",
    });
    const install_assets_world = b.addInstallDirectory(.{
        .source_dir = b.path(default_assets_subdir ++ "/world"),
        .install_dir = .bin,
        .install_subdir = default_assets_subdir ++ "/world",
    });
    const template_compiler = b.addExecutable(.{
        .name = "compile-templates",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/compile_templates.zig"),
            .target = b.graph.host,
            .optimize = .small,
            .imports = &.{.{
                .name = "assets",
                .module = b.createModule(.{
                    .root_source_file = b.path("src/game/assets.zig"),
                    .target = b.graph.host,
                    .optimize = .small,
                }),
            }},
        }),
    });
    const compile_templates = b.addRunArtifact(template_compiler);
    compile_templates.addDirectoryArg(b.path(default_assets_subdir));
    const compiled_templates = compile_templates.addOutputFileArg("templates.bin");
    _ = compile_templates.addDepFileOutputArg("compile_templates.d");
    const install_templates = b.addInstallFile(compiled_templates, "bin/" ++ default_assets_subdir ++ "/templates.bin");
    const install_presets = b.addInstallDirectory(.{
        .source_dir = b.path("assets/presets"),
        .install_dir = .bin,
        .install_subdir = "assets/presets",
    });

    const build_server = b.step("build-server", "Build and install Phaethon and assets");
    build_server.dependOn(&install_server.step);
    build_server.dependOn(&install_config.step);
    build_server.dependOn(&install_license.step);
    build_server.dependOn(&install_third_party.step);
    build_server.dependOn(&install_assets_bincfg.step);
    build_server.dependOn(&install_assets_graphs.step);
    build_server.dependOn(&install_assets_world.step);
    build_server.dependOn(&install_templates.step);
    build_server.dependOn(&install_presets.step);
    b.getInstallStep().dependOn(build_server);

    const run_server = b.addRunArtifact(server);
    run_server.step.dependOn(build_server);
    run_server.addPassthruArgs();
    b.step("run", "Build and run Phaethon").dependOn(&run_server.step);
    b.step("serve", "Alias of run").dependOn(&run_server.step);

    const packet_head_bench = b.addExecutable(.{
        .name = "bench-packet-head",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/benchmarks/packet_head.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "protocol", .module = protocol }},
        }),
    });
    packet_head_bench.root_module.linkSystemLibrary("kernel32", .{ .use_pkg_config = .no });
    const run_bench = b.addRunArtifact(packet_head_bench);
    run_bench.has_side_effects = true;
    b.step("bench-packet-head", "Run PacketHead protobuf round-trip microbenchmark").dependOn(&run_bench.step);

    const core_hotpaths_bench = b.addExecutable(.{
        .name = "bench-core",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/benchmarks/core_hotpaths.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "protocol", .module = protocol },
                .{ .name = "game", .module = game },
                .{ .name = "store", .module = store },
            },
        }),
    });
    core_hotpaths_bench.root_module.linkSystemLibrary("kernel32", .{ .use_pkg_config = .no });
    const run_bench_core = b.addRunArtifact(core_hotpaths_bench);
    run_bench_core.has_side_effects = true;
    b.step("bench-core", "Run core offline hotpath microbenchmarks").dependOn(&run_bench_core.step);

    const tests = b.step("test", "Run all unit and fixed-port integration tests");
    const unit_tests = b.step("test-unit", "Run unit tests without fixed server ports");
    const integration_tests = b.step("test-integration", "Run core integration tests using fixed server ports");
    tests.dependOn(unit_tests);
    tests.dependOn(integration_tests);

    const server_test_module = b.createModule(.{
        .root_source_file = b.path("src/server/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    server_test_module.addImport("phaethon", phaethon);
    server_test_module.addImport("game", game);
    server_test_module.addImport("store", store);
    server_test_module.addImport("release", release_module);
    server_test_module.addImport("logging", logging);

    unit_tests.dependOn(&b.addRunArtifact(b.addTest(.{ .root_module = protocol })).step);
    unit_tests.dependOn(&b.addRunArtifact(b.addTest(.{ .root_module = server_test_module })).step);

    const TestSpec = struct {
        path: []const u8,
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
        if (spec.protocol) unit.root_module.addImport("protocol", protocol);
        if (spec.game) unit.root_module.addImport("game", game);
        if (spec.store) unit.root_module.addImport("store", store);
        if (spec.phaethon) unit.root_module.addImport("phaethon", phaethon);
        if (spec.logging) unit.root_module.addImport("logging", logging);
        if (spec.release) unit.root_module.addImport("release", release_module);
        if (spec.net_libs) {
            unit.root_module.linkSystemLibrary("ws2_32", .{ .use_pkg_config = .no });
            unit.root_module.linkSystemLibrary("winhttp", .{ .use_pkg_config = .no });
        }
        const test_group = if (spec.integration) integration_tests else unit_tests;
        test_group.dependOn(&b.addRunArtifact(unit).step);
    }
}

fn configurePhaethonResources(b: *std.Build, module: *std.Build.Module) void {
    const version_str = @import("build.zig.zon").version;
    const semver = comptime std.SemanticVersion.parse(version_str) catch @compileError("invalid build.zig.zon version");
    const version_files = b.addWriteFiles();
    _ = version_files.add("phaethon_version.h", b.fmt(
        \\#define PHAETHON_VERSION_CSV {d},{d},{d},0
        \\#define PHAETHON_VERSION_NUL "{s}\0"
        \\#define PHAETHON_FILE_VERSION_NUL "{d}.{d}.{d}.0\0"
        \\
    , .{ semver.major, semver.minor, semver.patch, version_str, semver.major, semver.minor, semver.patch }));
    module.addWin32ResourceFile(.{
        .file = b.path("src/server/phaethon.rc"),
        .include_paths = &.{ version_files.getDirectory(), b.path("assets/branding") },
    });
}
