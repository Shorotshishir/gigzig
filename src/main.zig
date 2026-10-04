const std = @import("std");
const http = std.http;
const builtin = @import("builtin");

const ah = @import("autohashmap.zig");
const archive_name = "gitignore.tar.gz";
const archive_url = "https://github.com/Shorotshishir/gitignore/archive/refs/heads/master.tar.gz";
const output_name = ".gitignore";

pub fn main(init: std.process.Init) !void {
  const arena = init.arena.allocator();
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

  var automap = try createLanguageMap(arena);
  defer automap.deinit();
  if (automap.get(args[1])) |key| {
    std.debug.print("Getting {s} gitignore...\n", .{key});
    try getGitignoreFromArchive(key, init.environ_map, arena, init.io);
  } else {
    std.debug.print("Language {s} not found", .{args[1]});
  }
}

fn createLanguageMap(allocator: std.mem.Allocator) !ah.AutoMap {
  var automap = ah.AutoMap.init(allocator);
  errdefer automap.deinit();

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
  return automap;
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
  const root = try openCacheDir(env_map, arena, io);
  defer root.close(io);
  try ensureArchive(root, arena, io);
  try extractTemplate(root, key, arena, io);
}

fn openCacheDir(
  env_map: *std.process.Environ.Map,
  arena: std.mem.Allocator,
  io: std.Io,
) !std.Io.Dir {
  const env_var = if (builtin.target.os.tag == .windows)
    "USERPROFILE"
  else
    "HOME";
  const user_profile = env_map.get(env_var) orelse {
    std.debug.print(
      "Error: {s} environment variable not found.\n",
      .{env_var},
    );
    return error.HomeNotFound;
  };
  const full_path = try std.fs.path.join(
    arena,
    &.{ user_profile, ".gig" },
  );
  std.Io.Dir.createDirAbsolute(io, full_path, .default_dir)
    catch |err| switch (err) {
      error.PathAlreadyExists => {},
      else => return err,
    };
  return std.Io.Dir.openDirAbsolute(io, full_path, .{});
}

fn ensureArchive(
  root: std.Io.Dir,
  arena: std.mem.Allocator,
  io: std.Io,
) !void {
  const cached = root.openFile(io, archive_name, .{})
    catch |err| switch (err) {
      error.FileNotFound => null,
      else => return err,
    };
  if (cached) |archive| {
    defer archive.close(io);
    if ((try archive.stat(io)).size > 0) return;
  }

  var response_body = std.Io.Writer.Allocating.init(arena);
  defer response_body.deinit();
  var client = http.Client{ .allocator = arena, .io = io };
  defer client.deinit();
  const response = try client.fetch(
    .{
      .method = .GET,
      .location = .{ .uri = try std.Uri.parse(archive_url) },
      .response_writer = &response_body.writer,
      .headers = .{ .accept_encoding = .{ .override = "identity" } },
      .keep_alive = false,
    },
  );
  if (response.status != .ok) {
    std.log.err("HTTP error status: {}", .{response.status});
    return error.DownloadFailed;
  }
  const file = try root.createFile(io, archive_name, .{});
  defer file.close(io);
  try file.writeStreamingAll(io, response_body.written());
}

fn extractTemplate(
  root: std.Io.Dir,
  key: []const u8,
  arena: std.mem.Allocator,
  io: std.Io,
) !void {
  const archive = try root.openFile(io, archive_name, .{});
  defer archive.close(io);
  var archive_buf: [4096]u8 = undefined;
  var archive_reader = archive.reader(io, &archive_buf);
  var window: [std.compress.flate.max_window_len]u8 = undefined;
  var gzip = std.compress.flate.Decompress.init(
    &archive_reader.interface,
    .gzip,
    &window,
  );
  var name_buf: [std.fs.max_path_bytes]u8 = undefined;
  var link_buf: [std.fs.max_path_bytes]u8 = undefined;
  var entries = std.tar.Iterator.init(
    &gzip.reader,
    .{ .file_name_buffer = &name_buf, .link_name_buffer = &link_buf },
  );
  const wanted = try std.fmt.allocPrint(
    arena,
    "gitignore-master/{s}.gitignore",
    .{key},
  );
  while (try entries.next()) |entry| {
    if (entry.kind != .file or !std.mem.eql(u8, entry.name, wanted))
      continue;
    var contents = std.Io.Writer.Allocating.init(arena);
    defer contents.deinit();
    try entries.streamRemaining(entry, &contents.writer);
    const output = try std.Io.Dir.cwd().createFile(io, output_name, .{});
    defer output.close(io);
    try output.writeStreamingAll(io, contents.written());
    std.debug.print("Wrote {s} from {s}\n", .{ output_name, entry.name });
    return;
  }
  std.debug.print("No template found for {s}\n", .{key});
  return error.GitignoreNotFound;
}
