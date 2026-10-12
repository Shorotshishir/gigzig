const std = @import("std");

const AutoMap = struct {
    map: std.StringHashMap([]const u8),
    arena: std.heap.ArenaAllocator,

    pub fn init(allocator: std.mem.Allocator) AutoMap {
        return .{
            .map = std.StringHashMap([]const u8).init(allocator),
            .arena = std.heap.ArenaAllocator.init(allocator),
        };
    }

    pub fn deinit(self: *AutoMap) void {
        self.map.deinit();
        self.arena.deinit();
    }

    pub fn add(self: *AutoMap, name: []const u8) !void {
        try self.map.put(name, name);
        for (name) |char| {
            if (std.ascii.toLower(char) == char) continue;
            const lower = try std.ascii.allocLowerString(
                self.arena.allocator(),
                name,
            );
            try self.map.put(lower, name);
            break;
        }
    }

    pub fn addWithAliases(
        self: *AutoMap,
        name: []const u8,
        aliases: []const []const u8,
    ) !void {
        try self.add(name);
        for (aliases) |alias| try self.map.put(alias, name);
    }

    pub fn populateFromList(
        self: *AutoMap,
        list: []const []const u8,
    ) !void {
        for (list) |name| try self.add(name);
    }

    pub fn get(self: *AutoMap, key: []const u8) ?[]const u8 {
        return self.map.get(key);
    }
};

pub fn createLanguageMap(allocator: std.mem.Allocator) !AutoMap {
    var automap = AutoMap.init(allocator);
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
    try automap.addWithAliases(
        "C++",
        &[_][]const u8{ "cpp", "CPP", "Cpp" },
    );
    return automap;
}
