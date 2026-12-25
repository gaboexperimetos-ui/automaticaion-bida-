pub const head = @embedFile("../static/stitch-v2/shell/head.html");
pub const aside = @embedFile("../static/stitch-v2/shell/aside.html");
pub const topbar = @embedFile("../static/stitch-v2/shell/topbar.html");

pub const dashboard = @embedFile("../static/stitch-v2/_content/clean/index.html");
pub const calendar = @embedFile("../static/stitch-v2/_content/clean/calendar.html");
pub const assistant = @embedFile("../static/stitch-v2/_content/clean/asistente.html");
pub const notes = @embedFile("../static/stitch-v2/_content/clean/notes.html");
pub const mcp = @embedFile("../static/stitch-v2/_content/clean/mcp.html");
pub const material = @embedFile("../static/stitch-v2/_content/clean/material.html");
pub const settings = @embedFile("../static/stitch-v2/_content/clean/settings.html");

pub const Asset = struct { path: []const u8, mime: []const u8, bytes: []const u8 };
pub const files = [_]Asset{
    .{ .path = "/static/app/favicon.svg", .mime = "image/svg+xml", .bytes = @embedFile("../static/app/favicon.svg") },
    .{ .path = "/static/app/nova.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova.css") },
    .{ .path = "/static/app/polish.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/polish.css") },
    .{ .path = "/static/app/shell.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/app/shell.js") },
    .{ .path = "/static/app/charts.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/app/charts.js") },
    .{ .path = "/static/app/audio.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/app/audio.js") },
    .{ .path = "/static/app/reminders.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/app/reminders.js") },
    .{ .path = "/static/stitch-v2/shell/head.html", .mime = "text/html; charset=utf-8", .bytes = head },
    .{ .path = "/static/stitch-v2/shell/aside.html", .mime = "text/html; charset=utf-8", .bytes = aside },
    .{ .path = "/static/stitch-v2/shell/topbar.html", .mime = "text/html; charset=utf-8", .bytes = topbar },
    .{ .path = "/static/stitch-v2/_content/clean/index.html", .mime = "text/html; charset=utf-8", .bytes = dashboard },
    .{ .path = "/static/stitch-v2/_content/clean/calendar.html", .mime = "text/html; charset=utf-8", .bytes = calendar },
    .{ .path = "/static/stitch-v2/_content/clean/asistente.html", .mime = "text/html; charset=utf-8", .bytes = assistant },
    .{ .path = "/static/stitch-v2/_content/clean/notes.html", .mime = "text/html; charset=utf-8", .bytes = notes },
    .{ .path = "/static/stitch-v2/_content/clean/mcp.html", .mime = "text/html; charset=utf-8", .bytes = mcp },
    .{ .path = "/static/stitch-v2/_content/clean/material.html", .mime = "text/html; charset=utf-8", .bytes = material },
    .{ .path = "/static/stitch-v2/_content/clean/settings.html", .mime = "text/html; charset=utf-8", .bytes = settings },
    .{ .path = "/static/study-platform-ui/index.html", .mime = "text/html; charset=utf-8", .bytes = @embedFile("../static/study-platform-ui/index.html") },
    .{ .path = "/static/study-platform-ui/styles.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/study-platform-ui/styles.css") },
    .{ .path = "/static/study-platform-ui/app.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/study-platform-ui/app.js") },
    .{ .path = "/vendor/htmx-2.0.3.min.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/vendor/htmx-2.0.3.min.js") },
    .{ .path = "/vendor/xlsx-0.20.3.full.min.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/vendor/xlsx-0.20.3.full.min.js") },
    .{ .path = "/calendar-ics.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/app/calendar-ics.js") },
    .{ .path = "/office-sheets.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/app/office-sheets.js") },
    .{ .path = "/office-html.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/app/office-html.js") },
    .{ .path = "/static/app/nova-home.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-home.css") },
    .{ .path = "/static/app/nova-notes.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-notes.css") },
    .{ .path = "/static/app/nova-calendar.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-calendar.css") },
    .{ .path = "/static/app/nova-tasks.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-tasks.css") },
    .{ .path = "/static/app/nova-audio.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-audio.css") },
    .{ .path = "/static/app/nova-settings.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-settings.css") },
    .{ .path = "/static/app/nova-search.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-search.css") },
    .{ .path = "/static/app/nova-material.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-material.css") },
    .{ .path = "/static/app/nova-flashcards.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-flashcards.css") },
    .{ .path = "/static/app/nova-academic.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-academic.css") },
    .{ .path = "/static/app/nova-chat.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-chat.css") },
    .{ .path = "/static/app/nova-office.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/nova-office.css") },
    .{ .path = "/static/app/themes.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/themes.css") },
    .{ .path = "/static/app/music.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/music.css") },
    .{ .path = "/static/app/tailwind.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/app/tailwind.css") },
    .{ .path = "/static/app/second-brain.html", .mime = "text/html; charset=utf-8", .bytes = @embedFile("../static/app/second-brain.html") },
    .{ .path = "/static/wiki/404.html", .mime = "text/html; charset=utf-8", .bytes = @embedFile("../static/wiki/404.html") },
    .{ .path = "/static/wiki/index.html", .mime = "text/html; charset=utf-8", .bytes = @embedFile("../static/wiki/index.html") },
    .{ .path = "/static/wiki/index.txt", .mime = "text/plain; charset=utf-8", .bytes = @embedFile("../static/wiki/index.txt") },
    .{ .path = "/static/wiki/systemData.json", .mime = "application/json; charset=utf-8", .bytes = @embedFile("../static/wiki/systemData.json") },
    .{ .path = "/static/wiki/_next/static/chunks/203.5e471703ede0c607.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/203.5e471703ede0c607.js") },
    .{ .path = "/static/wiki/_next/static/chunks/255-f9a2fa50e1592a17.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/255-f9a2fa50e1592a17.js") },
    .{ .path = "/static/wiki/_next/static/chunks/353-09613cf136caff11.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/353-09613cf136caff11.js") },
    .{ .path = "/static/wiki/_next/static/chunks/4bd1b696-c023c6e3521b1417.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/4bd1b696-c023c6e3521b1417.js") },
    .{ .path = "/static/wiki/_next/static/chunks/566.913de8cb8a99844a.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/566.913de8cb8a99844a.js") },
    .{ .path = "/static/wiki/_next/static/chunks/b055d1fb.1ef1124293c2fb4e.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/b055d1fb.1ef1124293c2fb4e.js") },
    .{ .path = "/static/wiki/_next/static/chunks/b536a0f1.ea017d76c6e38dd6.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/b536a0f1.ea017d76c6e38dd6.js") },
    .{ .path = "/static/wiki/_next/static/chunks/bd904a5c.8006e2056e2392e6.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/bd904a5c.8006e2056e2392e6.js") },
    .{ .path = "/static/wiki/_next/static/chunks/framework-28b60818f5cffd83.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/framework-28b60818f5cffd83.js") },
    .{ .path = "/static/wiki/_next/static/chunks/main-2e51b6cdfe0bd912.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/main-2e51b6cdfe0bd912.js") },
    .{ .path = "/static/wiki/_next/static/chunks/main-app-9d5ad791ed0b90bd.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/main-app-9d5ad791ed0b90bd.js") },
    .{ .path = "/static/wiki/_next/static/chunks/polyfills-42372ed130431b0a.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/polyfills-42372ed130431b0a.js") },
    .{ .path = "/static/wiki/_next/static/chunks/webpack-65e638994f312da6.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/webpack-65e638994f312da6.js") },
    .{ .path = "/static/wiki/_next/static/chunks/app/layout-ac8d2e33983ea901.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/app/layout-ac8d2e33983ea901.js") },
    .{ .path = "/static/wiki/_next/static/chunks/app/page-dd983d415bbaf9a8.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/app/page-dd983d415bbaf9a8.js") },
    .{ .path = "/static/wiki/_next/static/chunks/app/_not-found/page-5df7d81254b237bc.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/app/_not-found/page-5df7d81254b237bc.js") },
    .{ .path = "/static/wiki/_next/static/chunks/app/system/page-89080b3698d3d39b.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/app/system/page-89080b3698d3d39b.js") },
    .{ .path = "/static/wiki/_next/static/chunks/pages/_app-7d307437aca18ad4.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/pages/_app-7d307437aca18ad4.js") },
    .{ .path = "/static/wiki/_next/static/chunks/pages/_error-cb2a52f75f2162e2.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/chunks/pages/_error-cb2a52f75f2162e2.js") },
    .{ .path = "/static/wiki/_next/static/css/685a9b2229a8b1fe.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/css/685a9b2229a8b1fe.css") },
    .{ .path = "/static/wiki/_next/static/media/0aa834ed78bf6d07-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/0aa834ed78bf6d07-s.woff2") },
    .{ .path = "/static/wiki/_next/static/media/247f518b374dfebf-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/247f518b374dfebf-s.woff2") },
    .{ .path = "/static/wiki/_next/static/media/586e57b3d60ee73a-s.p.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/586e57b3d60ee73a-s.p.woff2") },
    .{ .path = "/static/wiki/_next/static/media/5d8150c9c1980af3-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/5d8150c9c1980af3-s.woff2") },
    .{ .path = "/static/wiki/_next/static/media/67957d42bae0796d-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/67957d42bae0796d-s.woff2") },
    .{ .path = "/static/wiki/_next/static/media/67d05234e2c78330-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/67d05234e2c78330-s.woff2") },
    .{ .path = "/static/wiki/_next/static/media/886030b0b59bc5a7-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/886030b0b59bc5a7-s.woff2") },
    .{ .path = "/static/wiki/_next/static/media/939c4f875ee75fbb-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/939c4f875ee75fbb-s.woff2") },
    .{ .path = "/static/wiki/_next/static/media/ab9845246b4c52db-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/ab9845246b4c52db-s.woff2") },
    .{ .path = "/static/wiki/_next/static/media/bb3ef058b751a6ad-s.p.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/bb3ef058b751a6ad-s.p.woff2") },
    .{ .path = "/static/wiki/_next/static/media/cf0b9ca3797ca3ed-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/cf0b9ca3797ca3ed-s.woff2") },
    .{ .path = "/static/wiki/_next/static/media/df744196b66eb53f-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/df744196b66eb53f-s.woff2") },
    .{ .path = "/static/wiki/_next/static/media/f911b923c6adde36-s.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/wiki/_next/static/media/f911b923c6adde36-s.woff2") },
    .{ .path = "/static/wiki/_next/static/yiwmjWMgQUDlM0LS38ukE/_buildManifest.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/yiwmjWMgQUDlM0LS38ukE/_buildManifest.js") },
    .{ .path = "/static/wiki/_next/static/yiwmjWMgQUDlM0LS38ukE/_ssgManifest.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/wiki/_next/static/yiwmjWMgQUDlM0LS38ukE/_ssgManifest.js") },
    .{ .path = "/static/wiki/404/index.html", .mime = "text/html; charset=utf-8", .bytes = @embedFile("../static/wiki/404/index.html") },
    .{ .path = "/static/wiki/system/index.html", .mime = "text/html; charset=utf-8", .bytes = @embedFile("../static/wiki/system/index.html") },
    .{ .path = "/static/wiki/system/index.txt", .mime = "text/plain; charset=utf-8", .bytes = @embedFile("../static/wiki/system/index.txt") },
    .{ .path = "/static/app/graph-vendor.min.js", .mime = "application/javascript; charset=utf-8", .bytes = @embedFile("../static/app/graph-vendor.min.js") },
    .{ .path = "/fonts.css", .mime = "text/css; charset=utf-8", .bytes = @embedFile("../static/fonts.css") },
    .{ .path = "/fonts/inter-latin.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/fonts/inter-latin.woff2") },
    .{ .path = "/fonts/inter-latin-ext.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/fonts/inter-latin-ext.woff2") },
    .{ .path = "/fonts/manrope-latin.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/fonts/manrope-latin.woff2") },
    .{ .path = "/fonts/manrope-latin-ext.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/fonts/manrope-latin-ext.woff2") },
    .{ .path = "/fonts/space-grotesk-latin.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/fonts/space-grotesk-latin.woff2") },
    .{ .path = "/fonts/space-grotesk-latin-ext.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/fonts/space-grotesk-latin-ext.woff2") },
    .{ .path = "/fonts/dm-sans-latin.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/fonts/dm-sans-latin.woff2") },
    .{ .path = "/fonts/dm-sans-latin-ext.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/fonts/dm-sans-latin-ext.woff2") },
    .{ .path = "/fonts/material-symbols-outlined.woff2", .mime = "font/woff2", .bytes = @embedFile("../static/fonts/material-symbols-outlined.woff2") },
};

