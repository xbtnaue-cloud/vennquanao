<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection" %>
<%
request.setCharacterEncoding("UTF-8");
Connection conn = DBConnection.getConnection();

/* ── THÊM ── */
if ("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("them") != null) {
    String uname = request.getParameter("username");
    String pwd   = request.getParameter("password");
    String role  = request.getParameter("role");
    String tt    = request.getParameter("trangthai");
    PreparedStatement ps = conn.prepareStatement(
        "INSERT INTO taikhoan(username,password,role,trangthai,created_at) VALUES(?,?,?,?,NOW())");
    ps.setString(1, uname); ps.setString(2, pwd);
    ps.setString(3, role);  ps.setString(4, tt);
    ps.executeUpdate();
    response.sendRedirect("users.jsp");
    return;
}

/* ── SỬA ── */
if ("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("sua") != null) {
    String uname = request.getParameter("username");
    String pwd   = request.getParameter("password");
    String role  = request.getParameter("role");
    String tt    = request.getParameter("trangthai");
    PreparedStatement update;
    if (pwd != null && !pwd.trim().equals("")) {
        update = conn.prepareStatement(
            "UPDATE taikhoan SET password=?,role=?,trangthai=? WHERE username=?");
        update.setString(1, pwd); update.setString(2, role);
        update.setString(3, tt);  update.setString(4, uname);
    } else {
        update = conn.prepareStatement(
            "UPDATE taikhoan SET role=?,trangthai=? WHERE username=?");
        update.setString(1, role); update.setString(2, tt);
        update.setString(3, uname);
    }
    update.executeUpdate();
    response.sendRedirect("users.jsp");
    return;
}

/* ── XÓA ── */
if (request.getParameter("xoa") != null) {
    String uname = request.getParameter("xoa");
    PreparedStatement ps = conn.prepareStatement("DELETE FROM taikhoan WHERE username=?");
    ps.setString(1, uname);
    ps.executeUpdate();
    response.sendRedirect("users.jsp");
    return;
}

/* ── DỮ LIỆU ── */
String search = request.getParameter("search");
PreparedStatement ps;
if (search != null && !search.trim().equals("")) {
    ps = conn.prepareStatement("SELECT * FROM taikhoan WHERE username LIKE ?");
    ps.setString(1, "%" + search + "%");
} else {
    ps = conn.prepareStatement("SELECT * FROM taikhoan ORDER BY created_at DESC");
}
ResultSet rs = ps.executeQuery();

ResultSet rsTotal = conn.createStatement().executeQuery("SELECT COUNT(*) AS total FROM taikhoan");
int total = 0; if (rsTotal.next()) total = rsTotal.getInt("total");

ResultSet rsAdmin = conn.createStatement().executeQuery("SELECT COUNT(*) AS c FROM taikhoan WHERE role='admin'");
int adminCount = 0; if (rsAdmin.next()) adminCount = rsAdmin.getInt("c");

ResultSet rsActive = conn.createStatement().executeQuery("SELECT COUNT(*) AS c FROM taikhoan WHERE trangthai='hoatdong'");
int activeCount = 0; if (rsActive.next()) activeCount = rsActive.getInt("c");
%>

<jsp:include page="menu.jsp"/>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Phân quyền tài khoản — VennShop</title>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600&display=swap" rel="stylesheet">
<style>
*, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }

