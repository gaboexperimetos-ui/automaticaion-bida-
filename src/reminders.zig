//! Recordatorios locales con fecha y hora.
//!
//! El cliente convierte la hora local a UTC y la envía como
//! `YYYY-MM-DDTHH:MM:SSZ`, de modo que el servidor puede ordenar y comparar
//! con `strftime('%Y-%m-%dT%H:%M:%SZ','now')` sin depender del huso del
//! proceso. El aviso lo pinta `reminders.js` (toast + Web Notification) y el
//! usuario lo confirma con `acked_at`.

const std = @import("std");
const http = @import("http.zig");
const sqlite = @import("sqlite.zig");
const json = @import("jsonutil.zig");
const security = @import("security.zig");

const MAX_TITLE = 200;
const MAX_BODY = 2000;
const LIST_LIMIT = 200;

pub const Row = struct {
    id: i64,
    title: []const u8,
    body: []const u8,
    due_at: []const u8,
    done: bool,
    acked: bool,
};

pub fn handles(path: []const u8) bool {
    return std.mem.eql(u8, path, "/api/reminders") or std.mem.startsWith(u8, path, "/api/reminders/");
}

/// Formato exacto: `YYYY-MM-DDTHH:MM:SSZ`.
pub fn validUtc(raw: []const u8) bool {
    const s = std.mem.trim(u8, raw, " \t\r\n");
    if (s.len != 20) return false;
    const digit_positions = [_]usize{ 0, 1, 2, 3, 5, 6, 8, 9, 11, 12, 14, 15, 17, 18 };
    for (digit_positions) |i| if (!std.ascii.isDigit(s[i])) return false;
    if (s[4] != '-' or s[7] != '-' or s[10] != 'T' or s[13] != ':' or s[16] != ':' or s[19] != 'Z') return false;
    const month = std.fmt.parseInt(u8, s[5..7], 10) catch return false;
    const day = std.fmt.parseInt(u8, s[8..10], 10) catch return false;
    const hour = std.fmt.parseInt(u8, s[11..13], 10) catch return false;
    const minute = std.fmt.parseInt(u8, s[14..16], 10) catch return false;
    const second = std.fmt.parseInt(u8, s[17..19], 10) catch return false;
    if (month < 1 or month > 12 or day < 1) return false;
    const days_in_month = [_]u8{ 0, 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 };
    if (day > days_in_month[month]) return false;
    if (hour > 23 or minute > 59 or second > 59) return false;
    return true;
}

fn readRow(allocator: std.mem.Allocator, stmt: *sqlite.Statement) !Row {
    return .{
        .id = stmt.int64(0),
        .title = try allocator.dupe(u8, stmt.text(1)),
        .body = try allocator.dupe(u8, stmt.text(2)),
        .due_at = try allocator.dupe(u8, stmt.text(3)),
        .done = stmt.int64(4) != 0,
        .acked = !stmt.isNull(5),
    };
}

const COLUMNS = "id,title,body,due_at,done,acked_at";

fn list(allocator: std.mem.Allocator, db: *sqlite.Db) ![]Row {
    const sql = try std.fmt.allocPrint(allocator, "SELECT {s} FROM reminders ORDER BY done ASC, due_at ASC LIMIT {d}", .{ COLUMNS, LIST_LIMIT });
    var stmt = try db.prepare(sql);
    defer stmt.deinit();
    var out: std.ArrayListUnmanaged(Row) = .empty;
    while (try stmt.next()) try out.append(allocator, try readRow(allocator, &stmt));
    return out.items;
}

fn rowById(allocator: std.mem.Allocator, db: *sqlite.Db, id: i64) !?Row {
    const sql = try std.fmt.allocPrint(allocator, "SELECT {s} FROM reminders WHERE id=?1", .{COLUMNS});
    var stmt = try db.prepare(sql);
    defer stmt.deinit();
    try stmt.bindInt(1, id);
    if (!try stmt.next()) return null;
    return try readRow(allocator, &stmt);
}

fn cleanText(allocator: std.mem.Allocator, raw: []const u8, max: usize) ![]const u8 {
    const trimmed = std.mem.trim(u8, raw, " \t\r\n");
    var end = @min(trimmed.len, max);
    // No cortar a mitad de un carácter UTF-8 multibyte.
    while (end > 0 and end < trimmed.len and (trimmed[end] & 0xC0) == 0x80) end -= 1;
    return allocator.dupe(u8, trimmed[0..end]);
}