fn assetByPath(wanted: []const u8) ?Asset {
    for (files) |file| if (std.mem.eql(u8, wanted, file.path)) return file;
    return null;
}

var gzip_mutex = std.Thread.Mutex{};
var gzip_cache = [_]?[]const u8{null} ** files.len;

fn compressible(mime: []const u8) bool {
    return std.mem.startsWith(u8, mime, "text/") or
        std.mem.startsWith(u8, mime, "application/javascript") or
        std.mem.startsWith(u8, mime, "application/json") or
        std.mem.eql(u8, mime, "image/svg+xml");
}

fn compressGzip(data: []const u8) ?[]const u8 {
    var out = std.ArrayList(u8).init(std.heap.page_allocator);
    defer out.deinit();
    var stream = std.io.fixedBufferStream(data);
    std.compress.gzip.compress(stream.reader(), out.writer(), .{}) catch return null;
    return out.toOwnedSlice() catch null;
}

/// Comprime unos bytes arbitrarios (respuestas dinamicas como el tema activo).
pub fn gzip(data: []const u8) ?[]const u8 {
    return compressGzip(data);
}

fn fnv(bytes: []const u8) u64 {
    var hash: u64 = 0xcbf29ce484222325;
    for (bytes) |byte| {
        hash ^= byte;
        hash *%= 0x100000001b3;
    }
    return hash;
}