body {
    font-family: 'Outfit', sans-serif;
    min-height: 100vh;
    background:
        radial-gradient(ellipse 80% 60% at 15% 10%,  rgba(0,120,255,0.38) 0%, transparent 60%),
        radial-gradient(ellipse 55% 70% at 85% 85%,  rgba(0,60,200,0.32) 0%, transparent 60%),
        radial-gradient(ellipse 65% 45% at 55% 45%,  rgba(30,100,255,0.18) 0%, transparent 55%),
        linear-gradient(135deg, #000d1f 0%, #001433 45%, #000e24 100%);
    color: #e8f0fe;
    overflow-x: hidden;
}

body::before {
    content: '';
    position: fixed; inset: 0; pointer-events: none; z-index: 0;
    background-image:
        repeating-linear-gradient(45deg,  rgba(255,255,255,0.012) 0px, rgba(255,255,255,0.012) 1px, transparent 1px, transparent 8px),
        repeating-linear-gradient(-45deg, rgba(255,255,255,0.008) 0px, rgba(255,255,255,0.008) 1px, transparent 1px, transparent 12px);
}

.prism-accent {
    position: fixed; top: 0; left: 260px; right: 0; height: 1px;
    background: linear-gradient(90deg, transparent, rgba(0,140,255,0.5),
                rgba(30,100,255,0.38), rgba(0,180,255,0.28), transparent);
    z-index: 2; pointer-events: none;
}

.content {
    margin-left: 260px;
    padding: 36px 40px;
    position: relative;
    z-index: 1;
}

.page-header { margin-bottom: 28px; }
.page-title  { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub    { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* STAT CARDS */
.stats-row {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 16px;
    margin-bottom: 28px;
}
.stat-card {
    padding: 18px 20px;
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    border: 1px solid rgba(255,255,255,0.08);
    border-radius: 16px;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.07);
}
.stat-label { font-size: 11px; font-weight: 500; color: rgba(255,255,255,0.35); text-transform: uppercase; letter-spacing: 0.08em; }
.stat-val   { font-size: 28px; font-weight: 600; color: #fff; margin-top: 5px; }
.stat-sub   { font-size: 12px; color: rgba(255,255,255,0.35); margin-top: 4px; }

/* TOOLBAR */
.toolbar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 16px;
    margin-bottom: 24px;
    flex-wrap: wrap;
}

.glass-input {
    padding: 10px 18px;
    border-radius: 999px;
    background: rgba(255,255,255,0.06);
    border: 1px solid rgba(255,255,255,0.12);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    color: #e8f0fe;
    font-size: 13.5px;
    font-family: 'Outfit', sans-serif;
    outline: none;
    transition: all 0.2s;
    min-width: 220px;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.08);
}
.glass-input::placeholder { color: rgba(255,255,255,0.3); }
.glass-input:focus {
    background: rgba(255,255,255,0.10);
    border-color: rgba(0,140,255,0.45);
    box-shadow: 0 0 0 3px rgba(0,120,255,0.12), inset 0 1px 0 rgba(255,255,255,0.10);
}

.glass-btn {
    padding: 10px 22px;
    border-radius: 999px;
    border: 1px solid rgba(255,255,255,0.14);
    background: rgba(255,255,255,0.07);
    backdrop-filter: blur(16px);
    -webkit-backdrop-filter: blur(16px);
    color: #fff;
    font-size: 13.5px;
    font-weight: 500;
    font-family: 'Outfit', sans-serif;
    cursor: pointer;
    transition: all 0.2s;
    white-space: nowrap;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.12), 0 4px 16px rgba(0,0,0,0.2);
    text-decoration: none;
    display: inline-flex; align-items: center; gap: 6px;
}
.glass-btn:hover { transform: translateY(-1px); background: rgba(255,255,255,0.12); }

.btn-add {
    background: linear-gradient(135deg, rgba(0,120,255,0.35), rgba(0,60,200,0.28)) !important;
    border-color: rgba(0,140,255,0.28) !important;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.16), 0 4px 20px rgba(0,80,255,0.2) !important;
}
.btn-add:hover { background: linear-gradient(135deg, rgba(0,140,255,0.50), rgba(0,80,220,0.40)) !important; }

.btn-search {
    background: rgba(0,100,200,0.18) !important;
    border-color: rgba(0,120,255,0.22) !important;
    color: #90c8ff !important;
}
.btn-search:hover { background: rgba(0,100,200,0.30) !important; }

