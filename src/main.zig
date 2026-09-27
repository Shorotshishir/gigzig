const std = @import("std");
const net = std.net;
const http = std.http;
const builtin = @import("builtin");

const ah = @import("autohashmap.zig");

pub fn main(init: std.process.Init) !void {
  const io = init.io;
  const arena = init.arena.allocator();
  // defer _ = arena.deinit();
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

  // // // AI Code End : May be overkill ; wanted a alternative to csharp dict
  // const args = try init.minimal.args.toSlice(arena);
  const args = try init.minimal.args.toSlice(arena);
  for (args, 0..) |arg, index| {
    const maybe = automap.get(arg);
    if (maybe) |val| {
      try generateIgnore(val, arena, io);
    } else {
      std.debug.print("(not found:{}->{s}\n) ", .{ index, arg });
    }
  }
  std.debug.print("\n", .{});
}

fn generateIgnore(key: []const u8, arena: std.mem.Allocator, io: std.Io) !void {
  std.debug.print("{s} yooo\n", .{key});

  var buf: [256]u8 = undefined;
  const len = try std.fmt.bufPrint(
    buf[0..],
    "{s}{s}{s}",
    .{
      "https://raw.githubusercontent.com/Shorotshishir/gitignore/refs/heads/master/",
      key,
      ".gitignore",
    },
  );
  // const result = &buf[0..len];
  std.debug.print("{s}\n ======\n", .{len});
  const uri = try std.Uri.parse(len);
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
    var cwd = std.Io.Dir.cwd();
    const file = try cwd.createFile(io, ".gitignore2", .{});
    defer file.close(io);
    try file.writeStreamingAll(io, response_body.written());
    std.debug.print("File Written!\n", .{});
    std.debug.print("Request completed successfully!\n", .{});
  } else {
    std.log.err("HTTP error status: {}", .{response.status});
  }
}