pub fn etagForBytes(bytes: []const u8) []const u8 {
    return std.fmt.allocPrint(std.heap.page_allocator, "\"{x}\"", .{fnv(bytes)}) catch "\"\"";
}

fn knownTheme(theme: []const u8) bool {
    const names = [_][]const u8{ "gruvbox", "osaka-jade", "tokyo-night", "catppuccin", "nord", "dracula", "rose-pine", "everforest", "solarized", "kanagawa", "nebula", "aurora" };
    for (names) |name| if (std.mem.eql(u8, theme, name)) return true;
    return false;
}

/// Solo el bloque del tema activo mas el estilo comun. El resto del archivo
/// son las otras 10 paletas, que no se usan y bloquean el pintado.
/// Grupo de CSS del shell segun la ruta. Cada grupo es un `nova-<grupo>.css`
/// generado desde nova.css con las reglas que esa pagina usa.
pub fn novaGroup(path: []const u8) []const u8 {
    if (std.mem.eql(u8, path, "/") or std.mem.eql(u8, path, "/dashboard") or
        std.mem.eql(u8, path, "/dashboard/"))
        return "home";
    if (std.mem.startsWith(u8, path, "/dashboard/notes")) return "notes";
    if (std.mem.startsWith(u8, path, "/dashboard/calendar")) return "calendar";
    if (std.mem.startsWith(u8, path, "/dashboard/tasks")) return "tasks";
    if (std.mem.startsWith(u8, path, "/dashboard/reminders")) return "tasks";
    if (std.mem.startsWith(u8, path, "/dashboard/audio")) return "audio";
    if (std.mem.startsWith(u8, path, "/dashboard/settings")) return "settings";
    if (std.mem.startsWith(u8, path, "/dashboard/search")) return "search";
    if (std.mem.startsWith(u8, path, "/dashboard/material")) return "material";
    if (std.mem.startsWith(u8, path, "/dashboard/flashcards")) return "flashcards";
    if (std.mem.eql(u8, path, "/dashboard/chat") or std.mem.eql(u8, path, "/dashboard/ai")) return "chat";
    if (std.mem.startsWith(u8, path, "/office")) return "office";
    return "academic";
}

