//! Vista interactiva del grafo del vault de Obsidian (SegundoCerebro).
//!
//! Lee los `.md` de `config.vault_dir` (igual que `syncVault`, plano en la
//! raíz), extrae wikilinks, enlaces Markdown `.md` y etiquetas (frontmatter o
//! `#inline`), y los embebe como JSON en una plantilla HTML autocontenida.
//! No inventa datos: si el vault está vacío o no existe, el grafo sale vacío.

const std = @import("std");
const http = @import("http.zig");
const config_mod = @import("config.zig");
const notes = @import("notes.zig");
const json = @import("jsonutil.zig");

const template = @embedFile("../static/app/obsidian-graph.html");
const marker = "/*__GRAPH_DATA__*/null";
const brain_template = @embedFile("../static/app/second-brain.html");
const brain_marker = "/*__GRAPH_DATA__*/null";
const force_template = @embedFile("../static/app/force3d.html");
const force_marker = "/*__GRAPH_DATA__*/null";

const ghost_prefix = "ghost:";
const tag_prefix = "tag:";

const Kind = enum { note, ghost, tag };

const Note = struct {
    id: []const u8,
    stem: []const u8,
    title: []const u8,
    folder: []const u8,
    body: []const u8,
    fm_tags: []const []const u8,
    degree: u32 = 0,
};

const Edge = struct {
    a: []const u8,
    b: []const u8,
    w: u32,
    kind: Kind,
};

const Ctx = struct {
    allocator: std.mem.Allocator,
    notes: *std.ArrayList(Note),
    by_stem: *std.StringHashMap(usize),
    by_id: *std.StringHashMap(usize),
    ghosts: *std.StringHashMap([]const u8),
    tags: *std.StringHashMap([]const u8),
    edges: *std.ArrayList(Edge),
    edge_index: *std.StringHashMap(usize),
};

/// Construye el HTML completo de la vista con los datos del vault embebidos.
pub fn render(allocator: std.mem.Allocator, config: *const config_mod.Config) !http.Response {
    return renderWith(allocator, config, template, marker);
}

/// Second Brain 3D (opción 1): misma inyección, plantilla distinta.
pub fn renderBrain(allocator: std.mem.Allocator, config: *const config_mod.Config) !http.Response {
    return renderWith(allocator, config, brain_template, brain_marker);
}

/// Constelación 3d-force-graph (opción 5).
pub fn renderForce(allocator: std.mem.Allocator, config: *const config_mod.Config) !http.Response {
    return renderWith(allocator, config, force_template, force_marker);
}

fn renderWith(allocator: std.mem.Allocator, config: *const config_mod.Config, tpl: []const u8, marker_str: []const u8) !http.Response {
    const payload = try buildPayload(allocator, config.vault_dir);
    const idx = std.mem.indexOf(u8, tpl, marker_str) orelse
        return .{ .status = 500, .content_type = "text/plain; charset=utf-8", .body = "plantilla del grafo sin marcador" };

    var out = std.ArrayList(u8).init(allocator);
    try out.appendSlice(tpl[0..idx]);
    // `</` se escapa como `<\/` para que ninguna nota pueda cerrar el <script>.
    var i: usize = 0;
    while (i < payload.len) {
        if (payload[i] == '<' and i + 1 < payload.len and payload[i + 1] == '/') {
            try out.appendSlice("<\\/");
            i += 2;
        } else {
            try out.append(payload[i]);
            i += 1;
        }
    }
    try out.appendSlice(tpl[idx + marker_str.len ..]);

    const headers = try allocator.alloc(http.Header, 1);
    headers[0] = .{ .name = "Cache-Control", .value = "no-store" };
    return .{
        .status = 200,
        .content_type = "text/html; charset=utf-8",
        .body = try out.toOwnedSlice(),
        .headers = headers,
    };
}

