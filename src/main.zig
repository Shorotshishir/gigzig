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
  const cached = root.openFile(io, "gitignore2.tar.gz", .{}) catch |err| switch (err) {
    error.FileNotFound => null,
    else => return err,
  };
  var needs_download = true;
  if (cached) |archive| {
    defer archive.close(io);
    needs_download = (try archive.stat(io)).size == 0;
  }

  if (needs_download) {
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
      const file = try root.createFile(io, "gitignore2.tar.gz", .{});
      defer file.close(io);
      try file.writeStreamingAll(io, response_body.written());
      std.debug.print("File Written!\n", .{});
      std.debug.print("Request completed successfully!\n", .{});
    } else {
      std.log.err("HTTP error status: {}", .{response.status});
      return error.DownloadFailed;
    }
  }
  const archive = try root.openFile(io, "gitignore2.tar.gz", .{});
  defer archive.close(io);
  var archive_buf: [4096]u8 = undefined;
  var archive_reader = archive.reader(io, &archive_buf);
  var window: [std.compress.flate.max_window_len]u8 = undefined;
  var gzip = std.compress.flate.Decompress.init(&archive_reader.interface, .gzip, &window);
  var name_buf: [std.fs.max_path_bytes]u8 = undefined;
  var link_buf: [std.fs.max_path_bytes]u8 = undefined;
  var entries = std.tar.Iterator.init(&gzip.reader, .{
    .file_name_buffer = &name_buf,
    .link_name_buffer = &link_buf,
  });
  const decoded_key = std.Uri.percentDecodeInPlace(try arena.dupe(u8, key));
  const wanted = try std.fmt.allocPrint(arena, "gitignore-master/{s}.gitignore", .{decoded_key});
  while (try entries.next()) |entry| {
    if (entry.kind != .file or !std.mem.eql(u8, entry.name, wanted)) continue;
    var contents = std.Io.Writer.Allocating.init(arena);
    defer contents.deinit();
    try entries.streamRemaining(entry, &contents.writer);
    const output = try std.Io.Dir.cwd().createFile(io, ".gitignore2", .{});
    defer output.close(io);
    try output.writeStreamingAll(io, contents.written());
    std.debug.print("Wrote .gitignore2 from {s}\n", .{entry.name});
    return;
  }
  std.debug.print("No template found for {s}\n", .{decoded_key});
  return error.GitignoreNotFound;
}