/// CSS del grupo pedido, con el mismo ETag y compresion que el resto.
pub fn groupCss(allocator: std.mem.Allocator, group: []const u8) ?[]const u8 {
    var buf: [64]u8 = undefined;
    const path = std.fmt.bufPrint(&buf, "/static/app/nova-{s}.css", .{group}) catch return null;
    const asset = assetByPath(path) orelse return null;
    _ = allocator;
    return asset.bytes;
}

pub fn groupPath(group: []const u8) ?[]const u8 {
    var buf: [64]u8 = undefined;
    const path = std.fmt.bufPrint(&buf, "/static/app/nova-{s}.css", .{group}) catch return null;
    for (files) |file| if (std.mem.eql(u8, file.path, path)) return file.path;
    return null;
}

pub fn themeCss(allocator: std.mem.Allocator, theme: []const u8) []const u8 {
    const css = assetByPath("/static/app/themes.css").?.bytes;
    const first = std.mem.indexOf(u8, css, "html[data-theme=\"") orelse return css;
    if (!knownTheme(theme)) return themeCss(allocator, "nebula");
    var buf: [64]u8 = undefined;
    const marker = std.fmt.bufPrint(&buf, "html[data-theme=\"{s}\"] {{", .{theme}) catch return css[0..first];
    const start = std.mem.indexOf(u8, css, marker) orelse return themeCss(allocator, "nebula");
    const close = std.mem.indexOf(u8, css[start..], "\n}\n") orelse return css[0..first];
    const end = start + close + 3;
    const prefix = css[0..first];
    const block = css[start..end];
    if (std.mem.eql(u8, theme, "nebula")) {
        const out = allocator.alloc(u8, prefix.len + block.len) catch return prefix;
        @memcpy(out[0..prefix.len], prefix);
        @memcpy(out[prefix.len..], block);
        return out;
    }
    const shared = std.mem.indexOf(u8, css[end..], "/* Estilo común") orelse {
        const out = allocator.alloc(u8, prefix.len + block.len) catch return prefix;
        @memcpy(out[0..prefix.len], prefix);
        @memcpy(out[prefix.len..], block);
        return out;
    };
    var tail = css[end + shared ..];
    // Las paletas CyberHex no estan en el selector de temas: se sirven solo
    // si el tema activo es una de ellas (hoy el selector cae a nebula).
    if (std.mem.indexOf(u8, tail, "html[data-theme=\"cyberhex-")) |cut| tail = tail[0..cut];
    const out = allocator.alloc(u8, prefix.len + block.len + tail.len) catch return prefix;
    @memcpy(out[0..prefix.len], prefix);
    @memcpy(out[prefix.len .. prefix.len + block.len], block);
    @memcpy(out[prefix.len + block.len ..], tail);
    return out;
}