pub fn buildPayload(allocator: std.mem.Allocator, vault_dir: []const u8) ![]const u8 {
    var notes_list = std.ArrayList(Note).init(allocator);

    if (std.fs.cwd().openDir(vault_dir, .{ .iterate = true })) |opened| {
        var dir = opened;
        defer dir.close();
        var iter = dir.iterate();
        while (try iter.next()) |entry| {
            if (entry.kind == .directory) continue;
            if (!std.mem.endsWith(u8, entry.name, ".md")) continue;

            const path = try std.fs.path.join(allocator, &.{ vault_dir, entry.name });
            const file = std.fs.cwd().openFile(path, .{}) catch continue;
            defer file.close();
            const raw = file.readToEndAlloc(allocator, 500_000) catch continue;

            const stem = entry.name[0 .. entry.name.len - 3];
            var title: []const u8 = stem;
            var body: []const u8 = raw;
            var fm_tags = std.ArrayList([]const u8).init(allocator);
            if (notes.parseFrontmatter(allocator, raw)) |fm| {
                if (fm.title.len > 0) title = fm.title;
                body = fm.body;
                var parts = std.mem.splitScalar(u8, fm.tags, ',');
                while (parts.next()) |part| {
                    const tag = std.mem.trim(u8, part, " \t");
                    if (tag.len > 0) try fm_tags.append(tag);
                }
            } else |_| {}

            try notes_list.append(.{
                .id = try allocator.dupe(u8, entry.name),
                .stem = try allocator.dupe(u8, stem),
                .title = try allocator.dupe(u8, title),
                .folder = "",
                .body = body,
                .fm_tags = try fm_tags.toOwnedSlice(),
            });
        }
    } else |err| {
        if (err != error.FileNotFound) return err;
    }

    var by_stem = std.StringHashMap(usize).init(allocator);
    var by_id = std.StringHashMap(usize).init(allocator);
    for (notes_list.items, 0..) |note, i| {
        const key = try foldKey(allocator, note.stem);
        try by_stem.put(key, i);
        try by_id.put(note.id, i);
    }

    var ghosts = std.StringHashMap([]const u8).init(allocator);
    var tags = std.StringHashMap([]const u8).init(allocator);
    var edges = std.ArrayList(Edge).init(allocator);
    var edge_index = std.StringHashMap(usize).init(allocator);

    var ctx = Ctx{
        .allocator = allocator,
        .notes = &notes_list,
        .by_stem = &by_stem,
        .by_id = &by_id,
        .ghosts = &ghosts,
        .tags = &tags,
        .edges = &edges,
        .edge_index = &edge_index,
    };

    for (notes_list.items, 0..) |note, i| {
        const scrubbed = try scrub(allocator, note.body);

        var pos: usize = 0;
        while (std.mem.indexOf(u8, scrubbed[pos..], "[[")) |rel| {
            const start = pos + rel + 2;
            const close_rel = std.mem.indexOf(u8, scrubbed[start..], "]]") orelse break;
            try processWiki(&ctx, i, scrubbed[start .. start + close_rel]);
            pos = start + close_rel + 2;
        }

        pos = 0;
        while (std.mem.indexOf(u8, scrubbed[pos..], "](")) |rel| {
            const start = pos + rel + 2;
            const close_rel = std.mem.indexOfScalar(u8, scrubbed[start..], ')') orelse break;
            try processMdLink(&ctx, i, scrubbed[start .. start + close_rel]);
            pos = start + close_rel + 1;
        }

        try processInlineTags(&ctx, i, scrubbed);
        for (note.fm_tags) |raw| {
            const tag = std.mem.trim(u8, raw, " \t\"'#");
            if (tag.len == 0) continue;
            const tid = try tagId(allocator, tag);
            if (!tags.contains(tid)) try tags.put(tid, tag);
            try addEdge(&ctx, note.id, tid, .tag);
        }
    }

    var link_count: usize = 0;
    for (edges.items) |edge| {
        if (edge.kind == .tag) continue;
        link_count += 1;
        if (by_id.get(edge.a)) |idx| notes_list.items[idx].degree += edge.w;
        if (by_id.get(edge.b)) |idx| notes_list.items[idx].degree += edge.w;
    }

    var nodes_arr = std.json.Array.init(allocator);
    for (notes_list.items) |note| {
        var note_tags = std.json.Array.init(allocator);
        var seen = std.StringHashMap(void).init(allocator);
        for (edges.items) |edge| {
            if (edge.kind != .tag) continue;
            var tid: ?[]const u8 = null;
            if (std.mem.eql(u8, edge.a, note.id)) {
                tid = edge.b;
            } else if (std.mem.eql(u8, edge.b, note.id)) {
                tid = edge.a;
            }
            if (tid) |value| {
                if (seen.contains(value)) continue;
                try seen.put(value, {});
                if (tags.get(value)) |raw| try note_tags.append(.{ .string = raw });
            }
        }
        var obj = std.json.ObjectMap.init(allocator);
        try obj.put("id", .{ .string = note.id });
        try obj.put("title", .{ .string = note.title });
        try obj.put("folder", .{ .string = note.folder });
        try obj.put("content", .{ .string = note.body });
        try obj.put("degree", json.integer(note.degree));
        try obj.put("tags", .{ .array = note_tags });
        try obj.put("type", .{ .string = "note" });
        try nodes_arr.append(.{ .object = obj });
    }

    var ghost_iter = ghosts.iterator();
    while (ghost_iter.next()) |entry| {
        var obj = std.json.ObjectMap.init(allocator);
        try obj.put("id", .{ .string = entry.key_ptr.* });
        try obj.put("title", .{ .string = entry.value_ptr.* });
        try obj.put("folder", .{ .string = "" });
        try obj.put("content", .{ .string = "" });
        try obj.put("degree", json.integer(@as(u32, 1)));
        try obj.put("tags", .{ .array = std.json.Array.init(allocator) });
        try obj.put("type", .{ .string = "ghost" });
        try nodes_arr.append(.{ .object = obj });
    }

    var tag_iter = tags.iterator();
    while (tag_iter.next()) |entry| {
        const title = try std.fmt.allocPrint(allocator, "#{s}", .{entry.value_ptr.*});
        var obj = std.json.ObjectMap.init(allocator);
        try obj.put("id", .{ .string = entry.key_ptr.* });
        try obj.put("title", .{ .string = title });
        try obj.put("folder", .{ .string = "" });
        try obj.put("content", .{ .string = "" });
        try obj.put("degree", json.integer(@as(u32, 1)));
        try obj.put("tags", .{ .array = std.json.Array.init(allocator) });
        try obj.put("type", .{ .string = "tag" });
        try nodes_arr.append(.{ .object = obj });
    }

    var links_arr = std.json.Array.init(allocator);
    for (edges.items) |edge| {
        const kind: []const u8 = switch (edge.kind) {
            .note => "note",
            .ghost => "ghost",
            .tag => "tag",
        };
        var obj = std.json.ObjectMap.init(allocator);
        try obj.put("s", .{ .string = edge.a });
        try obj.put("t", .{ .string = edge.b });
        try obj.put("w", json.integer(edge.w));
        try obj.put("type", .{ .string = kind });
        try links_arr.append(.{ .object = obj });
    }

    var stats = std.json.ObjectMap.init(allocator);
    try stats.put("notes", json.integer(notes_list.items.len));
    try stats.put("links", json.integer(link_count));
    try stats.put("tags", json.integer(tags.count()));
    try stats.put("ghosts", json.integer(ghosts.count()));

    var root = std.json.ObjectMap.init(allocator);
    try root.put("generated", .{ .string = try nowString(allocator) });
    try root.put("vault", .{ .string = vault_dir });
    try root.put("folders", .{ .array = std.json.Array.init(allocator) });
    try root.put("stats", .{ .object = stats });
    try root.put("nodes", .{ .array = nodes_arr });
    try root.put("links", .{ .array = links_arr });

    return json.stringify(allocator, std.json.Value{ .object = root });
}

