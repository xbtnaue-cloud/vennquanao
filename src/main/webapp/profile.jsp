<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*, util.DBConnection" %>
<%
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");
    Integer customerID = (Integer) session.getAttribute("customerID");
    if (customerID == null) { response.sendRedirect("login.jsp"); return; }

    String hoTen = "", email = "", phone = "", diaChi = "", ngaySinh = "", gioiTinh = "", avatar = "";
    try (Connection conn = DBConnection.getConnection()) {
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM khachhang WHERE id = ?");
        ps.setInt(1, customerID);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            hoTen    = rs.getString("hoten")     != null ? rs.getString("hoten")     : "";
            email    = rs.getString("email")     != null ? rs.getString("email")     : "";
            phone    = rs.getString("dienthoai") != null ? rs.getString("dienthoai") : "";
            diaChi   = rs.getString("diachi")    != null ? rs.getString("diachi")    : "";
            ngaySinh = rs.getString("ngaysinh")  != null ? rs.getString("ngaysinh")  : "";
            gioiTinh = rs.getString("gioitinh")  != null ? rs.getString("gioitinh")  : "";
            avatar   = rs.getString("avatar")    != null ? rs.getString("avatar")    : "";
        }
    } catch(Exception e){ e.printStackTrace(); }

    String initials = hoTen.trim().isEmpty() ? "U" :
        hoTen.trim().substring(0,1).toUpperCase() +
        (hoTen.trim().contains(" ") ?
            hoTen.trim().substring(hoTen.trim().lastIndexOf(" ")+1,
            hoTen.trim().lastIndexOf(" ")+2).toUpperCase() : "");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Hồ sơ - VENNSHOP</title>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<style>
/* ════════════════════════════════════════════
   Apple Liquid Glass — Light frosted aesthetic
════════════════════════════════════════════ */
:root {
    --ease: cubic-bezier(.22,1,.36,1);

    /* Glass surface — dark */
    --glass:        rgba(255,255,255,0.06);
    --glass-thick:  rgba(255,255,255,0.10);
    --glass-thin:   rgba(255,255,255,0.03);
    --glass-border: rgba(255,255,255,0.14);
    --glass-shadow: rgba(0,0,0,0.45);
    --glass-inner:  rgba(255,255,255,0.08);

    /* Text on dark glass */
    --t1: rgba(255,255,255,0.92);
    --t2: rgba(255,255,255,0.45);
    --t3: rgba(255,255,255,0.22);

    /* Accents */
    --blue:   #3d9bff;
    --blue-l: rgba(61,155,255,0.14);
    --green:  #30d158;
    --red:    #ff453a;
    --orange: #ff9f0a;
    --cyan:   #32ade6;
}

*, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
html { scrollbar-width:thin; scrollbar-color:rgba(0,0,0,.15) transparent; }
::-webkit-scrollbar { width:5px; }
::-webkit-scrollbar-thumb { background:rgba(0,0,0,.15); border-radius:5px; }

body {
    min-height: 100vh;
    font-family: -apple-system, 'SF Pro Display', 'Segoe UI', sans-serif;
    color: var(--t1);
    display: flex;
    justify-content: center;
    align-items: flex-start;
    padding: 48px 20px 80px;

    /* Apple-style gradient backdrop — dark mode */
    background:
        radial-gradient(ellipse 120% 80% at 15% 0%,   rgba(0,80,120,.35) 0%, transparent 55%),
        radial-gradient(ellipse 80%  70% at 90% 10%,  rgba(60,30,120,.25) 0%, transparent 50%),
        radial-gradient(ellipse 100% 60% at 50% 100%, rgba(0,60,100,.3) 0%, transparent 55%),
        linear-gradient(160deg, #0a1628 0%, #111228 40%, #0d1e2e 100%);
}

/* ── BACK BUTTON ── */
.btn-back {
    position: fixed; top: 50px; left: 190px; z-index: 100;
    width: 45px; height: 45px; border-radius: 50%;
    background: var(--glass);
    border: 1px solid var(--glass-border);
    backdrop-filter: blur(20px) saturate(180%);
    -webkit-backdrop-filter: blur(20px) saturate(180%);
    box-shadow: 0 2px 12px var(--glass-shadow), inset 0 1px 0 rgba(255,255,255,.9);
    display: flex; align-items: center; justify-content: center;
    color: var(--blue); text-decoration: none; font-size: 14px;
    transition: all .25s var(--ease);
}
.btn-back:hover {
    background: var(--glass-thick);
    transform: scale(1.08);
    box-shadow: 0 4px 20px rgba(0,113,227,.2), inset 0 1px 0 rgba(255,255,255,.95);
}

/* ── TOAST ── */
#toast {
    position: fixed; top: 16px; right: 16px; z-index: 9999;
    display: flex; flex-direction: column; align-items: flex-end; gap: 8px;
    pointer-events: none;
}
.tk {
    display: inline-flex; align-items: center; gap: 9px;
    padding: 11px 18px 11px 14px; border-radius: 100px;
    font-size: 13.5px; font-weight: 600; color: var(--t1);
    background: var(--glass-thick);
    border: 1px solid var(--glass-border);
    backdrop-filter: blur(32px) saturate(200%);
    -webkit-backdrop-filter: blur(32px) saturate(200%);
    box-shadow: 0 4px 24px var(--glass-shadow), inset 0 1px 0 rgba(255,255,255,.95), 0 1px 0 rgba(255,255,255,.6);
    pointer-events: all; cursor: pointer;
    transform: translateY(-12px) scale(.94); opacity: 0;
    transition: transform .38s var(--ease), opacity .32s ease;
}
.tk.in  { transform: translateY(0) scale(1); opacity: 1; }
.tk.out { transform: translateY(-10px) scale(.94); opacity: 0;
          transition: transform .24s ease-in, opacity .2s ease-in; }
.tdot { width: 8px; height: 8px; border-radius: 50%; flex-shrink: 0; }
.tk-s .tdot { background: var(--green);  box-shadow: 0 0 6px rgba(40,205,65,.7); }
.tk-e .tdot { background: var(--red);    box-shadow: 0 0 6px rgba(255,59,48,.7); }
.tk-i .tdot { background: var(--blue);   box-shadow: 0 0 6px rgba(0,113,227,.7); }

/* ── PAGE WRAPPER ── */
.page { max-width: 800px; width: 100%; }

