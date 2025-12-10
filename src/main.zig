const std = @import("std");
const net = std.net;
const io = std.Io;
const http = std.http;
const ah = @import("autohashmap.zig");

pub fn main() !void {
    try run();
}

pub fn run() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    // // // AI Code Start : May be overkill ; wanted a alternative to csharp dict

    var automap = ah.AutoMap.init(gpa.allocator());
    defer automap.deinit();

    // Bulk-add canonical names; `add` will insert the canonical and its
    // lowercase variant. Use `addWithAliases` for entries that need extra
    // explicit aliases (e.g. "C++" -> "cpp").
    try automap.populateFromList(&[_][]const u8{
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
    });

    // Add entries that require extra aliases beyond the lowercase variant.
    try automap.addWithAliases("C++", &[_][]const u8{ "cpp", "CPP", "Cpp" });

    // // // AI Code End : May be overkill ; wanted a alternative to csharp dict

    var args = std.process.args();
    _ = args.next();

    while (args.next()) |arg_slice| {
        const maybe = automap.get(arg_slice);
        if (maybe) |val| {
            // `get` returns either the original canonical slice or an arena-allocated
            // percent-encoded slice when necessary.
            try generateIgnore(val);
        } else {
            std.debug.print("(not found:{s}) ", .{arg_slice});
        }
    }
    std.debug.print("\n", .{});
}

fn generateIgnore(key: []const u8) !void {
    std.debug.print("{s} yooo\n", .{key});
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    defer _ = gpa.deinit();

    var client = http.Client{ .allocator = allocator };
    defer client.deinit();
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
    std.debug.print("{s}\n ======", .{len});
    const uri = try std.Uri.parse(len);
    var response_body = io.Writer.Allocating.init(allocator);
    defer response_body.deinit();
    const options = http.Client.FetchOptions{ .method = .GET, .location = .{ .uri = uri }, .response_writer = &response_body.writer };

    const response = try client.fetch(options);
    std.debug.print("\n========== HTTP Response ==========\n", .{});
    std.debug.print("Status: {}\n", .{response.status});
    // std.debug.print("Body: {s}\n", .{response_body.written()});
    std.debug.print("Request completed successfully!\n", .{});
    var file = try std.fs.cwd().createFile(".gitignore", .{ .truncate = true });
    defer file.close();

    _ = try file.write(response_body.written());
    std.debug.print("File Written!\n", .{});
}