fn processWiki(ctx: *Ctx, self_index: usize, inner: []const u8) !void {
    var target = inner;
    if (std.mem.indexOfScalar(u8, target, '|')) |cut| target = target[0..cut];
    if (std.mem.indexOfScalar(u8, target, '#')) |cut| target = target[0..cut];
    target = std.mem.trim(u8, target, " \t\r\n");
    if (target.len == 0) return;
    if (std.mem.endsWith(u8, target, ".md")) target = target[0 .. target.len - 3];

    const self_id = ctx.notes.items[self_index].id;
    const key = try foldKey(ctx.allocator, target);
    if (ctx.by_stem.get(key)) |other| {
        if (other != self_index) try addEdge(ctx, self_id, ctx.notes.items[other].id, .note);
        return;
    }

    if (std.mem.lastIndexOfScalar(u8, target, '/')) |slash| {
        const last = target[slash + 1 ..];
        const last_key = try foldKey(ctx.allocator, last);
        if (ctx.by_stem.get(last_key)) |other| {
            if (other != self_index) try addEdge(ctx, self_id, ctx.notes.items[other].id, .note);
            return;
        }
        try addEdge(ctx, self_id, try ghostId(ctx, last_key, last), .ghost);
        return;
    }

    try addEdge(ctx, self_id, try ghostId(ctx, key, target), .ghost);
}