.btn-edit {
    background: rgba(0,120,255,0.14) !important;
    border-color: rgba(0,120,255,0.28) !important;
    color: #60b0ff !important;
    padding: 7px 16px !important;
    font-size: 12.5px !important;
}
.btn-edit:hover { background: rgba(0,120,255,0.28) !important; }

.btn-delete {
    background: rgba(255,60,60,0.12) !important;
    border-color: rgba(255,80,80,0.22) !important;
    color: #ff7070 !important;
    padding: 7px 16px !important;
    font-size: 12.5px !important;
}
.btn-delete:hover { background: rgba(255,60,60,0.26) !important; }

.form-inline { display: flex; gap: 8px; align-items: center; }

/* TABLE CARD */
.glass-card {
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(28px) saturate(160%);
    -webkit-backdrop-filter: blur(28px) saturate(160%);
    border: 1px solid rgba(255,255,255,0.10);
    border-radius: 20px;
    box-shadow:
        inset 0 1px 0 rgba(255,255,255,0.10),
        inset 0 -1px 0 rgba(0,0,0,0.08),
        0 20px 60px rgba(0,0,0,0.22);
    overflow: hidden;
}

table { width: 100%; border-collapse: collapse; }
thead tr {
    background: rgba(255,255,255,0.06);
    border-bottom: 1px solid rgba(255,255,255,0.08);
}
th {
    padding: 14px 20px;
    font-size: 11px; font-weight: 500;
    letter-spacing: 0.08em; text-transform: uppercase;
    color: rgba(255,255,255,0.36);
    text-align: left;
}
th:last-child { text-align: center; }
td {
    padding: 15px 20px;
    font-size: 13.5px;
    color: rgba(255,255,255,0.78);
    border-bottom: 1px solid rgba(255,255,255,0.05);
    vertical-align: middle;
}
tr:last-child td { border-bottom: none; }
tbody tr { transition: background 0.15s; }
tbody tr:hover { background: rgba(255,255,255,0.04); }

.id-cell { color: rgba(255,255,255,0.28); font-size: 12px; }

