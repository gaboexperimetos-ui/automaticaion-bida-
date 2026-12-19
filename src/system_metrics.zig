const std = @import("std");

const c = @cImport({
    @cInclude("sys/statvfs.h");
});

/// Estado de la GPU expuesta por `nvidia-smi`. Si la herramienta no existe o
/// falla, `available` queda en falso y la interfaz lo dice; nunca se inventa
/// un uso de VRAM.
pub const Gpu = struct {
    name: []const u8 = "",
    util_pct: u8 = 0,
    mem_used_mb: i64 = 0,
    mem_total_mb: i64 = 0,
    temp_c: u8 = 0,
    available: bool = false,
};

pub const Metrics = struct {
    cpu_pct: u8 = 0,
    cores: u32 = 0,
    load1: f32 = 0,
    load5: f32 = 0,
    load15: f32 = 0,
    ram_mb_used: i64 = 0,
    ram_mb_total: i64 = 0,
    disk_mb_free: i64 = 0,
    disk_mb_total: i64 = 0,
    uptime_secs: u64 = 0,
    gpu: Gpu = .{},
};

/// Toma una foto real del host. Un campo queda a cero solo cuando su fuente
/// del sistema no se puede leer; el llamador debe mostrarlo como desconocido
/// en vez de inventar un valor.
pub fn collect(allocator: std.mem.Allocator, data_path: []const u8) Metrics {
    var result = Metrics{};
    result.cores = @intCast(std.Thread.getCpuCount() catch 0);
    if (readCpuTimes(allocator)) |first| {
        // Dos muestras separadas 120 ms: el porcentaje refleja el uso actual,
        // no el promedio desde el arranque.
        std.time.sleep(120 * std.time.ns_per_ms);
        if (readCpuTimes(allocator)) |second| {
            result.cpu_pct = cpuPercent(first, second);
        } else |_| {}
    } else |_| {}
    if (readLoadavg(allocator)) |load| {
        result.load1 = load[0];
        result.load5 = load[1];
        result.load15 = load[2];
    } else |_| {}
    if (readMemory(allocator)) |memory| {
        result.ram_mb_total = @intCast(@min(memory.total_kib / 1024, std.math.maxInt(i64)));
        result.ram_mb_used = @intCast(@min(memory.used_kib / 1024, std.math.maxInt(i64)));
    } else |_| {}
    if (diskStats(allocator, data_path)) |disk| {
        result.disk_mb_free = @intCast(@min(disk.free_bytes / (1024 * 1024), std.math.maxInt(i64)));
        result.disk_mb_total = @intCast(@min(disk.total_bytes / (1024 * 1024), std.math.maxInt(i64)));
    } else |_| {}
    if (readUptime(allocator)) |secs| result.uptime_secs = secs else |_| {}
    result.gpu = readGpu(allocator);
    return result;
}

const CpuTimes = struct { total: u64, idle: u64 };

fn readCpuTimes(allocator: std.mem.Allocator) !CpuTimes {
    const file = try std.fs.cwd().openFile("/proc/stat", .{});
    defer file.close();
    const contents = try file.readToEndAlloc(allocator, 8 * 1024);
    var lines = std.mem.splitScalar(u8, contents, '\n');
    const line = lines.next() orelse return error.EmptyStat;
    if (!std.mem.startsWith(u8, line, "cpu ")) return error.MissingCpuLine;
    var fields = std.mem.tokenizeAny(u8, line[4..], " \t");
    var values: [10]u64 = .{0} ** 10;
    var index: usize = 0;
    while (fields.next()) |field| {
        if (index >= values.len) break;
        values[index] = std.fmt.parseInt(u64, field, 10) catch 0;
        index += 1;
    }
    var total: u64 = 0;
    for (values) |v| total +|= v;
    // idle + iowait: ambos son tiempo sin trabajo útil.
    const idle = values[3] +| values[4];
    return .{ .total = total, .idle = idle };
}

fn cpuPercent(first: CpuTimes, second: CpuTimes) u8 {
    const total = second.total -| first.total;
    const idle = second.idle -| first.idle;
    if (total == 0) return 0;
    const busy = total -| idle;
    return @intCast(@min(@as(u64, 100), busy * 100 / total));
}

fn readLoadavg(allocator: std.mem.Allocator) ![3]f32 {
    const file = try std.fs.cwd().openFile("/proc/loadavg", .{});
    defer file.close();
    const contents = try file.readToEndAlloc(allocator, 256);
    var fields = std.mem.tokenizeAny(u8, contents, " \t\n");
    var out: [3]f32 = .{ 0, 0, 0 };
    for (0..3) |i| {
        const field = fields.next() orelse return error.ShortLoadavg;
        out[i] = std.fmt.parseFloat(f32, field) catch 0;
    }
    return out;
}

fn readUptime(allocator: std.mem.Allocator) !u64 {
    const file = try std.fs.cwd().openFile("/proc/uptime", .{});
    defer file.close();
    const contents = try file.readToEndAlloc(allocator, 256);
    var fields = std.mem.tokenizeAny(u8, contents, " \t\n");
    const first = fields.next() orelse return error.ShortUptime;
    const secs = std.fmt.parseFloat(f64, first) catch return error.BadUptime;
    return @intFromFloat(secs);
}