fn processMdLink(ctx: *Ctx, self_index: usize, raw_in: []const u8) !void {
    var raw = std.mem.trim(u8, raw_in, " \t");
    if (std.mem.startsWith(u8, raw, "http://") or std.mem.startsWith(u8, raw, "https://")) return;
    if (std.mem.indexOfScalar(u8, raw, '#')) |cut| raw = raw[0..cut];
    const name = if (std.mem.lastIndexOfScalar(u8, raw, '/')) |slash| raw[slash + 1 ..] else raw;
    if (!std.mem.endsWith(u8, name, ".md")) return;
    const stem = name[0 .. name.len - 3];

    const key = try foldKey(ctx.allocator, stem);
    if (ctx.by_stem.get(key)) |other| {
        if (other != self_index) try addEdge(ctx, ctx.notes.items[self_index].id, ctx.notes.items[other].id, .note);
    }
}

fn processInlineTags(ctx: *Ctx, self_index: usize, text: []const u8) !void {
    const self_id = ctx.notes.items[self_index].id;
    var i: usize = 0;
    while (i < text.len) {
        if (text[i] == '#' and (i == 0 or text[i - 1] == ' ' or text[i - 1] == '\t' or text[i - 1] == '\n' or text[i - 1] == '(')) {
            var end = i + 1;
            while (end < text.len and isTagChar(text[end])) end += 1;
            if (end > i + 1) {
                const raw = text[i + 1 .. end];
                const tid = try tagId(ctx.allocator, raw);
                if (!ctx.tags.contains(tid)) try ctx.tags.put(tid, raw);
                try addEdge(ctx, self_id, tid, .tag);
                i = end;
                continue;
            }
        }
        i += 1;
    }
}

fn isTagChar(byte: u8) bool {
    return std.ascii.isAlphanumeric(byte) or byte == '_' or byte == '-' or byte == '/' or byte >= 0x80;
}

fn addEdge(ctx: *Ctx, a_in: []const u8, b_in: []const u8, kind: Kind) !void {
    var a = a_in;
    var b = b_in;
    if (std.mem.order(u8, a, b) == .gt) {
        const tmp = a;
        a = b;
        b = tmp;
    }
    const key = try std.fmt.allocPrint(ctx.allocator, "{s}\x1f{s}", .{ a, b });
    if (ctx.edge_index.get(key)) |index| {
        ctx.edges.items[index].w += 1;
        return;
    }
    try ctx.edge_index.put(key, ctx.edges.items.len);
    try ctx.edges.append(.{ .a = a, .b = b, .w = 1, .kind = kind });
}

fn ghostId(ctx: *Ctx, folded: []const u8, title: []const u8) ![]const u8 {
    const id = try std.fmt.allocPrint(ctx.allocator, "{s}{s}", .{ ghost_prefix, folded });
    if (!ctx.ghosts.contains(id)) try ctx.ghosts.put(id, try ctx.allocator.dupe(u8, title));
    return id;
}

fn tagId(allocator: std.mem.Allocator, raw: []const u8) ![]const u8 {
    const folded = try foldKey(allocator, raw);
    return std.fmt.allocPrint(allocator, "{s}{s}", .{ tag_prefix, folded });
}

