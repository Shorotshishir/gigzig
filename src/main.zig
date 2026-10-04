const std = @import("std");
const net = std.net;
const http = std.http;
const builtin = @import("builtin");

const ah = @import("autohashmap.zig");

pub fn main(init: std.process.Init) !void {
  const io = init.io;
  const arena = init.arena.allocator();
  const env_map = init.environ_map;
  // // // AI Code Start : May be overkill ; wanted a alternative to csharp dict

  var automap = ah.AutoMap.init(arena);
  defer automap.deinit();

  // Bulk-add canonical names; `add` will insert the canonical and its
  // lowercase variant. Use `addWithAliases` for entries that need extra
  // explicit aliases (e.g. "C++" -> "cpp").
  try automap.populateFromList(
    &[_][]const u8{
      "",
      ".",
      "AL",
      "Actionscript",
      "Ada",
      "AdventureGameStudio",
      "Agda",
      "Android",
      "Angular",
      "AppEngine",
      "AppceleratorTitanium",
      "ArchLinuxPackages",
      "Autotools",
      "Ballerina",
      // "C++" is handled below with explicit aliases
      "C",
      "CFWheels",
      "CMake",
      "CUDA",
      "CakePHP",
      "ChefCookbook",
      "Clojure",
      "CodeIgniter",
      "CommonLisp",
      "Composer",
      "Concrete5",
      "Coq",
      "CraftCMS",
      "D",
      "DM",
      "Dart",
      "Delphi",
      "Dotnet",
      "Drupal",
      "EPiServer",
      "Eagle",
      "Elisp",
      "Elixir",
      "Elm",
      "Erlang",
      "ExpressionEngine",
      "ExtJs",
      "Fancy",
      "Finale",
      "Firebase",
      "FlaxEngine",
      "Flutter",
      "ForceDotCom",
      "Fortran",
      "FuelPHP",
      "GWT",
      "Gcov",
      "GitBook",
      "GitHubPages",
      "Gleam",
      "Go",
      "Godot",
      "Gradle",
      "Grails",
      "HIP",
      "Haskell",
      "Haxe",
      "IAR",
      "IGORPro",
      "Idris",
      "JBoss",
      "JENKINS_HOME",
      "Java",
      "Jekyll",
      "Joomla",
      "Julia",
      "Katalon",
      "KiCad",
      "Kohana",
      "Kotlin",
      "LabVIEW",
      "LangChain",
      "Laravel",
      "Leiningen",
      "LemonStand",
      "Lilypond",
      "Lithium",
      "Lua",
      "Luau",
      "Magento",
      "Maven",
      "Mercury",
      "MetaProgrammingSystem",
      "ModelSim",
      "Modelica",
      "Nanoc",
      "Nestjs",
      "Nextjs",
      "Nim",
      "Nix",
      "Node",
      "OCaml",
      "Objective-C",
      "Opa",
      "OpenCart",
      "OracleForms",
      "Packer",
      "Perl",
      "Phalcon",
      "PlayFramework",
      "Plone",
      "Prestashop",
      "Processing",
      "PureScript",
      "Python",
      "Qooxdoo",
      "Qt",
      "R",
      "ROS",
      "Racket",
      "Rails",
      "Raku",
      "ReScript",
      "RhodesRhomobile",
      "Ruby",
      "Rust",
      "SCons",
      "SSDT-sqlproj",
      "Salesforce",
      "Sass",
      "Scala",
      "Scheme",
      "Scrivener",
      "Sdcc",
      "SeamGen",
      "SketchUp",
      "Smalltalk",
      "Solidity-Remix",
      "Stella",
      "SugarCRM",
      "Swift",
      "Symfony",
      "SymphonyCMS",
      "TeX",
      "Terraform",
      "TestComplete",
      "Textpattern",
      "TurboGears2",
      "TwinCAT3",
      "Typo3",
      "Unity",
      "UnrealEngine",
      "VBA",
      "VVVV",
      "VisualStudio",
      "Waf",
      "WordPress",
      "Xojo",
      "Yeoman",
      "Yii",
      "ZendFramework",
      "Zephir",
      "Zig",
      "ecu.test",
    },
  );

  // Add entries that require extra aliases beyond the lowercase variant.
  try automap.addWithAliases("C++", &[_][]const u8{ "cpp", "CPP", "Cpp" });
  std.debug.print("Lets start from here\n", .{});
  // // // AI Code End : May be overkill ; wanted a alternative to csharp dict
  // const args = try init.minimal.args.toSlice(arena);
  const args = try init.minimal.args.toSlice(arena);
  if (args.len < 2) {
    showHelp();
    return;
  }

  if (std.mem.eql(u8, args[1], "help")) {
    showHelp();
    return;
  }

  if (std.mem.eql(u8, args[1], "clean")) {
    doCleanup();
    return;
  }

  if (std.mem.eql(u8, args[1], "sync")) {
    doSync();
    return;
  }

  const key_maybe = automap.get(args[1]);
  if (key_maybe) |key| {
    std.debug.print("Getting {s} gitignore...\n", .{key});
    try getGitignoreFromArchive(key, env_map, arena, io);
  } else {
    std.debug.print("Language {s} not found", .{args[1]});
  }
}

