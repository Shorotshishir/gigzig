const std = @import("std");

pub const AutoMap = struct {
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
      const lower = try std.ascii.allocLowerString(self.arena.allocator(), name);
      try self.map.put(lower, name);
      break;
    }
  }

  pub fn addWithAliases(self: *AutoMap, name: []const u8, aliases: []const []const u8) !void {
    try self.add(name);
    for (aliases) |alias| try self.map.put(alias, name);
  }

  pub fn populateFromList(self: *AutoMap, list: []const []const u8) !void {
    for (list) |name| try self.add(name);
  }

  pub fn get(self: *AutoMap, key: []const u8) ?[]const u8 {
    return self.map.get(key);
  }
};