/// Minúsculas + transliteración de vocales acentuadas españolas, para
/// emparejar `[[Enlace]]` con el nombre de archivo como hace Obsidian.
fn foldKey(allocator: std.mem.Allocator, input: []const u8) ![]const u8 {
    var out = std.ArrayList(u8).init(allocator);
    var i: usize = 0;
    while (i < input.len) {
        const byte = input[i];
        if (byte < 0x80) {
            try out.append(if (byte >= 'A' and byte <= 'Z') byte + 32 else byte);
            i += 1;
            continue;
        }
        if (byte == 0xC3 and i + 1 < input.len) {
            const next = input[i + 1];
            const mapped: ?u8 = switch (next) {
                0x81, 0xA1 => 'a',
                0x89, 0xA9 => 'e',
                0x8D, 0xAD => 'i',
                0x93, 0xB3 => 'o',
                0x9A, 0xBA => 'u',
                0x91, 0xB1 => 'n',
                0x9C, 0xBC => 'u',
                else => null,
            };
            if (mapped) |ch| {
                try out.append(ch);
                i += 2;
                continue;
            }
        }
        try out.append(byte);
        i += 1;
    }
    return out.toOwnedSlice();
}

/// Quita bloques de código (```...```) y código inline (`...`) para no leer
/// enlaces o etiquetas que solo son ejemplos.
fn scrub(allocator: std.mem.Allocator, body: []const u8) ![]const u8 {
    var out = std.ArrayList(u8).init(allocator);
    var in_fence = false;
    var lines = std.mem.splitScalar(u8, body, '\n');
    while (lines.next()) |line| {
        const left = std.mem.trimLeft(u8, line, " \t");
        if (std.mem.startsWith(u8, left, "```")) {
            in_fence = !in_fence;
            try out.append('\n');
            continue;
        }
        if (in_fence) {
            try out.append('\n');
            continue;
        }
        var in_code = false;
        for (line) |ch| {
            if (ch == '`') {
                in_code = !in_code;
                continue;
            }
            if (!in_code) try out.append(ch);
        }
        try out.append('\n');
    }
    return out.toOwnedSlice();
}

fn nowString(allocator: std.mem.Allocator) ![]const u8 {
    const epoch = std.time.epoch.EpochSeconds{ .secs = @intCast(std.time.timestamp()) };
    const year_day = epoch.getEpochDay().calculateYearDay();
    const month_day = year_day.calculateMonthDay();
    const day_secs = epoch.getDaySeconds();
    return std.fmt.allocPrint(allocator, "{d:0>4}-{d:0>2}-{d:0>2} {d:0>2}:{d:0>2}", .{
        year_day.year,
        month_day.month.numeric(),
        month_day.day_index + 1,
        day_secs.getHoursIntoDay(),
        day_secs.getMinutesIntoHour(),
    });
}

test "buildPayload resuelve wikilinks, enlaces .md y etiquetas del vault" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();

    try tmp.dir.writeFile(.{
        .sub_path = "Inicio.md",
        .data = "---\ntitle: \"Inicio\"\ntags: [indice, personal]\n---\n" ++
            "Va a [[Nota B]] y a [externo](https://example.com) y a [[Falta]].\n" ++
            "#inline\n",
    });
    try tmp.dir.writeFile(.{
        .sub_path = "Nota B.md",
        .data = "Texto con [md](Nota B.md).\n",
    });

    const real = try tmp.dir.realpathAlloc(std.testing.allocator, ".");
    defer std.testing.allocator.free(real);

    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const payload = try buildPayload(allocator, real);
    const parsed = try std.json.parseFromSlice(std.json.Value, allocator, payload, .{});
    const stats = parsed.value.object.get("stats").?.object;

    try std.testing.expectEqual(@as(i64, 2), stats.get("notes").?.integer);
    try std.testing.expectEqual(@as(i64, 3), stats.get("tags").?.integer);
    try std.testing.expectEqual(@as(i64, 2), stats.get("links").?.integer);
    try std.testing.expectEqual(@as(i64, 1), stats.get("ghosts").?.integer);
}