fn doCleanup() void {
  std.debug.print("do Cleanup", .{});
}

fn doSync() void {
  std.debug.print("do Sync", .{});
}

fn showHelp() void {
  std.debug.print("Showing Help", .{});
}

fn getGitignoreFromArchive(
  key: []const u8,
  env_map: *std.process.Environ.Map,
  arena: std.mem.Allocator,
  io: std.Io,
) !void {
  const gig_home: []const u8 = ".gig";
  // const env_var = if (std.Target.current.os.tag == .windows)
  const env_var = if (builtin.target.os.tag == .windows)
    "USERPROFILE"
  else
    "HOME";
  const user_profile = env_map.get(env_var) orelse {
    std.debug.print(
      "Error: {s} environment variable not found.\n",
      .{env_var},
    );
    return;
  };
  const full_path = try std.fs.path.join(
    arena,
    &.{ user_profile, gig_home },
  );
  std.Io.Dir.createDirAbsolute(io, full_path, .default_dir)
    catch |err| switch (err) {
      error.PathAlreadyExists => {
        std.debug.print("Dir {s} already there\n", .{full_path});
      },
      else => return err,
    };
  var root = try std.Io.Dir.openDirAbsolute(
    io,
    full_path,
    .{ .iterate = false },
  );
  const file = try root.createFile(io, "gitignore2.tar.gz", .{});
  var file_exists = false;
  root.access(io, "gitignore2.tar.gz", .{ .read = false }) catch |err| {
    switch (err) {
      error.FileNotFound => file_exists = false,
      else => return err,
    }
  };

  if (!file_exists) {
    // download if needed
    var buf: [256]u8 = undefined;
    const user: []const u8 = "Shorotshishir";
    const repo: []const u8 = "gitignore";
    const branch: []const u8 = "master";
    const url = try std.fmt.bufPrint(
      &buf,
      "https://github.com/{s}/{s}/archive/refs/heads/{s}.tar.gz",
      .{ user, repo, branch },
    );

    const uri = try std.Uri.parse(url);
    var response_body = std.Io.Writer.Allocating.init(arena);
    defer response_body.deinit();

    var client = http.Client{ .allocator = arena, .io = io };
    defer client.deinit();

    const options = http.Client.FetchOptions{
      .method = .GET,
      .location = .{ .uri = uri },
      .response_writer = &response_body.writer,
      .headers = .{ .accept_encoding = .{ .override = "identity" } },
      .keep_alive = false,
    };

    std.debug.print("\n========== HTTP Request ==========\n", .{});
    const response = try client.fetch(options);
    std.debug.print("\n========== HTTP Response ==========\n", .{});

    if (response.status == .ok) {
      std.log.info("File downloaded successfully via client.fetch!", .{});
      try file.writeStreamingAll(io, response_body.written());
      std.debug.print("File Written!\n", .{});
      std.debug.print("Request completed successfully!\n", .{});
    } else {
      std.log.err("HTTP error status: {}", .{response.status});
    }
  }
  
  std.debug.print("we are extracting ignore for {s}", .{key});
  
}