const Memory = struct { total_kib: u64, used_kib: u64 };

fn readMemory(allocator: std.mem.Allocator) !Memory {
    const file = try std.fs.cwd().openFile("/proc/meminfo", .{});
    defer file.close();
    const contents = try file.readToEndAlloc(allocator, 64 * 1024);
    const total = meminfoKiB(contents, "MemTotal:") orelse return error.MissingMemTotal;
    const available = meminfoKiB(contents, "MemAvailable:") orelse return error.MissingMemAvailable;
    return .{ .total_kib = total, .used_kib = total -| available };
}

fn meminfoKiB(contents: []const u8, key: []const u8) ?u64 {
    var lines = std.mem.splitScalar(u8, contents, '\n');
    while (lines.next()) |line| {
        if (!std.mem.startsWith(u8, line, key)) continue;
        var fields = std.mem.tokenizeAny(u8, line[key.len..], " \t");
        const value = fields.next() orelse return null;
        const unit = fields.next() orelse return null;
        if (!std.mem.eql(u8, unit, "kB")) return null;
        return std.fmt.parseInt(u64, value, 10) catch null;
    }
    return null;
}

const Disk = struct { free_bytes: u64, total_bytes: u64 };

fn diskStats(allocator: std.mem.Allocator, path: []const u8) !Disk {
    const path_z = try allocator.dupeZ(u8, path);
    defer allocator.free(path_z);
    var stats: c.struct_statvfs = undefined;
    if (c.statvfs(path_z, &stats) != 0) return error.StatVfsFailed;
    const available: u64 = @intCast(stats.f_bavail);
    const total: u64 = @intCast(stats.f_blocks);
    const fragment_size: u64 = @intCast(stats.f_frsize);
    return .{
        .free_bytes = std.math.mul(u64, available, fragment_size) catch std.math.maxInt(u64),
        .total_bytes = std.math.mul(u64, total, fragment_size) catch std.math.maxInt(u64),
    };
}

fn readGpu(allocator: std.mem.Allocator) Gpu {
    const result = std.process.Child.run(.{
        .allocator = allocator,
        .argv = &.{
            "nvidia-smi",
            "--query-gpu=name,utilization.gpu,memory.used,memory.total,temperature.gpu",
            "--format=csv,noheader,nounits",
        },
        .max_output_bytes = 4096,
    }) catch return .{};
    switch (result.term) {
        .Exited => |code| if (code != 0) return .{},
        else => return .{},
    }
    const line_end = std.mem.indexOfScalar(u8, result.stdout, '\n') orelse result.stdout.len;
    const line = std.mem.trim(u8, result.stdout[0..line_end], " \r");
    if (line.len == 0) return .{};
    var fields = std.mem.splitScalar(u8, line, ',');
    var parts: [5][]const u8 = undefined;
    var count: usize = 0;
    while (fields.next()) |raw| {
        if (count >= parts.len) break;
        parts[count] = std.mem.trim(u8, raw, " ");
        count += 1;
    }
    if (count < 5) return .{};
    return .{
        .name = allocator.dupe(u8, parts[0]) catch "",
        .util_pct = parseU8(parts[1]),
        .mem_used_mb = parseI64(parts[2]),
        .mem_total_mb = parseI64(parts[3]),
        .temp_c = parseRounded(parts[4]),
        .available = true,
    };
}

fn parseU8(text: []const u8) u8 {
    const value = std.fmt.parseInt(u32, text, 10) catch return 0;
    return @intCast(@min(@as(u32, 100), value));
}

fn parseI64(text: []const u8) i64 {
    return std.fmt.parseInt(i64, text, 10) catch 0;
}

/// `nvidia-smi` entrega la temperatura con decimales (`45.84`); se redondea
/// para mostrarla como entero sin truncar el valor.
fn parseRounded(text: []const u8) u8 {
    const value = std.fmt.parseFloat(f64, text) catch return 0;
    if (!std.math.isFinite(value) or value < 0) return 0;
    return @intFromFloat(@min(@round(value), 120.0));
}

test "meminfo parser reads numeric kB values without fabricating missing fields" {
    const sample = "MemTotal:       16384000 kB\nMemFree:         1000000 kB\nMemAvailable:    8192000 kB\n";
    try std.testing.expectEqual(@as(?u64, 16384000), meminfoKiB(sample, "MemTotal:"));
    try std.testing.expectEqual(@as(?u64, 8192000), meminfoKiB(sample, "MemAvailable:"));
    try std.testing.expectEqual(@as(?u64, null), meminfoKiB(sample, "SwapTotal:"));
}

test "cpuPercent compares two samples and stays within 0..100" {
    const first = CpuTimes{ .total = 1000, .idle = 800 };
    const second = CpuTimes{ .total = 1200, .idle = 850 };
    try std.testing.expectEqual(@as(u8, 75), cpuPercent(first, second));
    try std.testing.expectEqual(@as(u8, 0), cpuPercent(first, first));
}