pub fn indexOf(path: []const u8) ?usize {
    for (files, 0..) |file, i| if (std.mem.eql(u8, path, file.path)) return i;
    return null;
}

/// Version gzip de un asset embebido. Se genera una vez y se reutiliza.
pub fn gzipForPath(path: []const u8) ?[]const u8 {
    const index = indexOf(path) orelse return null;
    gzip_mutex.lock();
    defer gzip_mutex.unlock();
    if (gzip_cache[index]) |cached| return cached;
    if (!compressible(files[index].mime)) return null;
    const compressed = compressGzip(files[index].bytes) orelse return null;
    gzip_cache[index] = compressed;
    return compressed;
}

/// Precomprime al arrancar para que la primera pagina no pague el coste.
pub fn warmCompression() void {
    for (files) |file| _ = gzipForPath(file.path);
}

var etag_cache = [_]?[]const u8{null} ** files.len;

/// ETag estable por asset: cambia si cambian los bytes embebidos.
pub fn etagForPath(path: []const u8) ?[]const u8 {
    const index = indexOf(path) orelse return null;
    gzip_mutex.lock();
    defer gzip_mutex.unlock();
    if (etag_cache[index]) |cached| return cached;
    var hash: u64 = 0xcbf29ce484222325;
    for (files[index].bytes) |byte| {
        hash ^= byte;
        hash *%= 0x100000001b3;
    }
    const tag = std.fmt.allocPrint(std.heap.page_allocator, "\"{x}\"", .{hash}) catch return null;
    etag_cache[index] = tag;
    return tag;
}

pub fn find(path: []const u8) ?Asset {
    for (files) |file| if (std.mem.eql(u8, path, file.path)) return file;
    if (std.mem.eql(u8, path, "/favicon.svg") or std.mem.eql(u8, path, "/favicon.ico")) return files[0];
    if (std.mem.eql(u8, path, "/nova.css")) return files[1];
    if (std.mem.eql(u8, path, "/polish.css")) return files[2];
    if (std.mem.eql(u8, path, "/shell.js")) return files[3];
    if (std.mem.eql(u8, path, "/charts.js")) return assetByPath("/static/app/charts.js");
    if (std.mem.eql(u8, path, "/audio.js")) return assetByPath("/static/app/audio.js");
    if (std.mem.eql(u8, path, "/themes.css")) return assetByPath("/static/app/themes.css");
    if (std.mem.eql(u8, path, "/music.css")) return assetByPath("/static/app/music.css");
    if (std.mem.eql(u8, path, "/tailwind.css")) return assetByPath("/static/app/tailwind.css");
    if (std.mem.eql(u8, path, "/static/app/second-brain.html")) return assetByPath("/static/app/second-brain.html");
    if (std.mem.eql(u8, path, "/static/app/graph-vendor.min.js")) return assetByPath("/static/app/graph-vendor.min.js");
    if (std.mem.eql(u8, path, "/fonts.css")) return assetByPath("/fonts.css");
    if (std.mem.eql(u8, path, "/styles.css")) return assetByPath("/static/study-platform-ui/styles.css");
    if (std.mem.eql(u8, path, "/app.js")) return assetByPath("/static/study-platform-ui/app.js");
    if (std.mem.startsWith(u8, path, "/app-assets/")) {
        const suffix = path[12..];
        const canonical = std.fmt.allocPrint(std.heap.page_allocator, "/static/app/{s}", .{suffix}) catch return null;
        defer std.heap.page_allocator.free(canonical);
        for (files) |file| if (std.mem.eql(u8, canonical, file.path)) return file;
    }
    return null;
}

const std = @import("std");
