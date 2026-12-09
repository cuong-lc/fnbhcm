/* 🎯 Popup "Mục tiêu Rành sản phẩm hôm nay" — chỉ trang chủ, mọi cấp (c0–c4) chưa đủ 77 ô.
   Không lưu gì thêm: mỗi lần mở trang đọc sp_quiz_log của chính mình rồi tự tính
   (điện thoại hay máy tính đều ra cùng số). localStorage chỉ dùng cho cờ "đã chúc mừng 77 ô".
   Luật: mục tiêu 5 ô MỚI/ngày (ôn lại ô đã đạt không tính); nếu số ô còn lại chia số ngày
   tới hạn (DEADLINE) > 5 thì mục tiêu tăng lên cho kịp. Chủ nhật tính vào số ngày còn lại,
   nhưng nghỉ Chủ nhật không làm đứt chuỗi. */
(function () {
  var PER_DAY = 5, DEADLINE = "2026-12-31", WAIT_H = 8, LEVELS = { c0: 1, c1: 1, c2: 1, c3: 1, c4: 1 };

  function dkey(d) { return d.getFullYear() + "-" + ("0" + (d.getMonth() + 1)).slice(-2) + "-" + ("0" + d.getDate()).slice(-2); }
  function addDays(d, n) { var x = new Date(d.getFullYear(), d.getMonth(), d.getDate()); x.setDate(x.getDate() + n); return x; }
  function ddmm(d) { return ("0" + d.getDate()).slice(-2) + "/" + ("0" + (d.getMonth() + 1)).slice(-2); }
  function hhmm(d) { return ("0" + d.getHours()).slice(-2) + ":" + ("0" + d.getMinutes()).slice(-2); }
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }

  // Danh sách 77 ô lấy từ framework-data.js (bản sao nhẹ của sp-data.js)
  function items() {
    var out = [], c1 = (window.CLF && CLF.CHECKLISTS && CLF.CHECKLISTS.c1) || [];
    c1.forEach(function (p) { if (p.quiz) p.categories.forEach(function (c) { c.items.forEach(function (it) { out.push({ k: it.k, n: it.n, g: c.cat }); }); }); });
    return out;
  }

  /* Tính toàn bộ số liệu. Hàm thuần, không gọi mạng: demo dùng lại được.
     inp = { items, done: {k:true} (từ progress), log: [{item_key, passed, created_at}], now: Date } */
  function compute(inp) {
    var now = inp.now || new Date(), today = dkey(now), list = inp.items, total = list.length;
    var first = {}, last = {};
    (inp.log || []).forEach(function (r) {
      var t = new Date(r.created_at);
      if (r.passed && (!first[r.item_key] || t < first[r.item_key])) first[r.item_key] = t;
      if (!last[r.item_key] || t > last[r.item_key].t) last[r.item_key] = { t: t, ok: r.passed };
    });
    var isDone = function (k) { return !!(first[k] || (inp.done && inp.done[k])); };
    var doneN = list.filter(function (it) { return isDone(it.k); }).length;
    var perDay = {}; Object.keys(first).forEach(function (k) { var d = dkey(first[k]); perDay[d] = (perDay[d] || 0) + 1; });
    var todayN = perDay[today] || 0, left = total - doneN;

    // Mục tiêu hôm nay: chốt theo số ô còn lại lúc đầu ngày để không nhảy giữa chừng
    var dl = new Date(DEADLINE + "T00:00:00"), daysLeft = Math.round((dl - new Date(today + "T00:00:00")) / 864e5) + 1;
    var startLeft = left + todayN, need = daysLeft > 0 ? Math.ceil(startLeft / daysLeft) : startLeft;
    var target = Math.min(startLeft, Math.max(PER_DAY, daysLeft > 0 ? need : PER_DAY));

    // Chuỗi: ngày đạt ≥ 5 ô mới liên tiếp; Chủ nhật không làm thì bỏ qua, không đứt
    var streak = 0, d = addDays(now, todayN >= PER_DAY ? 0 : -1);
    for (var i = 0; i < 120; i++, d = addDays(d, -1)) {
      var n = perDay[dkey(d)] || 0;
      if (n >= PER_DAY) streak++; else if (d.getDay() === 0) continue; else break;
    }

    // Ô vừa rớt còn đang chờ 8 tiếng
    var waiting = list.filter(function (it) { var l = last[it.k]; return !isDone(it.k) && l && !l.ok && now - l.t < WAIT_H * 36e5; })
      .map(function (it) { return { k: it.k, n: it.n, at: new Date(last[it.k].t.getTime() + WAIT_H * 36e5) }; });
    var waitK = {}; waiting.forEach(function (w) { waitK[w.k] = 1; });
    var next = list.filter(function (it) { return !isDone(it.k) && !waitK[it.k]; })[0] || null;

    // Giữ nhịp 5 ô/ngày từ mai thì xong ngày nào
    var rest = Math.max(0, left - Math.max(0, target - todayN)), finish = addDays(now, Math.ceil(rest / PER_DAY));

    var state = doneN >= total ? "all" : todayN >= target ? "met" : todayN > 0 ? "doing" : "start";
    return { total: total, doneN: doneN, left: left, todayN: todayN, target: target, need: need, daysLeft: daysLeft,
      behind: daysLeft > 0 && need > PER_DAY, late: daysLeft <= 0, streak: streak, waiting: waiting, next: next,
      finish: finish, deadline: dl, state: state, now: now };
  }

  // Lời cổ vũ: chọn theo ngày để mỗi ngày một câu, mở lại trong ngày vẫn giữ câu đó
  var CHEER = {
    start: ["Mỗi ô chừng 2 phút thôi. Ráng lên nào trai xinh gái đẹp ơiii", "Hôm nay chưa có ô nào nè. Làm 1 ô cho nóng máy trước đi!", "Khách hỏi gì cũng trả lời được là nhờ mấy ô này đó. Vô làm thôi!"],
    doing: ["Đang vô nhịp rồi, làm nốt cho đủ luôn nha!", "Còn chút xíu nữa thôi, đừng để dành tới mai nha.", "Ngon lành! Thêm vài ô nữa là xong phần hôm nay.", "Trai xinh gái đẹp sắp về đích rồi, ráng thêm chút nữa!"],
    behind: ["Hơi chậm nhịp rồi nè. Tăng tốc chút xíu là kịp 31/12 liền.", "Mỗi ngày thêm 1–2 ô thôi là bắt kịp cả đội."],
    met: ["Đủ mục tiêu rồi, giỏi quá trời! Còn sức thì làm thêm, xong sớm còn nghỉ Tết cho khỏe.", "Hôm nay xong phần rồi đó. Làm thêm vài ô là về đích trước cả đội.", "Ai xong 77 ô sớm là lên Chuyên gia sớm. Chạy thêm vài ô nữa hông?"],
    all: ["Đủ 77 ô rồi! Giờ khách hỏi gì cũng hổng sợ.", "Trai xinh gái đẹp đã rành sản phẩm 100%. Đi chốt đơn thôiii!"]
  };
  function cheer(m) { var a = CHEER[(m.state === "start" || m.state === "doing") && (m.behind || m.late) ? "behind" : m.state], s = 0, t = dkey(m.now); for (var i = 0; i < t.length; i++) s += t.charCodeAt(i); return a[s % a.length]; }

  function css() {
    if (document.getElementById("spd-style")) return;
    var st = document.createElement("style"); st.id = "spd-style";
    st.textContent = "@keyframes spdIn{from{opacity:0;transform:scale(.9) translateY(18px)}to{opacity:1;transform:none}}"
      + ".spd-ov{position:fixed;inset:0;z-index:9998;background:rgba(10,8,4,.6);backdrop-filter:blur(3px);display:flex;align-items:center;justify-content:center;padding:16px}"
      + ".spd{position:relative;width:min(420px,94vw);max-height:92vh;overflow:auto;border-radius:18px;background:#fff;font-family:Roboto,sans-serif;color:#17130D;box-shadow:0 20px 60px rgba(0,0,0,.45);animation:spdIn .4s cubic-bezier(.2,.9,.3,1.2)}"
      + ".spd-h{padding:18px 20px 16px;background:linear-gradient(135deg,#17130D,#3a2a10);color:#fff}"
      + ".spd-h small{display:block;color:#E7C877;font-size:12.5px;font-weight:600;letter-spacing:.3px}"
      + ".spd-h h3{margin:4px 0 0;font-size:20px;line-height:1.3;color:#fff!important}.spd-h h3 b{color:#FFE08A!important}"
      + ".spd-x{position:absolute;top:10px;right:10px;width:32px;height:32px;border-radius:50%;border:1px solid rgba(255,255,255,.4);background:rgba(0,0,0,.3);color:#fff;font-size:16px;cursor:pointer}"
      + ".spd-b{padding:16px 20px 18px}"
      + ".spd-dots{display:flex;gap:6px;flex-wrap:wrap;margin:2px 0 4px}.spd-dots i{width:26px;height:26px;border-radius:50%;border:2px solid #D9CDB3;display:flex;align-items:center;justify-content:center;font:700 13px Roboto,sans-serif;font-style:normal;color:#B8A988}"
      + ".spd-dots i.on{background:#12894a;border-color:#12894a;color:#fff}.spd-dots i.ex{background:#FFE08A;border-color:#D4A94C;color:#17130D}"
      + ".spd-row{display:flex;justify-content:space-between;font-size:13.5px;margin-top:12px}.spd-row b{font-size:14px}"
      + ".spd-tr{height:10px;border-radius:10px;background:#EFE6D2;overflow:hidden;margin-top:6px}.spd-tr i{display:block;height:100%;background:linear-gradient(90deg,#12894a,#3fbf6f);border-radius:10px}"
      + ".spd-tags{display:flex;gap:8px;flex-wrap:wrap;margin-top:12px}.spd-tags span{font-size:12.5px;padding:5px 9px;border-radius:20px;background:#FBF3E2;border:1px solid #F0D48A}"
      + ".spd-tags .ok{background:#EAF7EE;border-color:#bfe3cb;color:#0a7a3a}.spd-tags .warn{background:#FDECEC;border-color:#f3c2c2;color:#b00020}"
      + ".spd-q{margin:14px 0 0;padding:12px 14px;border-radius:12px;background:#FBF3E2;border-left:4px solid #D4A94C;font-size:14.5px;line-height:1.45}"
      + ".spd-w{margin-top:10px;font-size:13px;color:#6B6150}"
      + ".spd-nx{margin-top:14px;font-size:13px;color:#6B6150}.spd-nx b{display:block;color:#17130D;font-size:15px;margin-top:2px}"
      + ".spd-f{display:flex;gap:10px;justify-content:flex-end;margin-top:16px}"
      + ".spd-f button,.spd-f a{border:0;border-radius:10px;padding:11px 16px;font:800 14px Roboto,sans-serif;cursor:pointer;text-decoration:none}"
      + ".spd-later{background:#EFE6D2;color:#17130D}.spd-go{background:linear-gradient(135deg,#FFE08A,#D4A94C);color:#17130D}";
    document.head.appendChild(st);
  }

  function html(m) {
    var dots = "", nDots = Math.max(m.target, m.todayN);
    for (var i = 0; i < nDots; i++) dots += '<i class="' + (i < m.todayN ? (i < m.target ? "on" : "ex") : "") + '">' + (i < m.todayN ? "✓" : i + 1) + "</i>";
    var pct = Math.round(m.doneN * 100 / m.total);
    var head, tags = [], extra = "";
    if (m.state === "all") head = "🏆 Xong <b>77/77 ô</b> Rành sản phẩm!";
    else if (m.state === "met") head = "🎉 Đủ <b>" + m.target + " ô</b> hôm nay rồi!";
    else head = "🎯 Hôm nay: đạt <b>" + m.target + " ô</b> sản phẩm";

    if (m.state !== "all") {
      if (m.late) tags.push('<span class="warn">⚠️ Đã qua hạn 31/12, còn ' + m.left + " ô</span>");
      else if (m.behind) tags.push('<span class="warn">⚠️ Phải ' + m.need + " ô/ngày mới kịp 31/12</span>");
      else tags.push('<span class="ok">✅ Đang kịp hạn 31/12</span>');
      tags.push("<span>📅 Còn " + Math.max(0, m.daysLeft) + " ngày</span>");
    }
    if (m.streak > 0) tags.push("<span>🔥 Chuỗi " + m.streak + " ngày</span>");
    if (m.todayN > 0) tags.push("<span>⭐ +" + m.todayN + " điểm hôm nay</span>");

    if (m.state === "met") {
      var early = Math.round((m.deadline - m.finish) / 864e5);
      extra = '<div class="spd-q" style="background:#EAF7EE;border-left-color:#12894a">🚀 Còn <b>' + m.left + " ô</b>. Giữ 5 ô/ngày là xong ngày <b>" + ddmm(m.finish) + "</b>"
        + (early > 0 ? ", sớm " + early + " ngày so với hạn" : "") + ". Làm thêm " + Math.min(5, m.left) + " ô bây giờ là về đích sớm thêm 1 ngày.</div>";
    }
    var wait = m.waiting.length ? '<div class="spd-w">⏳ ' + m.waiting.slice(0, 2).map(function (w) { return esc(w.n) + " mở lại lúc " + hhmm(w.at); }).join(" · ")
      + (m.waiting.length > 2 ? " và " + (m.waiting.length - 2) + " ô khác" : "") + ". Rớt chút xíu thôi, không sao hết. Làm ô khác trước, tý quay lại gỡ nha.</div>" : "";
    var nx = m.next ? '<div class="spd-nx">👉 Ô gợi ý tiếp' + (m.next.g ? " · " + esc(m.next.g) : "") + "<b>" + esc(m.next.n) + "</b></div>" : "";
    var go = m.state === "all" ? "" : m.next ? '<a class="spd-go" href="san-pham.html?o=' + encodeURIComponent(m.next.k) + '">' + (m.state === "met" ? "Làm thêm →" : "Làm ngay →") + "</a>" : "";

    return '<div class="spd" role="dialog" aria-label="Mục tiêu Rành sản phẩm hôm nay"><button class="spd-x" aria-label="Đóng">✕</button>'
      + '<div class="spd-h"><small>🎓 RÀNH SẢN PHẨM · ' + ddmm(m.now) + "</small><h3>" + head + "</h3></div>"
      + '<div class="spd-b">' + (m.state === "all" ? "" : '<div class="spd-row" style="margin-top:0"><span>Hôm nay</span><b>' + m.todayN + "/" + m.target + " ô</b></div><div class=\"spd-dots\">" + dots + "</div>")
      + '<div class="spd-row"><span>Tổng tiến độ</span><b>' + m.doneN + "/" + m.total + " ô · " + pct + "%</b></div>"
      + '<div class="spd-tr"><i style="width:' + pct + '%"></i></div>'
      + '<div class="spd-tags">' + tags.join("") + "</div>"
      + '<div class="spd-q">💬 ' + esc(cheer(m)) + "</div>" + extra + wait + nx
      + '<div class="spd-f"><button class="spd-later">' + (m.state === "all" ? "Cảm ơn" : "Để sau") + "</button>" + go + "</div></div></div>";
  }

  function show(m) {
    css();
    var old = document.querySelector(".spd-ov"); if (old) old.remove();
    var ov = document.createElement("div"); ov.className = "spd-ov"; ov.innerHTML = html(m);
    document.body.appendChild(ov);
    var close = function () { ov.remove(); document.removeEventListener("keydown", k); };
    var k = function (e) { if (e.key === "Escape") close(); };
    ov.querySelector(".spd-x").onclick = close; ov.querySelector(".spd-later").onclick = close;
    ov.addEventListener("click", function (e) { if (e.target === ov) close(); });
    document.addEventListener("keydown", k);
  }

  // Chạy thật trên trang chủ
  function init() {
    if (!window.SB || !window.CLF_READY || window._spdStarted) return; window._spdStarted = 1;
    var lv = (window.CLF_PROFILE || {}).level, email = String((window.CLF_USER || {}).email || "").toLowerCase();
    if (!LEVELS[lv] || !email) return;
    var list = items(); if (!list.length) return;
    var pg = window.CLF_PROGRESS || {}, done = {};
    list.forEach(function (it) { if (pg["clf_c1_ck_sp_" + it.k]) done[it.k] = true; });
    SB.from("sp_quiz_log").select("item_key,passed,created_at").eq("email", email).order("created_at").limit(5000).then(function (r) {
      if (r.error) return;
      var m = compute({ items: list, done: done, log: r.data || [] });
      if (m.state === "all") { try { if (localStorage.getItem("spd_all_" + email)) return; localStorage.setItem("spd_all_" + email, "1"); } catch (e) {} }
      // Popup sự kiện đang mở thì chờ nó đóng rồi mới hiện
      var tries = 0, wait = function () { if (document.querySelector(".hp-ov") && tries++ < 600) setTimeout(wait, 500); else show(m); };
      setTimeout(wait, 1600);
    });
  }

  window.spDaily = { compute: compute, show: show, items: items, PER_DAY: PER_DAY, DEADLINE: DEADLINE };
  if (window.SB !== undefined || document.querySelector('script[src*="auth.js"]')) {
    if (window.CLF_READY) init(); else document.addEventListener("clf-ready", init, { once: true });
  }
})();