/* ═══════════════════════════════════════
   GLASS SURFACE MIXIN — reused everywhere
═══════════════════════════════════════ */
.glass {
    background: var(--glass);
    border: 1px solid var(--glass-border);
    backdrop-filter: blur(40px) saturate(180%);
    -webkit-backdrop-filter: blur(40px) saturate(180%);
    box-shadow:
        0 8px 32px var(--glass-shadow),
        0 1px 0   rgba(255,255,255,.12) inset,
        0 -1px 0  rgba(0,0,0,.15) inset;
    border-radius: 24px;
}
.glass-thick {
    background: var(--glass-thick);
    border: 1px solid var(--glass-border);
    backdrop-filter: blur(48px) saturate(200%);
    -webkit-backdrop-filter: blur(48px) saturate(200%);
    box-shadow:
        0 12px 40px var(--glass-shadow),
        0 1px 0 rgba(255,255,255,.14) inset,
        0 -1px 0 rgba(0,0,0,.2) inset;
}

/* ── HERO ── */
.hero {
    padding: 32px 36px 28px;
    border-radius: 28px;
    margin-bottom: 16px;
    position: relative; overflow: hidden;

    background: rgba(255,255,255,.07);
    border: 1px solid rgba(255,255,255,.14);
    backdrop-filter: blur(48px) saturate(200%);
    -webkit-backdrop-filter: blur(48px) saturate(200%);
    box-shadow:
        0 16px 48px rgba(0,0,0,.5),
        0 1px 0 rgba(255,255,255,.14) inset,
        0 -1px 0 rgba(0,0,0,.2) inset;
}
/* specular highlight arc at top */
.hero::before {
    content: '';
    position: absolute; top: 0; left: 10%; right: 10%; height: 1px;
    background: linear-gradient(90deg, transparent, rgba(255,255,255,.18) 40%, rgba(255,255,255,.18) 60%, transparent);
}
/* subtle inner glow */
.hero::after {
    content: '';
    position: absolute; top: -60px; right: -60px;
    width: 200px; height: 200px; border-radius: 50%;
    background: radial-gradient(circle, rgba(255,255,255,.35) 0%, transparent 70%);
    pointer-events: none;
}

.hero-inner { display: flex; align-items: center; gap: 26px; flex-wrap: wrap; position: relative; z-index: 1; }