.user-badge { display: inline-flex; align-items: center; gap: 8px; }
.user-avatar {
    width: 30px; height: 30px; border-radius: 50%;
    background: linear-gradient(135deg, #0078ff, #00b4ff);
    display: flex; align-items: center; justify-content: center;
    font-size: 12px; font-weight: 600; color: #fff; flex-shrink: 0;
}
.user-name { font-weight: 500; color: #fff; }

.role-pill {
    display: inline-block;
    padding: 3px 12px;
    border-radius: 999px;
    font-size: 11.5px; font-weight: 500;
}
.role-admin   { background: rgba(255,180,0,0.14);  border: 1px solid rgba(255,180,0,0.28);  color: #ffcc44; }
.role-manager { background: rgba(0,200,120,0.12);  border: 1px solid rgba(0,200,120,0.25);  color: #44ddaa; }
.role-staff   { background: rgba(100,160,255,0.12);border: 1px solid rgba(100,160,255,0.25);color: #88bbff; }

.status-dot {
    display: inline-flex; align-items: center; gap: 6px; font-size: 13px;
}
.dot { width: 7px; height: 7px; border-radius: 50%; flex-shrink: 0; }
.dot-active { background: #44ddaa; box-shadow: 0 0 6px rgba(68,221,170,0.6); }
.dot-locked { background: #ff6666; box-shadow: 0 0 6px rgba(255,102,102,0.5); }

.actions { display: flex; justify-content: center; gap: 8px; }

.empty-state {
    text-align: center; padding: 60px 20px;
    color: rgba(255,255,255,0.3);
}
.empty-icon { font-size: 40px; margin-bottom: 12px; opacity: 0.4; }
.empty-text { font-size: 14px; }

/* MODALS */
.popup {
    position: fixed; inset: 0;
    background: rgba(0,8,24,0.72);
    backdrop-filter: blur(8px);
    -webkit-backdrop-filter: blur(8px);
    z-index: 200;
    display: none;
    align-items: center; justify-content: center;
}
.popup-box {
    width: 420px;
    background: rgba(0,10,30,0.75);
    backdrop-filter: blur(40px) saturate(180%);
    -webkit-backdrop-filter: blur(40px) saturate(180%);
    border: 1px solid rgba(0,120,255,0.20);
    border-radius: 24px;
    padding: 34px;
    box-shadow:
        inset 0 1px 0 rgba(0,160,255,0.20),
        inset 1px 0 0 rgba(0,100,255,0.08),
        0 40px 80px rgba(0,0,0,0.55),
        0 0 100px rgba(0,80,255,0.08);
    position: relative; overflow: hidden;
}
.popup-box::before {
    content: '';
    position: absolute; top: -80px; right: -80px;
    width: 200px; height: 200px;
    background: radial-gradient(circle, rgba(0,100,255,0.20) 0%, transparent 70%);
    pointer-events: none;
}
.popup-box::after {
    content: '';
    position: absolute; bottom: -60px; left: -60px;
    width: 160px; height: 160px;
    background: radial-gradient(circle, rgba(0,160,255,0.13) 0%, transparent 70%);
    pointer-events: none;
}
.popup-box.danger { border-color: rgba(255,80,80,0.22); }
.popup-box.danger::before {
    background: radial-gradient(circle, rgba(255,60,60,0.18) 0%, transparent 70%);
}

.popup-title {
    font-size: 17px; font-weight: 600; color: #fff;
    margin-bottom: 22px;
    display: flex; align-items: center; justify-content: space-between;
    position: relative; z-index: 1;
}
.popup-close {
    width: 28px; height: 28px; border-radius: 50%;
    background: rgba(255,255,255,0.07);
    border: 1px solid rgba(255,255,255,0.12);
    color: rgba(255,255,255,0.45);
    display: flex; align-items: center; justify-content: center;
    cursor: pointer; font-size: 13px; transition: all 0.15s;
}
.popup-close:hover { background: rgba(255,80,80,0.18); color: #ff7070; border-color: rgba(255,80,80,0.25); }

.form-label {
    display: block;
    font-size: 11px; font-weight: 500;
    color: rgba(255,255,255,0.36);
    text-transform: uppercase; letter-spacing: 0.07em;
    margin-bottom: 8px;
}
.form-group { margin-bottom: 16px; position: relative; z-index: 1; }
.form-field {
    width: 100%;
    padding: 11px 16px;
    background: rgba(255,255,255,0.06);
    border: 1px solid rgba(255,255,255,0.10);
    border-radius: 12px;
    color: #e8f0fe;
    font-size: 14px;
    font-family: 'Outfit', sans-serif;
    outline: none;
    transition: all 0.2s;
}
.form-field::placeholder { color: rgba(255,255,255,0.22); }
.form-field:focus {
    background: rgba(255,255,255,0.10);
    border-color: rgba(0,140,255,0.45);
    box-shadow: 0 0 0 3px rgba(0,120,255,0.12);
}
.form-field:disabled {
    opacity: 0.45; cursor: not-allowed;
}
select.form-field option { background: #001020; color: #e8f0fe; }

.modal-actions {
    display: flex; gap: 10px;
    margin-top: 24px; padding-top: 20px;
    border-top: 1px solid rgba(255,255,255,0.07);
    position: relative; z-index: 1;
}
.btn-save {
    flex: 1; padding: 11px;
    border-radius: 14px; border: 1px solid rgba(0,140,255,0.25);
    background: linear-gradient(135deg, rgba(0,120,255,0.38), rgba(0,60,200,0.30));
    color: #fff; font-size: 14px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.15);
    transition: all 0.2s;
}
.btn-save:hover { background: linear-gradient(135deg, rgba(0,140,255,0.52), rgba(0,80,220,0.42)); transform: translateY(-1px); }

.btn-confirm-del {
    flex: 1; padding: 11px;
    border-radius: 14px; border: 1px solid rgba(255,80,80,0.28);
    background: linear-gradient(135deg, rgba(220,50,50,0.38), rgba(180,30,30,0.30));
    color: #fff; font-size: 14px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.12);
    transition: all 0.2s;
    text-decoration: none;
    display: flex; align-items: center; justify-content: center;
}
.btn-confirm-del:hover { background: linear-gradient(135deg, rgba(240,60,60,0.55), rgba(200,30,30,0.45)); transform: translateY(-1px); }

.btn-cancel {
    padding: 11px 20px; border-radius: 14px;
    background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.10);
    color: rgba(255,255,255,0.45); font-size: 14px;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    transition: all 0.2s;
}
.btn-cancel:hover { background: rgba(255,255,255,0.12); color: rgba(255,255,255,0.8); }

/* Delete warning */
.del-warn { text-align: center; padding: 10px 0 4px; position: relative; z-index: 1; }
.del-icon {
    width: 56px; height: 56px; border-radius: 50%;
    background: rgba(255,60,60,0.12);
    border: 1px solid rgba(255,80,80,0.22);
    display: flex; align-items: center; justify-content: center;
    font-size: 22px;
    margin: 0 auto 14px auto;
    animation: pulse-red 2s infinite;
}
@keyframes pulse-red {
    0%, 100% { box-shadow: 0 0 0 0 rgba(255,60,60,0.25); }
    50%       { box-shadow: 0 0 0 8px rgba(255,60,60,0.0); }
}
.del-msg { font-size: 14px; color: rgba(255,255,255,0.55); line-height: 1.7; }
.del-msg b { color: #ff9090; font-weight: 600; }
</style>
</head>

<body>
<div class="prism-accent"></div>

<div class="content">

    <!-- HEADER -->
    <div class="page-header">
        <div class="page-title">Phân quyền tài khoản</div>
        <div class="page-sub">Quản lý người dùng và vai trò trong hệ thống</div>
    </div>

    <!-- STAT CARDS -->
    <div class="stats-row">
        <div class="stat-card">
            <div class="stat-label">Tổng tài khoản</div>
            <div class="stat-val"><%=total%></div>
            <div class="stat-sub">Trong hệ thống</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Quản trị viên</div>
            <div class="stat-val"><%=adminCount%></div>
            <div class="stat-sub">Quyền admin</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Đang hoạt động</div>
            <div class="stat-val"><%=activeCount%></div>
            <div class="stat-sub">Tài khoản mở</div>
        </div>
    </div>

    <!-- TOOLBAR -->
    <div class="toolbar">
        <button class="glass-btn btn-add" onclick="openAdd()">＋ Thêm tài khoản</button>

        <form method="get" class="form-inline">
            <input class="glass-input" type="text" name="search"
                   placeholder="Tìm tài khoản..."
                   value="<%=search != null ? search : ""%>">
            <button class="glass-btn btn-search" type="submit">⌕ Tìm</button>
            <% if(search != null && !search.trim().equals("")) { %>
            <a class="glass-btn" href="users.jsp">✕ Xóa lọc</a>
            <% } %>
        </form>
    </div>

    <!-- TABLE -->
    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th>Tên đăng nhập</th>
                    <th>Vai trò</th>
                    <th>Trạng thái</th>
                    <th>Ngày tạo</th>
                    <th style="text-align:center;">Hành động</th>
                </tr>
            </thead>
            <tbody>
            <%
            boolean hasRows = false;
            while(rs.next()) {
                hasRows = true;
                String uname  = rs.getString("username");
                String role   = rs.getString("role");
                String tt     = rs.getString("trangthai");
                String cat    = rs.getTimestamp("created_at") != null
                                ? rs.getTimestamp("created_at").toString().substring(0,16) : "—";
                String roleLabel = "admin".equals(role) ? "Quản trị viên"
                                 : "manager".equals(role) ? "Quản lý" : "Nhân viên";
                String roleClass = "admin".equals(role) ? "role-admin"
                                 : "manager".equals(role) ? "role-manager" : "role-staff";
                boolean isActive = "hoatdong".equals(tt);
                String ttLabel  = isActive ? "Hoạt động" : "Khóa";
                String dotClass = isActive ? "dot-active" : "dot-locked";
                String initial  = uname.length() > 0
                                  ? String.valueOf(uname.charAt(0)).toUpperCase() : "?";
                String unameEsc = uname.replace("'", "\\'").replace("\"", "&quot;");
            %>
            <tr>
                <td>
                    <div class="user-badge">
                        <div class="user-avatar"><%=initial%></div>
                        <span class="user-name"><%=uname%></span>
                    </div>
                </td>
                <td><span class="role-pill <%=roleClass%>"><%=roleLabel%></span></td>
                <td>
                    <span class="status-dot">
                        <span class="dot <%=dotClass%>"></span>
                        <%=ttLabel%>
                    </span>
                </td>
                <td class="id-cell"><%=cat%></td>
                <td>
                    <div class="actions">
                        <button class="glass-btn btn-edit"
                            onclick="openEdit('<%=unameEsc%>','<%=role%>','<%=tt%>')">
                            ✎ Sửa
                        </button>
                        <button class="glass-btn btn-delete"
                            onclick="openDelete('<%=unameEsc%>')">
                            ✕ Xóa
                        </button>
                    </div>
                </td>
            </tr>
            <% } %>
            <% if(!hasRows) { %>
            <tr>
                <td colspan="5">
                    <div class="empty-state">
                        <div class="empty-icon">◈</div>
                        <div class="empty-text">Không tìm thấy tài khoản nào</div>
                    </div>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>

</div><!-- /.content -->


<!-- ══════════════════════════════════════
     MODAL: THÊM TÀI KHOẢN
     ══════════════════════════════════════ -->
<div id="addModal" class="popup">
    <div class="popup-box">
        <div class="popup-title">
            ＋ Thêm tài khoản
            <div class="popup-close" onclick="closeAdd()">✕</div>
        </div>
        <form method="post">
            <div class="form-group">
                <label class="form-label">Tên đăng nhập</label>
                <input class="form-field" type="text" name="username" placeholder="Nhập username..." required autocomplete="off">
            </div>
            <div class="form-group">
                <label class="form-label">Mật khẩu</label>
                <input class="form-field" type="password" name="password" placeholder="Nhập mật khẩu..." required>
            </div>
            <div class="form-group">
                <label class="form-label">Vai trò</label>
                <select class="form-field" name="role">
                    <option value="admin">Quản trị viên</option>
                    <option value="manager">Quản lý</option>
                    <option value="staff" selected>Nhân viên</option>
                </select>
            </div>
            <div class="form-group">
                <label class="form-label">Trạng thái</label>
                <select class="form-field" name="trangthai">
                    <option value="hoatdong">Hoạt động</option>
                    <option value="khoa">Khóa</option>
                </select>
            </div>
            <div class="modal-actions">
                <button type="submit" name="them" class="btn-save">Tạo tài khoản</button>
                <button type="button" class="btn-cancel" onclick="closeAdd()">Hủy</button>
            </div>
        </form>
    </div>
</div>


<!-- ══════════════════════════════════════
     MODAL: SỬA TÀI KHOẢN
     ══════════════════════════════════════ -->
<div id="editModal" class="popup">
    <div class="popup-box">
        <div class="popup-title">
            ✎ Chỉnh sửa tài khoản
            <div class="popup-close" onclick="closeEdit()">✕</div>
        </div>
        <form method="post">
            <%-- Hidden field gửi username lên server --%>
            <input type="hidden" name="username" id="e_username">

            <div class="form-group">
                <label class="form-label">Tên đăng nhập</label>
                <%-- Chỉ để hiển thị, không submit, đã có hidden field phía trên --%>
                <input class="form-field" type="text" id="e_username_display" disabled>
            </div>
            <div class="form-group">
                <label class="form-label">Mật khẩu mới</label>
                <input class="form-field" type="password" name="password" id="e_password"
                       placeholder="Để trống nếu không đổi">
            </div>
            <div class="form-group">
                <label class="form-label">Vai trò</label>
                <select class="form-field" name="role" id="e_role">
                    <option value="admin">Quản trị viên</option>
                    <option value="manager">Quản lý</option>
                    <option value="staff">Nhân viên</option>
                </select>
            </div>
            <div class="form-group">
                <label class="form-label">Trạng thái</label>
                <select class="form-field" name="trangthai" id="e_trangthai">
                    <option value="hoatdong">Hoạt động</option>
                    <option value="khoa">Khóa</option>
                </select>
            </div>
            <div class="modal-actions">
                <button type="submit" name="sua" class="btn-save">Lưu thay đổi</button>
                <button type="button" class="btn-cancel" onclick="closeEdit()">Hủy</button>
            </div>
        </form>
    </div>
</div>


<!-- ══════════════════════════════════════
     MODAL: XÓA TÀI KHOẢN
     ══════════════════════════════════════ -->
<div id="delModal" class="popup">
    <div class="popup-box danger">
        <div class="popup-title">
            Xác nhận xóa
            <div class="popup-close" onclick="closeDelete()">✕</div>
        </div>
        <div class="del-warn">
            <div class="del-icon">🗑</div>
            <div class="del-msg">
                Bạn có chắc muốn xóa tài khoản<br>
                <b id="d_username_display"></b>?<br>
                <span style="font-size:12px;opacity:0.5;">Hành động này không thể hoàn tác.</span>
            </div>
        </div>
        <div class="modal-actions" style="margin-top:20px;">
            <%-- Dùng form POST để xóa an toàn hơn GET link --%>
            <form method="get" action="users.jsp" style="flex:1; display:flex;">
                <input type="hidden" name="xoa" id="d_xoa_val">
                <button type="submit" class="btn-confirm-del" style="flex:1;">✕ Xóa tài khoản</button>
            </form>
            <button type="button" class="btn-cancel" onclick="closeDelete()">Hủy</button>
        </div>
    </div>
</div>


<script>
/* ── ADD ── */
function openAdd() {
    document.getElementById("addModal").style.display = "flex";
}
function closeAdd() {
    document.getElementById("addModal").style.display = "none";
}

/* ── EDIT ── 
   FIX: 1 hàm duy nhất, sync cả hidden field lẫn display field
        + set đúng selected option cho select
*/
function openEdit(uname, role, tt) {
    document.getElementById("editModal").style.display = "flex";
    // hidden field -> submit lên server
    document.getElementById("e_username").value = uname;
    // display field -> chỉ để người dùng xem
    document.getElementById("e_username_display").value = uname;
    // reset password
    document.getElementById("e_password").value = "";
    // set role dropdown
    document.getElementById("e_role").value = role;
    // set trangthai dropdown
    document.getElementById("e_trangthai").value = tt;
}
function closeEdit() {
    document.getElementById("editModal").style.display = "none";
}

/* ── DELETE ──
   FIX: không dùng <a> bọc <button>, thay bằng hidden input trong form
*/
function openDelete(uname) {
    document.getElementById("delModal").style.display = "flex";
    document.getElementById("d_username_display").textContent = uname;
    document.getElementById("d_xoa_val").value = uname;
}
function closeDelete() {
    document.getElementById("delModal").style.display = "none";
}

/* Close on backdrop click */
document.addEventListener('DOMContentLoaded', function() {
    ['addModal', 'editModal', 'delModal'].forEach(function(id) {
        var m = document.getElementById(id);
        if (m) m.addEventListener('click', function(e) {
            if (e.target === m) m.style.display = "none";
        });
    });
});
</script>

</body>
</html>