fn create(allocator: std.mem.Allocator, db: *sqlite.Db, payload: std.json.Value) !http.Response {
    const title_raw = json.getString(payload, "title") orelse return jsonError(allocator, 400, "Falta el título");
    const title = try cleanText(allocator, title_raw, MAX_TITLE);
    if (title.len == 0) return jsonError(allocator, 400, "El título no puede estar vacío");
    const body_raw = json.getString(payload, "body") orelse "";
    const body = try cleanText(allocator, body_raw, MAX_BODY);
    const due_raw = json.getString(payload, "due_at") orelse return jsonError(allocator, 400, "Falta la fecha");
    if (!validUtc(due_raw)) return jsonError(allocator, 400, "La fecha debe ser ISO-8601 UTC (YYYY-MM-DDTHH:MM:SSZ)");

    var stmt = try db.prepare("INSERT INTO reminders(title,body,due_at) VALUES(?1,?2,?3)");
    defer stmt.deinit();
    try stmt.bindText(1, title);
    try stmt.bindText(2, body);
    try stmt.bindText(3, std.mem.trim(u8, due_raw, " \t\r\n"));
    _ = try stmt.next();
    const id = db.lastInsertRowId();
    return jsonResponse(allocator, 201, try rowValue(allocator, (try rowById(allocator, db, id)).?));
}

pub fn handleApi(allocator: std.mem.Allocator, db: *sqlite.Db, request: *const http.Request) !http.Response {
    const path = request.path;
    if (std.mem.eql(u8, path, "/api/reminders")) {
        if (std.mem.eql(u8, request.method, "GET")) {
            const rows = try list(allocator, db);
            var items = std.json.Array.init(allocator);
            for (rows) |row| try items.append(try rowValue(allocator, row));
            var obj = std.json.ObjectMap.init(allocator);
            try obj.put("count", .{ .integer = @intCast(items.items.len) });
            try obj.put("reminders", .{ .array = items });
            return jsonResponse(allocator, 200, .{ .object = obj });
        }
        if (std.mem.eql(u8, request.method, "POST")) {
            const payload = json.parse(allocator, request.body) catch return jsonError(allocator, 400, "JSON no válido");
            return create(allocator, db, payload);
        }
        return methodNotAllowed(allocator);
    }

    const rest = path["/api/reminders/".len..];
    var id_part = rest;
    var ack = false;
    if (std.mem.indexOfScalar(u8, rest, '/')) |slash| {
        id_part = rest[0..slash];
        const tail = rest[slash + 1 ..];
        if (!std.mem.eql(u8, tail, "ack")) return jsonError(allocator, 404, "not_found");
        ack = true;
    }
    const id = std.fmt.parseInt(i64, id_part, 10) catch return jsonError(allocator, 400, "Id no válido");

    if (ack) {
        if (!std.mem.eql(u8, request.method, "POST")) return methodNotAllowed(allocator);
        var stmt = try db.prepare("UPDATE reminders SET acked_at=strftime('%Y-%m-%dT%H:%M:%SZ','now'), updated_at=strftime('%Y-%m-%dT%H:%M:%SZ','now') WHERE id=?1 AND done=0");
        defer stmt.deinit();
        try stmt.bindInt(1, id);
        _ = try stmt.next();
        return jsonResponse(allocator, 200, try json.object(allocator, &.{.{ .key = "acked", .value = .{ .bool = true } }}));
    }

    if (std.mem.eql(u8, request.method, "DELETE")) {
        var stmt = try db.prepare("DELETE FROM reminders WHERE id=?1");
        defer stmt.deinit();
        try stmt.bindInt(1, id);
        _ = try stmt.next();
        if (db.changes() == 0) return jsonError(allocator, 404, "El recordatorio no existe");
        return jsonResponse(allocator, 200, try json.object(allocator, &.{
            .{ .key = "deleted", .value = .{ .bool = true } },
            .{ .key = "id", .value = .{ .integer = id } },
        }));
    }

    if (std.mem.eql(u8, request.method, "POST") or std.mem.eql(u8, request.method, "PUT")) {
        const payload = json.parse(allocator, request.body) catch return jsonError(allocator, 400, "JSON no válido");
        const done = json.getBool(payload, "done") orelse return jsonError(allocator, 400, "Falta done");
        var stmt = try db.prepare("UPDATE reminders SET done=?1, acked_at=CASE WHEN ?1=1 THEN COALESCE(acked_at,strftime('%Y-%m-%dT%H:%M:%SZ','now')) ELSE acked_at END, updated_at=strftime('%Y-%m-%dT%H:%M:%SZ','now') WHERE id=?2");
        defer stmt.deinit();
        try stmt.bindInt(1, if (done) 1 else 0);
        try stmt.bindInt(2, id);
        _ = try stmt.next();
        if (db.changes() == 0) return jsonError(allocator, 404, "El recordatorio no existe");
        return jsonResponse(allocator, 200, try rowValue(allocator, (try rowById(allocator, db, id)).?));
    }
    return methodNotAllowed(allocator);
}

