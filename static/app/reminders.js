/*! NOVA · recordatorios.
 *
 * Dos responsabilidades:
 *   1. Vigilante global (todas las páginas del shell): consulta
 *      /api/reminders cada 30 s y avisa con toast + Web Notification de los
 *      que vencen sin confirmar. Al mostrarlos los marca con /ack para no
 *      repetirlos en otra pestaña ni tras recargar.
 *   2. Formulario de /dashboard/reminders: crear, marcar hecho y borrar.
 *
 * El servidor guarda `due_at` en UTC (YYYY-MM-DDTHH:MM:SSZ); aquí se convierte
 * desde/hacia la hora local del navegador. Sin dependencias.
 */
(function () {
  "use strict";

  if (window.__NOVA_REMINDERS__) { return; }
  window.__NOVA_REMINDERS__ = true;

  var toast = function (msg, kind, ms) {
    if (window.__SP__ && window.__SP__.toast) { window.__SP__.toast(msg, kind || "info", ms); }
  };

  function api(path, opts) {
    var init = Object.assign({ headers: { "Content-Type": "application/json" } }, opts || {});
    return fetch(path, init).then(function (r) {
      return r.json().catch(function () { return {}; }).then(function (body) {
        if (!r.ok) { throw new Error(body && body.error ? body.error : ("HTTP " + r.status)); }
        return body;
      });
    });
  }

  function toUtcIso(localValue) {
    var d = new Date(localValue);
    if (isNaN(d.getTime())) { return null; }
    return d.toISOString().replace(/\.\d{3}Z$/, "Z");
  }

  function fmtLocal(utc) {
    var d = new Date(utc);
    if (isNaN(d.getTime())) { return utc; }
    try {
      return d.toLocaleString("es", {
        weekday: "short", day: "2-digit", month: "short",
        hour: "2-digit", minute: "2-digit"
      });
    } catch (e) { return d.toLocaleString(); }
  }

  function paintTimes(root) {
    (root || document).querySelectorAll("time[data-utc]").forEach(function (el) {
      el.textContent = fmtLocal(el.getAttribute("data-utc"));
    });
  }

  /* --------------------------- avisos --------------------------- */
  var notified = {};
  var polling = false;

  function notify(rem) {
    var title = rem.title || "Recordatorio";
    toast("\u23F0 " + title, "info", 9000);
    if ("Notification" in window && Notification.permission === "granted") {
      try {
        var n = new Notification(title, { body: rem.body || "Es la hora de tu recordatorio.", tag: "nova-reminder-" + rem.id });
        n.onclick = function () { window.focus(); n.close(); };
      } catch (e) {}
    }
    api("/api/reminders/" + rem.id + "/ack", { method: "POST" }).catch(function () {});
  }

  function poll() {
    if (polling || document.hidden) { return; }
    polling = true;
    api("/api/reminders").then(function (data) {
      var now = Date.now();
      (data.reminders || []).forEach(function (rem) {
        if (rem.done || rem.acked || notified[rem.id]) { return; }
        var due = Date.parse(rem.due_at);
        if (isNaN(due) || due > now) { return; }
        notified[rem.id] = true;
        notify(rem);
      });
    }).catch(function () {}).then(function () { polling = false; });
  }

  /* ------------------------- página de recordatorios ------------------------- */
  function initPage() {
    var form = document.getElementById("nx-reminder-form");
    var list = document.getElementById("nx-reminder-list");
    if (!form && !list) { return; }

    var status = document.getElementById("nx-reminder-status");

    var permBtn = document.getElementById("nx-reminders-perm");
    if (permBtn) {
      var syncPerm = function () {
        if (!("Notification" in window)) {
          permBtn.disabled = true;
          permBtn.lastChild.textContent = "Sin soporte de notificaciones";
          return;
        }
        if (Notification.permission === "granted") {
          permBtn.lastChild.textContent = "Notificaciones activas";
          permBtn.disabled = true;
        }
      };
      syncPerm();
      permBtn.addEventListener("click", function () {
        if (!("Notification" in window)) { return; }
        Notification.requestPermission().then(function () {
          syncPerm();
          if (Notification.permission === "granted") { toast("Notificaciones activadas", "ok"); }
        });
      });
    }

    if (form) {
      form.addEventListener("submit", function (ev) {
        ev.preventDefault();
        var title = form.elements.title.value.trim();
        var dueLocal = form.elements.due.value;
        var due = toUtcIso(dueLocal);
        var body = form.elements.body.value.trim();
        if (!title) { return; }
        if (!due) {
          if (status) { status.textContent = "Indica una fecha y hora válidas."; }
          return;
        }
        if (status) { status.textContent = "Guardando…"; }
        api("/api/reminders", { method: "POST", body: JSON.stringify({ title: title, body: body, due_at: due }) })
          .then(function () { window.location.reload(); })
          .catch(function (err) {
            if (status) { status.textContent = "No se pudo guardar: " + err.message; }
            toast("No se pudo crear el recordatorio", "err");
          });
      });
    }

    if (list) {
      list.addEventListener("click", function (ev) {
        var toggle = ev.target.closest("[data-reminder-toggle]");
        var del = ev.target.closest("[data-reminder-delete]");
        if (toggle) {
          var id = toggle.getAttribute("data-reminder-toggle");
          var row = toggle.closest("[data-reminder-row]");
          var done = row ? row.getAttribute("data-done") === "1" : false;
          api("/api/reminders/" + id, { method: "POST", body: JSON.stringify({ done: !done }) })
            .then(function () { window.location.reload(); })
            .catch(function () { toast("No se pudo actualizar", "err"); });
        } else if (del) {
          if (!window.confirm("¿Eliminar este recordatorio?")) { return; }
          var did = del.getAttribute("data-reminder-delete");
          api("/api/reminders/" + did, { method: "DELETE" })
            .then(function () { window.location.reload(); })
            .catch(function () { toast("No se pudo eliminar", "err"); });
        }
      });
    }
  }

  function boot() {
    paintTimes(document);
    initPage();
    poll();
    setInterval(poll, 30000);
    document.addEventListener("visibilitychange", function () { if (!document.hidden) { poll(); } });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", boot);
  } else {
    boot();
  }
})();