/* avatar */
.avatar-wrap { position: relative; flex-shrink: 0; }
.avatar-circle {
    width: 88px; height: 88px; border-radius: 50%;
    background: linear-gradient(135deg, rgba(61,155,255,.25), rgba(30,80,160,.35));
    border: 1px solid rgba(255,255,255,.18);
    box-shadow: 0 4px 20px rgba(0,0,0,.4), inset 0 1px 0 rgba(255,255,255,.15);
    display: flex; align-items: center; justify-content: center;
    font-size: 28px; font-weight: 800; color: var(--blue);
    letter-spacing: -1px; overflow: hidden;
}
.avatar-circle img { width: 100%; height: 100%; object-fit: cover; }
.avatar-upload-btn {
    position: absolute; bottom: 0; right: 0;
    width: 28px; height: 28px; border-radius: 50%;
    background: var(--blue); border: 2px solid #fff;
    display: flex; align-items: center; justify-content: center;
    color: #fff; font-size: 10px; cursor: pointer;
    box-shadow: 0 2px 8px rgba(0,113,227,.35);
    transition: all .22s var(--ease);
}
.avatar-upload-btn:hover { background: #005cc5; transform: scale(1.12); }
#avatar-input { display: none; }

.hero-info { flex: 1; min-width: 180px; }
.hero-name { font-size: 24px; font-weight: 700; letter-spacing: -.4px; color: var(--t1); margin-bottom: 3px; }
.hero-email { font-size: 13px; color: var(--t2); margin-bottom: 14px; }
.badge-row { display: flex; gap: 8px; flex-wrap: wrap; }
.badge {
    display: inline-flex; align-items: center; gap: 5px;
    padding: 4px 12px; border-radius: 100px; font-size: 11px; font-weight: 600;
    background: rgba(61,155,255,.12);
    border: 1px solid rgba(61,155,255,.25);
    box-shadow: 0 1px 4px rgba(0,0,0,.2), inset 0 1px 0 rgba(255,255,255,.08);
    color: var(--blue);
}
.badge i { font-size: 9px; }

/* ── TABS ── */
.tabs {
    display: flex; gap: 4px;
    padding: 5px;
    border-radius: 20px; margin-bottom: 16px;
    background: rgba(255,255,255,.06);
    border: 1px solid rgba(255,255,255,.12);
    backdrop-filter: blur(32px) saturate(180%);
    -webkit-backdrop-filter: blur(32px) saturate(180%);
    box-shadow: 0 4px 16px rgba(0,0,0,.3), inset 0 1px 0 rgba(255,255,255,.1);
}
.tab {
    flex: 1; padding: 10px 8px; border-radius: 15px;
    font-size: 13px; font-weight: 600; text-align: center;
    cursor: pointer; border: none; background: none;
    color: var(--t2); transition: all .25s var(--ease);
    letter-spacing: -.1px;
}
.tab.active {
    background: rgba(255,255,255,.12);
    box-shadow: 0 2px 12px rgba(0,0,0,.3), 0 1px 0 rgba(255,255,255,.15) inset;
    color: var(--blue); font-weight: 700;
    border: 1px solid rgba(255,255,255,.16);
}
.tab:hover:not(.active) { background: rgba(255,255,255,.08); color: var(--t1); }

/* ── PANELS ── */
.panel { display: none; }
.panel.active { display: block; animation: fadeUp .3s var(--ease); }
@keyframes fadeUp { from { opacity:0; transform:translateY(8px); } to { opacity:1; transform:translateY(0); } }

/* ── CARD ── */
.card {
    padding: 28px 30px;
    border-radius: 24px; margin-bottom: 14px;
    background: rgba(255,255,255,.07);
    border: 1px solid rgba(255,255,255,.13);
    backdrop-filter: blur(40px) saturate(180%);
    -webkit-backdrop-filter: blur(40px) saturate(180%);
    box-shadow: 0 8px 32px rgba(0,0,0,.4), 0 1px 0 rgba(255,255,255,.12) inset;
}
.card-title {
    font-size: 15px; font-weight: 700; color: var(--t1);
    display: flex; align-items: center; gap: 9px;
    padding-bottom: 18px; margin-bottom: 20px;
    border-bottom: 1px solid rgba(255,255,255,.08);
}
.card-title i { color: var(--blue); }

/* ── FORM ── */
.form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
.form-grid.col1 { grid-template-columns: 1fr; }
.fg { display: flex; flex-direction: column; gap: 6px; }
.fg.s2 { grid-column: span 2; }

.flabel {
    font-size: 11px; font-weight: 700; letter-spacing: .8px;
    text-transform: uppercase; color: var(--t2);
}
.finput {
    width: 100%; padding: 12px 15px;
    font-family: inherit; font-size: 14px; color: var(--t1);
    background: rgba(0,0,0,.25);
    border: 1px solid rgba(255,255,255,.1);
    border-bottom-color: rgba(255,255,255,.06);
    border-radius: 13px; outline: none;
    box-shadow: inset 0 1px 3px rgba(0,0,0,.2);
    transition: all .22s ease;
}
.finput::placeholder { color: var(--t3); }
.finput:focus {
    background: rgba(0,0,0,.3);
    border-color: var(--blue);
    box-shadow: 0 0 0 3px rgba(61,155,255,.15), inset 0 1px 3px rgba(0,0,0,.2);
}
.finput.ok  { border-color: var(--green); box-shadow: 0 0 0 2px rgba(48,209,88,.15); }
.finput.err { border-color: var(--red);   box-shadow: 0 0 0 2px rgba(255,69,58,.15); animation: shake .35s ease; }
@keyframes shake { 0%,100%{transform:translateX(0)} 25%{transform:translateX(-4px)} 75%{transform:translateX(4px)} }

/* gender pills */
.gender-row { display: flex; gap: 8px; }
.gender-opt {
    flex: 1; display: flex; align-items: center; justify-content: center; gap: 7px;
    padding: 11px 8px; border-radius: 12px; cursor: pointer;
    font-size: 13px; font-weight: 600; color: var(--t2);
    background: rgba(255,255,255,.05);
    border: 1px solid rgba(255,255,255,.1);
    box-shadow: 0 1px 4px rgba(0,0,0,.2);
    transition: all .22s var(--ease); user-select: none;
}
.gender-opt input { display: none; }
.gender-opt:hover { background: rgba(255,255,255,.1); color: var(--t1); }
.gender-opt.selected {
    background: var(--blue-l);
    border-color: rgba(61,155,255,.4);
    color: var(--blue); font-weight: 700;
    box-shadow: 0 1px 8px rgba(61,155,255,.2), inset 0 1px 0 rgba(255,255,255,.08);
}

/* ── SAVE BUTTON ── */
.btn-save {
    width: 100%; padding: 14px; margin-top: 6px;
    border-radius: 14px; border: none; cursor: pointer;
    font-family: inherit; font-size: 14px; font-weight: 700;
    letter-spacing: .2px; color: #fff;
    background: linear-gradient(180deg, #1a82ff 0%, #0071e3 100%);
    box-shadow: 0 4px 16px rgba(0,113,227,.35), inset 0 1px 0 rgba(255,255,255,.25);
    position: relative; overflow: hidden;
    transition: all .22s var(--ease);
}
.btn-save::before {
    content: ''; position: absolute; top: 0; left: -100%; width: 100%; height: 100%;
    background: linear-gradient(90deg,transparent,rgba(255,255,255,.18),transparent);
    transition: left .4s ease;
}
.btn-save:hover::before { left: 100%; }
.btn-save:hover { background: linear-gradient(180deg,#2a8fff 0%,#0077f5 100%); box-shadow: 0 6px 24px rgba(0,113,227,.4); transform: translateY(-1px); }
.btn-save:active { transform: translateY(0); box-shadow: 0 2px 8px rgba(0,113,227,.3); }
.btn-save:disabled { opacity: .55; pointer-events: none; }
.ld { display:inline-block;width:13px;height:13px;border:2px solid rgba(255,255,255,.3);border-top-color:#fff;border-radius:50%;animation:ldspin .7s linear infinite;vertical-align:middle;margin-right:7px; }
@keyframes ldspin{to{transform:rotate(360deg);}}

/* ── DIVIDER ── */
.divider { height: 1px; background: rgba(255,255,255,.08); margin: 18px 0; }

/* ── PASSWORD ── */
.pw-strength { height: 3px; border-radius: 3px; background: rgba(255,255,255,.1); overflow: hidden; margin-top: 6px; }
.pw-bar { height: 100%; width: 0%; border-radius: 3px; transition: width .3s, background .3s; }
.pw-hint { font-size: 11px; color: var(--t2); margin-top: 4px; }
.eye-wrap { position: relative; }
.eye-wrap .finput { padding-right: 42px; }
.eye-btn { position:absolute;right:13px;top:50%;transform:translateY(-50%);background:none;border:none;color:var(--t2);cursor:pointer;font-size:13px;transition:color .2s; }
.eye-btn:hover { color: var(--blue); }

/* ── ORDERS ── */
.orders-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 16px; flex-wrap: wrap; gap: 10px; }
.orders-header h2 { font-size: 17px; font-weight: 700; color: var(--t1); display:flex;align-items:center;gap:9px; }
.orders-header h2 i { color: var(--blue); }
.ofilters { display: flex; gap: 5px; flex-wrap: wrap; }
.ofilter {
    padding: 6px 14px; border-radius: 100px; font-size: 12px; font-weight: 600;
    background: rgba(255,255,255,.06); border: 1px solid rgba(255,255,255,.12);
    color: var(--t2); cursor: pointer;
    box-shadow: 0 1px 4px rgba(0,0,0,.2), inset 0 1px 0 rgba(255,255,255,.06);
    transition: all .2s var(--ease);
}
.ofilter.active, .ofilter:hover {
    background: rgba(61,155,255,.14); color: var(--blue); font-weight: 700;
    box-shadow: 0 2px 10px rgba(61,155,255,.2), inset 0 1px 0 rgba(255,255,255,.08);
    border-color: rgba(61,155,255,.3);
}

/* order card */
.ocard {
    margin-bottom: 12px; border-radius: 22px; overflow: hidden;
    background: rgba(255,255,255,.06);
    border: 1px solid rgba(255,255,255,.12);
    backdrop-filter: blur(40px) saturate(180%);
    -webkit-backdrop-filter: blur(40px) saturate(180%);
    box-shadow: 0 6px 28px rgba(0,0,0,.4), 0 1px 0 rgba(255,255,255,.1) inset;
    transition: box-shadow .25s, transform .25s var(--ease);
}
.ocard:hover { box-shadow: 0 10px 36px rgba(0,0,0,.5), 0 1px 0 rgba(255,255,255,.12) inset; transform: translateY(-1px); }

.ocard-head {
    display: flex; align-items: center; gap: 12px;
    padding: 14px 20px;
    background: rgba(255,255,255,.04);
    border-bottom: 1px solid rgba(255,255,255,.07);
    flex-wrap: wrap;
}
.ocard-id { font-size: 13px; font-weight: 800; color: var(--blue); }
.ocard-date { font-size: 11px; color: var(--t2); margin-top: 1px; }
.ocard-person { font-size: 12px; color: var(--t2); margin-left: 6px; }
.ocard-status {
    margin-left: auto; padding: 5px 13px; border-radius: 100px;
    font-size: 11px; font-weight: 700; letter-spacing: .4px; white-space: nowrap;
    box-shadow: 0 1px 4px rgba(0,0,0,.25);
}
.st-wait   { background: rgba(255,159,10,.15);  border:1px solid rgba(255,159,10,.4);  color: #ffb340; }
.st-ship   { background: rgba(50,173,230,.15);   border:1px solid rgba(50,173,230,.4);  color: #5ac8fa; }
.st-ok     { background: rgba(48,209,88,.12);    border:1px solid rgba(48,209,88,.35);  color: #30d158; }
.st-cancel { background: rgba(255,69,58,.1);     border:1px solid rgba(255,69,58,.3);   color: #ff6961; }

/* products inside order */
.ocard-items { padding: 12px 16px; display: flex; flex-direction: column; gap: 8px; }

.oprod {
    display: flex; align-items: center; gap: 13px;
    padding: 10px 12px; border-radius: 14px;
    background: rgba(255,255,255,.05);
    border: 1px solid rgba(255,255,255,.09);
    box-shadow: 0 1px 4px rgba(0,0,0,.2);
    transition: background .2s;
}
.oprod:hover { background: rgba(255,255,255,.09); }

.oprod-img {
    width: 50px; height: 62px; border-radius: 10px; flex-shrink: 0;
    background-color: rgba(255,255,255,.06);
    background-size: cover; background-position: center;
    border: 1px solid rgba(255,255,255,.1);
    box-shadow: 0 1px 6px rgba(0,0,0,.3);
    display: flex; align-items: center; justify-content: center;
}
.oprod-img i { font-size: 16px; color: rgba(255,255,255,.2); }
.oprod-info { flex: 1; min-width: 0; }
.oprod-name { font-size: 14px; font-weight: 600; color: var(--t1); white-space:nowrap;overflow:hidden;text-overflow:ellipsis; margin-bottom: 4px; }
.oprod-meta { display: flex; gap: 5px; flex-wrap: wrap; }
.oprod-tag { font-size: 11px; padding: 2px 9px; border-radius: 6px; font-weight: 500; color: var(--t2); background: rgba(255,255,255,.08); border: 1px solid rgba(255,255,255,.1); }
.oprod-right { text-align: right; flex-shrink: 0; }
.oprod-qty { font-size: 11px; color: var(--t2); margin-bottom: 3px; }
.oprod-price { font-size: 14px; font-weight: 700; color: var(--blue); }

.ocard-foot {
    display: flex; align-items: center; justify-content: space-between;
    padding: 12px 20px;
    background: rgba(0,0,0,.15);
    border-top: 1px solid rgba(255,255,255,.07);
    gap: 12px; flex-wrap: wrap;
}
.ocard-addr { font-size: 12px; color: var(--t2); flex: 1; white-space:nowrap;overflow:hidden;text-overflow:ellipsis; display:flex;align-items:center;gap:5px; }
.ocard-addr i { opacity: .4; flex-shrink:0; }
.ocard-total-wrap { text-align: right; flex-shrink: 0; }
.ocard-total-lbl { font-size: 10px; color: var(--t3); text-transform: uppercase; letter-spacing: .5px; }
.ocard-total { font-size: 16px; font-weight: 800; color: var(--t1); }

/* empty orders */
.order-empty { text-align: center; padding: 60px 20px; }
.order-empty i { font-size: 44px; color: rgba(255,255,255,.12); display:block;margin-bottom:16px; }
.order-empty p { font-size: 15px; color: var(--t2); margin-bottom:16px; }
.order-empty a {
    color: var(--blue); text-decoration: none; font-weight: 600; font-size: 14px;
    padding: 9px 22px; border-radius: 100px;
    background: rgba(61,155,255,.12); border: 1px solid rgba(61,155,255,.25);
    display: inline-block; transition: all .22s;
}
.order-empty a:hover { background: rgba(61,155,255,.22); }

/* ── DANGER CARD ── */
.card-danger { border-color: rgba(255,69,58,.25); background: rgba(255,69,58,.06); }
.card-danger .card-title { color: var(--red); }
.card-danger .card-title i { color: var(--red); }
.btn-danger {
    padding: 11px 22px; border-radius: 12px; cursor: pointer;
    font-family: inherit; font-size: 13px; font-weight: 600;
    background: rgba(255,69,58,.1); border: 1px solid rgba(255,69,58,.28); color: var(--red);
    box-shadow: 0 1px 4px rgba(255,69,58,.15); transition: all .22s;
}
.btn-danger:hover { background: var(--red); color: #fff; box-shadow: 0 4px 16px rgba(255,69,58,.35); }
.btn-logout {
    padding: 11px 22px; border-radius: 12px; cursor: pointer; text-decoration: none;
    font-family: inherit; font-size: 13px; font-weight: 600; display: inline-flex; align-items: center; gap: 7px;
    background: rgba(255,255,255,.08); border: 1px solid rgba(255,255,255,.14); color: var(--t1);
    box-shadow: 0 1px 6px rgba(0,0,0,.2), inset 0 1px 0 rgba(255,255,255,.08); transition: all .22s;
}
.btn-logout:hover { background: rgba(255,255,255,.14); box-shadow: 0 4px 16px rgba(0,0,0,.3); }

/* no-filter result */
#no-filter-result { text-align:center;padding:50px 20px;color:var(--t2); }
#no-filter-result i { font-size:30px;opacity:.18;display:block;margin-bottom:12px; }

/* ── RESPONSIVE ── */
@media(max-width:600px){
    body { padding: 14px 12px 60px; }
    .hero { padding: 24px 20px 22px; }
    .hero-inner { flex-direction: column; align-items: flex-start; gap: 16px; }
    .form-grid { grid-template-columns: 1fr; }
    .fg.s2 { grid-column: span 1; }
    .card { padding: 20px; }
    .tabs { gap: 3px; }
    .tab { font-size: 12px; padding: 9px 4px; }
}
</style>
</head>
<body>

<a href="index.jsp" class="btn-back"><i class="fas fa-chevron-left"></i></a>
<div id="toast"></div>

<div class="page">

    <!-- ═══ HERO ═══ -->
    <div class="hero">
        <div class="hero-inner">
            <div class="avatar-wrap">
                <div class="avatar-circle">
                    <% if (!avatar.isEmpty()) { %>
                        <img src="avatars/<%= avatar %>" alt="avatar"
                             onerror="this.parentNode.innerHTML='<%= initials %>';">
                    <% } else { %>
                        <%= initials %>
                    <% } %>
                </div>
                <label class="avatar-upload-btn" title="Đổi ảnh">
                    <i class="fas fa-camera"></i>
                    <input type="file" id="avatar-input" accept="image/*" onchange="uploadAvatar(this)">
                </label>
            </div>

            <div class="hero-info">
                <div class="hero-name" id="hero-name"><%= hoTen.isEmpty() ? "Người dùng" : hoTen %></div>
                <div class="hero-email"><%= email.isEmpty() ? "Chưa có email" : email %></div>
                <div class="badge-row">
                    <span class="badge"><i class="fas fa-user-check"></i>Thành viên</span>
                    <% if(!email.isEmpty()){ %><span class="badge"><i class="fas fa-shield-alt"></i>Đã xác minh</span><% } %>
                    <% if(!ngaySinh.isEmpty()){ %><span class="badge"><i class="fas fa-birthday-cake"></i><%= ngaySinh %></span><% } %>
                </div>
            </div>
        </div>
    </div>

    <!-- ═══ TABS ═══ -->
    <div class="tabs">
        <button class="tab active" onclick="switchTab('info',this)">
            <i class="fas fa-user" style="margin-right:5px;font-size:11px;"></i>Thông tin
        </button>
        <button class="tab" onclick="switchTab('security',this)">
            <i class="fas fa-lock" style="margin-right:5px;font-size:11px;"></i>Bảo mật
        </button>
        <button class="tab" onclick="switchTab('orders',this)">
            <i class="fas fa-box" style="margin-right:5px;font-size:11px;"></i>Đơn hàng
        </button>
        <button class="tab" onclick="switchTab('account',this)">
            <i class="fas fa-cog" style="margin-right:5px;font-size:11px;"></i>Tài khoản
        </button>
    </div>

    <!-- ═══ PANEL: THÔNG TIN ═══ -->
    <div id="panel-info" class="panel active">
        <div class="card">
            <div class="card-title"><i class="fas fa-id-card"></i>Thông tin cá nhân</div>
            <form id="form-info" action="UpdateProfileServlet" method="POST" onsubmit="return submitInfo(event)">
                <div class="form-grid">
                    <div class="fg s2">
                        <label class="flabel">Họ và tên</label>
                        <input type="text" name="hoten" id="hoten" class="finput"
                               placeholder="Nguyễn Văn A" value="<%= hoTen %>" oninput="chk(this,2)">
                    </div>
                    <div class="fg">
                        <label class="flabel">Email</label>
                        <input type="email" name="email" id="email" class="finput"
                               placeholder="email@example.com" value="<%= email %>" oninput="chkEmail(this)">
                    </div>
                    <div class="fg">
                        <label class="flabel">Số điện thoại</label>
                        <input type="text" name="dienthoai" id="dienthoai" class="finput"
                               placeholder="0901234567" value="<%= phone %>" maxlength="11" oninput="chkPhone(this)">
                    </div>
                    <div class="fg">
                        <label class="flabel">Ngày sinh</label>
                        <input type="date" name="ngaysinh" class="finput" value="<%= ngaySinh %>">
                    </div>
                    <div class="fg">
                        <label class="flabel">Giới tính</label>
                        <div class="gender-row">
                            <label class="gender-opt <%= gioiTinh.equals("Nam")?"selected":"" %>" onclick="selGender(this)">
                                <input type="radio" name="gioitinh" value="Nam" <%= gioiTinh.equals("Nam")?"checked":"" %>>
                                <i class="fas fa-mars"></i>Nam
                            </label>
                            <label class="gender-opt <%= gioiTinh.equals("Nu")?"selected":"" %>" onclick="selGender(this)">
                                <input type="radio" name="gioitinh" value="Nu" <%= gioiTinh.equals("Nu")?"checked":"" %>>
                                <i class="fas fa-venus"></i>Nữ
                            </label>
                            <label class="gender-opt <%= gioiTinh.equals("Khac")?"selected":"" %>" onclick="selGender(this)">
                                <input type="radio" name="gioitinh" value="Khac" <%= gioiTinh.equals("Khac")?"checked":"" %>>
                                <i class="fas fa-genderless"></i>Khác
                            </label>
                        </div>
                    </div>
                    <div class="fg s2">
                        <label class="flabel">Địa chỉ</label>
                        <input type="text" name="diachi" class="finput"
                               placeholder="Số nhà, đường, phường, quận, tỉnh/thành" value="<%= diaChi %>">
                    </div>
                </div>
                <div class="divider"></div>
                <button type="submit" class="btn-save" id="btn-save-info">
                    <i class="fas fa-check" style="margin-right:7px;"></i>Lưu thay đổi
                </button>
            </form>
        </div>
    </div>

    <!-- ═══ PANEL: BẢO MẬT ═══ -->
    <div id="panel-security" class="panel">
        <div class="card">
            <div class="card-title"><i class="fas fa-key"></i>Đổi mật khẩu</div>
            <form id="form-pw" onsubmit="return submitPw(event)">
                <div class="form-grid col1">
                    <div class="fg">
                        <label class="flabel">Mật khẩu hiện tại</label>
                        <div class="eye-wrap">
                            <input type="password" id="pw-old" class="finput" placeholder="••••••••">
                            <button type="button" class="eye-btn" onclick="toggleEye('pw-old',this)"><i class="fas fa-eye"></i></button>
                        </div>
                    </div>
                    <div class="fg">
                        <label class="flabel">Mật khẩu mới</label>
                        <div class="eye-wrap">
                            <input type="password" id="pw-new" class="finput" placeholder="••••••••" oninput="checkStrength(this.value)">
                            <button type="button" class="eye-btn" onclick="toggleEye('pw-new',this)"><i class="fas fa-eye"></i></button>
                        </div>
                        <div class="pw-strength"><div class="pw-bar" id="pw-bar"></div></div>
                        <div class="pw-hint" id="pw-hint">Tối thiểu 8 ký tự, có số và chữ hoa</div>
                    </div>
                    <div class="fg">
                        <label class="flabel">Xác nhận mật khẩu mới</label>
                        <div class="eye-wrap">
                            <input type="password" id="pw-confirm" class="finput" placeholder="••••••••" oninput="chkConfirm(this)">
                            <button type="button" class="eye-btn" onclick="toggleEye('pw-confirm',this)"><i class="fas fa-eye"></i></button>
                        </div>
                    </div>
                </div>
                <div class="divider"></div>
                <button type="submit" class="btn-save" id="btn-save-pw">
                    <i class="fas fa-lock" style="margin-right:7px;"></i>Cập nhật mật khẩu
                </button>
            </form>
        </div>
    </div>

    <!-- ═══ PANEL: ĐƠN HÀNG ═══ -->
    <div id="panel-orders" class="panel">
        <div class="orders-header">
            <h2><i class="fas fa-box-open"></i>Đơn hàng của tôi</h2>
            <div class="ofilters">
                <span class="ofilter active" onclick="filterOrders('all',this)">Tất cả</span>
                <span class="ofilter" onclick="filterOrders('wait',this)">Chờ duyệt</span>
                <span class="ofilter" onclick="filterOrders('ship',this)">Đang giao</span>
                <span class="ofilter" onclick="filterOrders('ok',this)">Đã giao</span>
                <span class="ofilter" onclick="filterOrders('cancel',this)">Đã hủy</span>
            </div>
        </div>

        <%
        boolean hasOrders = false;
        try (Connection connO = DBConnection.getConnection()) {
            PreparedStatement psO = connO.prepareStatement(
                "SELECT d.id, d.tongtien, d.trangthai, d.ngaydat, d.hoten, d.sdt, d.diachi " +
                "FROM donhang d WHERE d.khachhang_id = ? ORDER BY d.ngaydat DESC LIMIT 30");
            psO.setInt(1, customerID);
            ResultSet rsO = psO.executeQuery();

            while(rsO.next()) {
                hasOrders = true;
                int    orderId   = rsO.getInt("id");
                String ttRaw     = rsO.getString("trangthai") != null ? rsO.getString("trangthai") : "choduyet";
                String diaChiG   = rsO.getString("diachi")   != null ? rsO.getString("diachi")   : "";
                String hoTenG    = rsO.getString("hoten")    != null ? rsO.getString("hoten")    : "";
                String sdtG      = rsO.getString("sdt")      != null ? rsO.getString("sdt")      : "";
                String ngayDatO  = rsO.getString("ngaydat")  != null ? rsO.getString("ngaydat")  : "—";
                double tongTienO = rsO.getDouble("tongtien");

                String trangThai, stClass, filterAttr, iconStatus;
                switch(ttRaw) {
                    case "dangiao":
                        trangThai="Đang giao"; stClass="st-ship";   filterAttr="ship";   iconStatus="fa-truck";        break;
                    case "dagiao":
                        trangThai="Đã giao";   stClass="st-ok";     filterAttr="ok";     iconStatus="fa-check-circle"; break;
                    case "huy":
                        trangThai="Đã hủy";    stClass="st-cancel"; filterAttr="cancel"; iconStatus="fa-times-circle"; break;
                    default:
                        trangThai="Chờ duyệt"; stClass="st-wait";   filterAttr="wait";   iconStatus="fa-clock";        break;
                }
        %>
        <div class="ocard" data-filter="<%= filterAttr %>">
            <div class="ocard-head">
                <div>
                    <div class="ocard-date">
                        <i class="fas fa-calendar-alt" style="margin-right:3px;opacity:.4;"></i><%= ngayDatO %>
                        <% if(!hoTenG.isEmpty()){ %><span class="ocard-person">· <%= hoTenG %><% if(!sdtG.isEmpty()){ %> (<%= sdtG %>)<% } %></span><% } %>
                    </div>
                </div>
                <span class="ocard-status <%= stClass %>">
                    <i class="fas <%= iconStatus %>" style="margin-right:5px;"></i><%= trangThai %>
                </span>
            </div>

            <div class="ocard-items">
            <%
                try (Connection connP = DBConnection.getConnection()) {
                    PreparedStatement psP = connP.prepareStatement(
                        "SELECT ct.soluong, ct.gia, sp.tensp, sp.hinhanh, sz.ten_size, m.ten_mau " +
                        "FROM chitietdonhang ct " +
                        "JOIN sanpham sp ON ct.sanpham_id = sp.id " +
                        "LEFT JOIN size sz ON ct.size_id = sz.id " +
                        "LEFT JOIN mau  m  ON ct.mau_id  = m.id  " +
                        "WHERE ct.donhang_id = ?");
                    psP.setInt(1, orderId);
                    ResultSet rsP = psP.executeQuery();
                    boolean hasProd = false;
                    while(rsP.next()) {
                        hasProd = true;
                        String imgF   = rsP.getString("hinhanh");
                        boolean hasI  = imgF != null && !imgF.trim().isEmpty();
                        String imgSt  = hasI ? "background-image:url('img/"+imgF.trim()+"');" : "";
                        int    qty    = rsP.getInt("soluong");
                        double giaP   = rsP.getDouble("gia");
                        String tensp  = rsP.getString("tensp") != null ? rsP.getString("tensp") : "";
                        String sz     = rsP.getString("ten_size");
                        String mauP   = rsP.getString("ten_mau");
            %>
                <div class="oprod">
                    <div class="oprod-img" style="<%= imgSt %>">
                        <% if(!hasI){ %><i class="fas fa-image"></i><% } %>
                    </div>
                    <div class="oprod-info">
                        <div class="oprod-name"><%= tensp %></div>
                        <div class="oprod-meta">
                            <% if(sz!=null&&!sz.isEmpty()){ %><span class="oprod-tag"><%= sz %></span><% } %>
                            <% if(mauP!=null&&!mauP.isEmpty()){ %><span class="oprod-tag"><%= mauP %></span><% } %>
                        </div>
                    </div>
                    <div class="oprod-right">
                        <div class="oprod-qty">x<%= qty %></div>
                        <div class="oprod-price"><%= String.format("%,.0f", giaP * qty) %>đ</div>
                    </div>
                </div>
            <%
                    }
                    if(!hasProd) {
            %><div style="font-size:13px;color:var(--t2);padding:6px 4px;">Không có thông tin sản phẩm</div><%
                    }
                } catch(Exception ep){ ep.printStackTrace(); }
            %>
            </div>

            <div class="ocard-foot">
                <div class="ocard-addr">
                    <i class="fas fa-map-marker-alt"></i>
                    <%= diaChiG.length()>55 ? diaChiG.substring(0,55)+"…" : diaChiG %>
                </div>
                <div class="ocard-total-wrap">
                    <div class="ocard-total-lbl">Tổng tiền</div>
                    <div class="ocard-total"><%= String.format("%,.0f", tongTienO) %>đ</div>
                </div>
            </div>
        </div>
        <%
            } // end while
            if(!hasOrders) {
        %>
        <div class="card">
            <div class="order-empty">
                <i class="fas fa-box-open"></i>
                <p>Bạn chưa có đơn hàng nào</p>
                <a href="index.jsp">Bắt đầu mua sắm →</a>
            </div>
        </div>
        <%
            }
        } catch(Exception eO){ eO.printStackTrace(); }
        %>

        <div id="no-filter-result" style="display:none;">
            <i class="fas fa-filter"></i>
            Không có đơn hàng trong mục này
        </div>
    </div>

    <!-- ═══ PANEL: TÀI KHOẢN ═══ -->
    <div id="panel-account" class="panel">
        <div class="card">
            <div class="card-title"><i class="fas fa-sign-out-alt"></i>Phiên đăng nhập</div>
            <p style="color:var(--t2);font-size:14px;line-height:1.6;margin-bottom:20px;">
                Đăng xuất khỏi tài khoản trên thiết bị này.
            </p>
            <a href="LogoutServletkhachhang" class="btn-logout">
                <i class="fas fa-sign-out-alt"></i>Đăng xuất
            </a>
        </div>
        <div class="card card-danger">
            <div class="card-title"><i class="fas fa-exclamation-triangle"></i>Vùng nguy hiểm</div>
            <p style="color:var(--t2);font-size:14px;line-height:1.6;margin-bottom:20px;">
                Xóa tài khoản sẽ xóa toàn bộ dữ liệu và không thể khôi phục.
            </p>
            <button class="btn-danger" onclick="confirmDelete()">
                <i class="fas fa-trash-alt" style="margin-right:7px;"></i>Xóa tài khoản vĩnh viễn
            </button>
        </div>
    </div>

</div>

<script>
/* ── TOAST ── */
var _cT=null,_ti=0;
function showMsg(msg,type,ms){
    if(!type)type='info';if(!ms)ms=3500;
    if(_cT){clearTimeout(_cT._a);_cT.classList.add('out');
        var o=_cT;setTimeout(function(){if(o.parentNode)o.parentNode.removeChild(o);},220);}
    var id='tk'+(++_ti);
    var el=document.createElement('div');
    el.id=id;el.className='tk tk-'+type.charAt(0);
    el.innerHTML='<span class="tdot"></span><span>'+msg+'</span>';
    el.onclick=function(){cT(id);};
    document.getElementById('toast').appendChild(el);
    _cT=el;
    requestAnimationFrame(function(){requestAnimationFrame(function(){el.classList.add('in');});});
    el._a=setTimeout(function(){cT(id);},ms);
}
function cT(id){
    var el=document.getElementById(id);if(!el)return;
    clearTimeout(el._a);if(_cT===el)_cT=null;
    el.classList.remove('in');el.classList.add('out');
    setTimeout(function(){if(el.parentNode)el.parentNode.removeChild(el);},260);
}

/* ── TABS ── */
function switchTab(name,btn){
    document.querySelectorAll('.panel').forEach(function(p){p.classList.remove('active');});
    document.querySelectorAll('.tab').forEach(function(t){t.classList.remove('active');});
    document.getElementById('panel-'+name).classList.add('active');
    btn.classList.add('active');
}

/* ── GENDER ── */
function selGender(lbl){
    document.querySelectorAll('.gender-opt').forEach(function(o){o.classList.remove('selected');});
    lbl.classList.add('selected');
    lbl.querySelector('input').checked=true;
}

/* ── VALIDATE ── */
function chk(el,min){
    if(el.value.trim().length>=min){el.classList.remove('err');el.classList.add('ok');}
    else el.classList.remove('ok');
}
function chkEmail(el){
    if(/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(el.value.trim())){el.classList.remove('err');el.classList.add('ok');}
    else el.classList.remove('ok');
}
function chkPhone(el){
    if(/^(0|\+84)(3|5|7|8|9)[0-9]{8}$/.test(el.value.replace(/\s/g,''))){el.classList.remove('err');el.classList.add('ok');}
    else el.classList.remove('ok');
}
function chkConfirm(el){
    var pw=document.getElementById('pw-new').value;
    if(el.value&&el.value===pw){el.classList.remove('err');el.classList.add('ok');}
    else{el.classList.remove('ok');if(el.value)el.classList.add('err');}
}

/* ── PASSWORD STRENGTH ── */
function checkStrength(v){
    var bar=document.getElementById('pw-bar');
    var hint=document.getElementById('pw-hint');
    var s=0;
    if(v.length>=8)s++;if(/[A-Z]/.test(v))s++;if(/[0-9]/.test(v))s++;if(/[^A-Za-z0-9]/.test(v))s++;
    var pct=['0%','30%','55%','80%','100%'][s];
    var col=['','#ff3b30','#ff9500','#28cd41','#0071e3'][s];
    var txt=['','Rất yếu','Yếu','Khá mạnh','Mạnh'][s];
    bar.style.width=pct;bar.style.background=col;
    hint.innerText=v.length===0?'Tối thiểu 8 ký tự, có số và chữ hoa':txt;
    hint.style.color=col||'var(--t2)';
}

/* ── EYE TOGGLE ── */
function toggleEye(id,btn){
    var inp=document.getElementById(id);
    inp.type=inp.type==='password'?'text':'password';
    btn.querySelector('i').className=inp.type==='password'?'fas fa-eye':'fas fa-eye-slash';
}

/* ── SUBMIT INFO ── */
function submitInfo(e){
    e.preventDefault();
    var fn=document.getElementById('hoten');
    var em=document.getElementById('email');
    var ph=document.getElementById('dienthoai');
    var errs=[];
    [fn,em,ph].forEach(function(el){el.classList.remove('err','ok');});
    if(fn.value.trim().length<2){fn.classList.add('err');errs.push('Họ và tên phải có ít nhất 2 ký tự');}
    else fn.classList.add('ok');
    if(!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(em.value.trim())){em.classList.add('err');errs.push('Email không đúng định dạng');}
    else em.classList.add('ok');
    if(ph.value&&!/^(0|\+84)(3|5|7|8|9)[0-9]{8}$/.test(ph.value.replace(/\s/g,''))){ph.classList.add('err');errs.push('Số điện thoại không đúng định dạng');}
    else if(ph.value) ph.classList.add('ok');
    if(errs.length>0){showMsg(errs[0],'error',5000);return false;}

    var btn=document.getElementById('btn-save-info');
    btn.innerHTML='<span class="ld"></span>Đang lưu...';btn.disabled=true;
    var fd=new FormData(document.getElementById('form-info'));
    var xhr=new XMLHttpRequest();
    xhr.open('POST','UpdateProfileServlet',true);
    xhr.onreadystatechange=function(){
        if(xhr.readyState!==4)return;
        btn.innerHTML='<i class="fas fa-check" style="margin-right:7px;"></i>Lưu thay đổi';btn.disabled=false;
        if(xhr.status===200||xhr.status===302){
            showMsg('Đã cập nhật thông tin thành công!','success');
            var nm=document.getElementById('hoten').value.trim();
            if(nm) document.getElementById('hero-name').innerText=nm;
        } else showMsg('Có lỗi xảy ra. Vui lòng thử lại.','error');
    };
    xhr.onerror=function(){btn.innerHTML='<i class="fas fa-check" style="margin-right:7px;"></i>Lưu thay đổi';btn.disabled=false;showMsg('Mất kết nối.','error');};
    xhr.send(fd);
    return false;
}

/* ── SUBMIT PW ── */
function submitPw(e){
    e.preventDefault();
    var old=document.getElementById('pw-old');
    var nw=document.getElementById('pw-new');
    var cf=document.getElementById('pw-confirm');
    [old,nw,cf].forEach(function(el){el.classList.remove('err','ok');});
    var errs=[];
    if(!old.value){old.classList.add('err');errs.push('Nhập mật khẩu hiện tại');}
    if(nw.value.length<8){nw.classList.add('err');errs.push('Mật khẩu mới phải ít nhất 8 ký tự');}else nw.classList.add('ok');
    if(nw.value!==cf.value){cf.classList.add('err');errs.push('Mật khẩu xác nhận không khớp');}else if(cf.value) cf.classList.add('ok');
    if(errs.length>0){showMsg(errs[0],'error',5000);return false;}

    var btn=document.getElementById('btn-save-pw');
    btn.innerHTML='<span class="ld"></span>Đang cập nhật...';btn.disabled=true;
    var xhr=new XMLHttpRequest();
    xhr.open('POST','ChangePasswordServlet',true);
    xhr.setRequestHeader('Content-Type','application/x-www-form-urlencoded');
    xhr.onreadystatechange=function(){
        if(xhr.readyState!==4)return;
        btn.innerHTML='<i class="fas fa-lock" style="margin-right:7px;"></i>Cập nhật mật khẩu';btn.disabled=false;
        if(xhr.status===200||xhr.status===302){
            showMsg('Đã đổi mật khẩu thành công!','success');
            old.value='';nw.value='';cf.value='';
            [old,nw,cf].forEach(function(el){el.classList.remove('ok','err');});
            checkStrength('');
        } else {showMsg('Mật khẩu hiện tại không đúng.','error');old.classList.add('err');}
    };
    xhr.send('oldpass='+encodeURIComponent(old.value)+'&newpass='+encodeURIComponent(nw.value));
    return false;
}

/* ── AVATAR ── */
function uploadAvatar(input){
    if(!input.files||!input.files[0])return;
    if(input.files[0].size>3*1024*1024){showMsg('Ảnh tối đa 3MB.','error');return;}
    showMsg('Đang tải ảnh lên...','info',60000);
    var fd=new FormData();fd.append('avatar',input.files[0]);
    var xhr=new XMLHttpRequest();
    xhr.open('POST','UploadAvatarServlet',true);
    xhr.onreadystatechange=function(){
        if(xhr.readyState!==4)return;
        if(xhr.status===200||xhr.status===302){
            var reader=new FileReader();
            reader.onload=function(ev){
                var circle=document.querySelector('.avatar-circle');
                circle.innerHTML='<img src="'+ev.target.result+'" alt="avatar" style="width:100%;height:100%;object-fit:cover;">';
            };
            reader.readAsDataURL(input.files[0]);
            showMsg('Đã cập nhật ảnh đại diện!','success');
        } else showMsg('Không thể tải ảnh. Thử lại.','error');
    };
    xhr.send(fd);
}

/* ── FILTER ORDERS ── */
function filterOrders(type,btn){
    document.querySelectorAll('.ofilter').forEach(function(f){f.classList.remove('active');});
    btn.classList.add('active');
    var cards=document.querySelectorAll('.ocard');
    var any=false;
    cards.forEach(function(c){
        if(type==='all'||c.getAttribute('data-filter')===type){c.style.display='';any=true;}
        else c.style.display='none';
    });
    var nr=document.getElementById('no-filter-result');
    if(nr) nr.style.display=any?'none':'block';
}

/* ── DELETE ── */
function confirmDelete(){
    if(confirm('Xóa tài khoản? Hành động này không thể hoàn tác!'))
        window.location.href='DeleteAccountServlet';
}
</script>
</body>
</html>