fn rowValue(allocator: std.mem.Allocator, row: Row) !std.json.Value {
    var obj = std.json.ObjectMap.init(allocator);
    try obj.put("id", .{ .integer = row.id });
    try obj.put("title", .{ .string = row.title });
    try obj.put("body", .{ .string = row.body });
    try obj.put("due_at", .{ .string = row.due_at });
    try obj.put("done", .{ .bool = row.done });
    try obj.put("acked", .{ .bool = row.acked });
    return .{ .object = obj };
}

pub fn renderPage(allocator: std.mem.Allocator, db: *sqlite.Db) ![]const u8 {
    const rows = try list(allocator, db);
    var pending: usize = 0;
    for (rows) |row| if (!row.done) {
        pending += 1;
    };

    var out: std.ArrayListUnmanaged(u8) = .empty;
    try out.appendSlice(
        allocator,
        "<div class=\"nx-page nova-page nx-inbox-page\">" ++
            "<header class=\"nx-page-header nova-page-head\"><div><p class=\"nx-eyebrow\">Recordatorios</p>" ++
            "<h1>Que no se te pase nada.</h1><p>Avisos con fecha y hora. NOVA te los recuerda aunque estés en otra pantalla.</p></div>" ++
            "<div class=\"nx-button-row\"><button type=\"button\" class=\"nx-button nx-button-secondary\" id=\"nx-reminders-perm\">" ++
            "<span class=\"material-symbols-outlined\">notifications_active</span>Activar notificaciones</button></div></header>",
    );

    try out.appendSlice(
        allocator,
        "<section class=\"nx-panel\"><div class=\"nx-panel-head\"><div><p class=\"nx-eyebrow\">Nuevo</p><h2>Programar un recordatorio</h2></div></div>" ++
            "<form id=\"nx-reminder-form\" class=\"nx-form-grid\">" ++
            "<label class=\"nx-field\"><span class=\"nx-field-label\">Título</span>" ++
            "<input name=\"title\" maxlength=\"200\" required placeholder=\"Entregar el informe de Física\"></label>" ++
            "<label class=\"nx-field\"><span class=\"nx-field-label\">Cuándo</span>" ++
            "<input name=\"due\" type=\"datetime-local\" required></label>" ++
            "<label class=\"nx-field nx-field-full\"><span class=\"nx-field-label\">Detalle (opcional)</span>" ++
            "<textarea name=\"body\" maxlength=\"2000\" rows=\"2\" placeholder=\"Contexto, enlaces o pasos\"></textarea></label>" ++
            "<div class=\"nx-field-full nx-reminder-actions\"><button type=\"submit\" class=\"nx-button nx-button-primary\">Crear recordatorio</button>" ++
            "<span id=\"nx-reminder-status\" class=\"nx-academic-muted\" role=\"status\" aria-live=\"polite\"></span></div></form></section>",
    );

    try out.appendSlice(allocator, "<section class=\"nx-panel nx-inbox-panel\"><div class=\"nx-panel-head\"><div><p class=\"nx-eyebrow\">Agenda</p><h2>Tus recordatorios</h2></div>");
    var meta_buf: [64]u8 = undefined;
    const meta = std.fmt.bufPrint(&meta_buf, "{d} pendiente(s)", .{pending}) catch "pendientes";
    try out.appendSlice(allocator, "<span class=\"nx-academic-muted\">");
    try out.appendSlice(allocator, meta);
    try out.appendSlice(allocator, "</span></div><ul class=\"nx-inbox-list\" id=\"nx-reminder-list\">");

    if (rows.len == 0) {
        try out.appendSlice(allocator, "<li class=\"nx-inbox-row\"><div class=\"nx-inbox-body\"><strong>Sin recordatorios todavía.</strong><p class=\"nx-academic-muted\">Crea el primero con el formulario de arriba.</p></div></li>");
    }
    for (rows) |row| {
        const title = try security.htmlEscape(allocator, row.title);
        const body = try security.htmlEscape(allocator, row.body);
        const due = try security.htmlEscape(allocator, row.due_at);
        try out.appendSlice(allocator, "<li class=\"nx-inbox-row");
        if (row.done) try out.appendSlice(allocator, "\" style=\"opacity:.55");
        try out.appendSlice(allocator, "\" data-reminder-row=\"");
        try out.appendSlice(allocator, try std.fmt.allocPrint(allocator, "{d}\" data-done=\"{d}", .{ row.id, if (row.done) @as(u8, 1) else 0 }));
        try out.appendSlice(allocator, "\"><button type=\"button\" class=\"nx-inbox-open\" data-reminder-toggle=\"");
        try out.appendSlice(allocator, try std.fmt.allocPrint(allocator, "{d}", .{row.id}));
        try out.appendSlice(allocator, "\" aria-label=\"");
        try out.appendSlice(allocator, if (row.done) "Marcar como pendiente" else "Marcar como hecho");
        try out.appendSlice(allocator, "\"><span class=\"material-symbols-outlined\">");
        try out.appendSlice(allocator, if (row.done) "check_circle" else "radio_button_unchecked");
        try out.appendSlice(allocator, "</span></button><div class=\"nx-inbox-body\"><strong");
        if (row.done) try out.appendSlice(allocator, " style=\"text-decoration:line-through\"");
        try out.appendSlice(allocator, ">");
        try out.appendSlice(allocator, title);
        try out.appendSlice(allocator, "</strong>");
        if (body.len > 0) {
            try out.appendSlice(allocator, "<p class=\"nx-academic-muted\">");
            try out.appendSlice(allocator, body);
            try out.appendSlice(allocator, "</p>");
        }
        try out.appendSlice(allocator, "<time class=\"nx-inbox-due\" datetime=\"");
        try out.appendSlice(allocator, due);
        try out.appendSlice(allocator, "\" data-utc=\"");
        try out.appendSlice(allocator, due);
        try out.appendSlice(allocator, "\">");
        try out.appendSlice(allocator, due);
        try out.appendSlice(allocator, "</time></div><button type=\"button\" class=\"nx-inbox-open\" data-reminder-delete=\"");
        try out.appendSlice(allocator, try std.fmt.allocPrint(allocator, "{d}", .{row.id}));
        try out.appendSlice(allocator, "\" aria-label=\"Eliminar recordatorio\"><span class=\"material-symbols-outlined\">delete</span></button></li>");
    }
    try out.appendSlice(allocator, "</ul></section></div>");
    return out.items;
}

fn jsonResponse(allocator: std.mem.Allocator, status: u16, value: std.json.Value) !http.Response {
    return .{ .status = status, .content_type = "application/json; charset=utf-8", .body = try json.stringify(allocator, value) };
}

fn jsonError(allocator: std.mem.Allocator, status: u16, message: []const u8) !http.Response {
    return jsonResponse(allocator, status, try json.object(allocator, &.{.{ .key = "error", .value = .{ .string = message } }}));
}

fn methodNotAllowed(allocator: std.mem.Allocator) !http.Response {
    return jsonError(allocator, 405, "method_not_allowed");
}

test "validUtc acepta ISO-8601 UTC y rechaza el resto" {
    try std.testing.expect(validUtc("2026-12-01T08:30:00Z"));
    try std.testing.expect(!validUtc("2026-12-01T08:30:00"));
    try std.testing.expect(!validUtc("2026-12-01 08:30:00Z"));
    try std.testing.expect(!validUtc("2026-13-01T08:30:00Z"));
    try std.testing.expect(!validUtc("2026-12-01T24:00:00Z"));
    try std.testing.expect(!validUtc(""));
}
