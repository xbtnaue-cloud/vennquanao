<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection, java.sql.PreparedStatement, java.sql.ResultSet, java.sql.SQLException"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="util.DBConnection"%>
<%
    request.setCharacterEncoding("UTF-8");
    String errorMessage = null;

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        conn = DBConnection.getConnection();

        /* XÓA KHÁCH */
        if (request.getParameter("delete") != null) {
            try {
                ps = conn.prepareStatement("DELETE FROM taikhoan_khach WHERE id=?");
                ps.setInt(1, Integer.parseInt(request.getParameter("delete")));
                ps.executeUpdate();
            } catch (SQLException ex) {
                errorMessage = "Không thể xóa tài khoản này.";
            } finally {
                if (ps != null) { ps.close(); ps = null; }
            }
            if (errorMessage == null) {
                response.sendRedirect("customers.jsp");
                return;
            }
        }

        /* KHÓA / MỞ KHÓA */
        if (request.getParameter("lock") != null) {
            int lockId = Integer.parseInt(request.getParameter("lock"));
            ps = conn.prepareStatement("SELECT status FROM taikhoan_khach WHERE id=?");
            ps.setInt(1, lockId);
            rs = ps.executeQuery();
            String newStatus = "active";
            if (rs.next()) {
                newStatus = "active".equals(rs.getString("status")) ? "locked" : "active";
            }
            rs.close(); rs = null;
            ps.close();
            ps = conn.prepareStatement("UPDATE taikhoan_khach SET status=? WHERE id=?");
            ps.setString(1, newStatus);
            ps.setInt(2, lockId);
            ps.executeUpdate();
            ps.close(); ps = null;
            response.sendRedirect("customers.jsp");
            return;
        }

        /* THÊM KHÁCH */
        if (request.getParameter("username") != null) {
            ps = conn.prepareStatement("INSERT INTO taikhoan_khach(username,email,password,status) VALUES(?,?,?,?)");
            ps.setString(1, request.getParameter("username"));
            ps.setString(2, request.getParameter("email"));
            ps.setString(3, request.getParameter("password"));
            ps.setString(4, "active");
            ps.executeUpdate();
            ps.close(); ps = null;
            response.sendRedirect("customers.jsp");
            return;
        }

        /* SỬA KHÁCH */
        if (request.getParameter("edit_id") != null) {
            ps = conn.prepareStatement("UPDATE taikhoan_khach SET username=?,email=?,password=? WHERE id=?");
            ps.setString(1, request.getParameter("edit_username"));
            ps.setString(2, request.getParameter("edit_email"));
            ps.setString(3, request.getParameter("edit_password"));
            ps.setInt(4, Integer.parseInt(request.getParameter("edit_id")));
            ps.executeUpdate();
            ps.close(); ps = null;
            response.sendRedirect("customers.jsp");
            return;
        }

    } catch (Exception e) {
        errorMessage = "Lỗi hệ thống: " + e.getMessage();
    } finally {
        try { if (rs   != null) rs.close();   } catch (Exception ignored) { /* ignored */ }
        try { if (ps   != null) ps.close();   } catch (Exception ignored) { /* ignored */ }
        try { if (conn != null) conn.close(); } catch (Exception ignored) { /* ignored */ }
    }

    /* ĐỌC DANH SÁCH KHÁCH */
    Connection conn2 = null;
    PreparedStatement ps2 = null;
    ResultSet rs2 = null;
    java.util.List<java.util.Map<String, String>> danhSach = new java.util.ArrayList<>();
    SimpleDateFormat sdfDate = new SimpleDateFormat("dd/MM/yyyy");

    try {
        conn2 = DBConnection.getConnection();
        ps2 = conn2.prepareStatement("SELECT * FROM taikhoan_khach ORDER BY id DESC");
        rs2 = ps2.executeQuery();
        while (rs2.next()) {
            java.util.Map<String, String> rowMap = new java.util.LinkedHashMap<>();
            rowMap.put("id",       String.valueOf(rs2.getInt("id")));
            rowMap.put("username", rs2.getString("username") != null ? rs2.getString("username") : "");
            rowMap.put("email",    rs2.getString("email")    != null ? rs2.getString("email")    : "");
            rowMap.put("password", rs2.getString("password") != null ? rs2.getString("password") : "");
            rowMap.put("status",   rs2.getString("status")   != null ? rs2.getString("status")   : "active");
            java.sql.Timestamp ca = rs2.getTimestamp("created_at");
            rowMap.put("created_at", ca != null ? sdfDate.format(ca) : "—");
            danhSach.add(rowMap);
        }
    } catch (Exception e) {
        errorMessage = "Lỗi tải danh sách: " + e.getMessage();
    } finally {
        try { if (rs2   != null) rs2.close();   } catch (Exception ignored) { /* ignored */ }
        try { if (ps2   != null) ps2.close();   } catch (Exception ignored) { /* ignored */ }
        try { if (conn2 != null) conn2.close(); } catch (Exception ignored) { /* ignored */ }
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Khách hàng — VennShop</title>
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
    background: linear-gradient(90deg, transparent, rgba(0,140,255,0.5), rgba(30,100,255,0.38), rgba(0,180,255,0.28), transparent);
    z-index: 2; pointer-events: none;
}
.content { margin-left: 230px; padding: 36px 40px 64px; position: relative; z-index: 1; }
.page-header { margin-bottom: 28px; display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 14px; }
.page-title  { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub    { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }
.glass-card {
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(28px) saturate(160%);
    -webkit-backdrop-filter: blur(28px) saturate(160%);
    border: 1px solid rgba(255,255,255,0.10);
    border-radius: 20px;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.10), inset 0 -1px 0 rgba(0,0,0,0.08), 0 20px 60px rgba(0,0,0,0.22);
    overflow: hidden;
}
.btn-add {
    display: inline-flex; align-items: center; gap: 8px;
    padding: 10px 22px; border-radius: 14px;
    background: linear-gradient(135deg, rgba(0,140,255,0.55), rgba(0,80,220,0.45));
    border: 1px solid rgba(0,140,255,0.35);
    color: #fff; font-size: 13px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.18), 0 4px 18px rgba(0,100,255,0.22);
    transition: all 0.2s;
}
.btn-add:hover { background: linear-gradient(135deg, rgba(0,160,255,0.70), rgba(0,100,240,0.60)); transform: translateY(-1px); }
.toast {
    position: fixed; top: 28px; right: 28px;
    padding: 14px 22px; border-radius: 16px; backdrop-filter: blur(24px);
    z-index: 9999; font-size: 13px; font-weight: 500;
    display: none; align-items: center; gap: 10px; min-width: 260px;
    font-family: 'Outfit', sans-serif;
    background: rgba(255,60,60,0.12); border: 1px solid rgba(255,80,80,0.28);
    color: #ff7070; box-shadow: 0 0 28px rgba(255,60,60,0.14);
    animation: slideIn 0.35s ease;
}
@keyframes slideIn { from { transform: translateX(110%); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
table { width: 100%; border-collapse: collapse; }
thead tr { background: rgba(255,255,255,0.06); border-bottom: 1px solid rgba(255,255,255,0.08); }
th { padding: 13px 18px; font-size: 11px; font-weight: 500; letter-spacing: 0.08em; text-transform: uppercase; color: rgba(255,255,255,0.36); text-align: left; }
th.center { text-align: center; }
td { padding: 14px 18px; font-size: 13px; color: rgba(255,255,255,0.78); border-bottom: 1px solid rgba(255,255,255,0.05); vertical-align: middle; }
tbody tr { transition: background 0.15s; }
tbody tr:hover { background: rgba(255,255,255,0.04); }
tbody tr:last-child td { border-bottom: none; }
.id-cell    { color: rgba(255,255,255,0.28); font-size: 12px; }
.name-cell  { font-weight: 500; color: #fff; }
.email-cell { color: rgba(255,255,255,0.55); font-size: 12px; }
.pass-cell  { font-family: monospace; font-size: 12px; color: rgba(255,255,255,0.35); }
.date-cell  { font-size: 11px; color: rgba(255,255,255,0.35); text-align: center; }
.center-cell { text-align: center; }
.pill-status { display: inline-flex; align-items: center; gap: 5px; padding: 4px 12px; border-radius: 999px; font-size: 11px; font-weight: 600; }
.pill-active { background: rgba(30,200,100,0.12); color: #60e090; border: 1px solid rgba(30,200,100,0.25); }
.pill-locked { background: rgba(255,60,60,0.10);  color: #ff7070; border: 1px solid rgba(255,80,80,0.22); }
.actions { display: flex; justify-content: center; gap: 7px; }
.btn-row {
    height: 32px; padding: 0 14px; border-radius: 10px;
    display: inline-flex; align-items: center; justify-content: center;
    cursor: pointer; font-size: 12px; font-weight: 500;
    transition: all 0.2s; border: none; font-family: 'Outfit', sans-serif; white-space: nowrap;
}
.btn-edit   { background: rgba(0,120,255,0.14);  border: 1px solid rgba(0,120,255,0.28)  !important; color: #60b0ff; }
.btn-lock   { background: rgba(220,160,0,0.13);  border: 1px solid rgba(240,180,0,0.28)  !important; color: #ffcc40; }
.btn-delete { background: rgba(255,60,60,0.12);  border: 1px solid rgba(255,80,80,0.22)  !important; color: #ff7070; }
.btn-edit:hover   { background: rgba(0,120,255,0.28);  transform: scale(1.05); }
.btn-lock:hover   { background: rgba(220,160,0,0.28);  transform: scale(1.05); }
.btn-delete:hover { background: rgba(255,60,60,0.26);  transform: scale(1.05); }
.popup {
    position: fixed; inset: 0;
    background: rgba(0,8,24,0.72);
    backdrop-filter: blur(8px); -webkit-backdrop-filter: blur(8px);
    z-index: 200; display: none; align-items: center; justify-content: center;
}
.popup-box {
    width: 440px;
    background: rgba(0,10,30,0.82);
    backdrop-filter: blur(40px) saturate(180%); -webkit-backdrop-filter: blur(40px) saturate(180%);
    border: 1px solid rgba(0,120,255,0.20); border-radius: 24px; padding: 34px;
    box-shadow: inset 0 1px 0 rgba(0,160,255,0.20), 0 40px 80px rgba(0,0,0,0.55);
}
.popup-title { font-size: 17px; font-weight: 600; color: #fff; margin-bottom: 22px; padding-bottom: 14px; border-bottom: 1px solid rgba(255,255,255,0.08); }
.form-group  { margin-bottom: 14px; }
.form-label  { font-size: 11px; font-weight: 500; text-transform: uppercase; letter-spacing: 0.08em; color: rgba(255,255,255,0.36); margin-bottom: 6px; display: block; }
.form-input  { width: 100%; padding: 11px 14px; border-radius: 12px; background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.12); color: #fff; font-size: 13px; font-family: 'Outfit', sans-serif; outline: none; transition: border-color 0.2s; }
.form-input:focus        { border-color: rgba(0,140,255,0.45); background: rgba(255,255,255,0.09); }
.form-input::placeholder { color: rgba(255,255,255,0.22); }
.popup-btns { display: flex; gap: 10px; margin-top: 22px; }
.btn-cancel {
    flex: 1; padding: 11px; border-radius: 14px;
    background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.10);
    color: rgba(255,255,255,0.5); font-size: 13px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif; transition: all 0.2s;
}
.btn-cancel:hover { background: rgba(255,255,255,0.12); color: #fff; }
.btn-submit {
    flex: 1; padding: 11px; border-radius: 14px;
    background: linear-gradient(135deg, rgba(0,140,255,0.55), rgba(0,80,220,0.45));
    border: 1px solid rgba(0,140,255,0.35);
    color: #fff; font-size: 13px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif; transition: all 0.2s;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.12), 0 4px 18px rgba(0,100,255,0.18);
}
.btn-submit:hover { background: linear-gradient(135deg, rgba(0,160,255,0.70), rgba(0,100,240,0.60)); transform: translateY(-1px); }
.confirm-icon {
    width: 64px; height: 64px; border-radius: 50%; margin: 0 auto 16px;
    background: rgba(255,60,60,0.10); border: 2px solid rgba(255,80,80,0.35);
    display: flex; align-items: center; justify-content: center;
    font-size: 24px; color: #ff7070; animation: pulseRed 2s ease infinite;
}
@keyframes pulseRed { 0%,100% { box-shadow: 0 0 18px rgba(255,60,60,0.18); } 50% { box-shadow: 0 0 36px rgba(255,60,60,0.45); } }
.confirm-title { font-size: 17px; font-weight: 600; color: #fff; margin-bottom: 8px; text-align: center; }
.confirm-sub   { font-size: 13px; color: rgba(255,255,255,0.42); line-height: 1.6; margin-bottom: 24px; text-align: center; }
.btn-del-confirm {
    flex: 1; padding: 11px; border-radius: 14px;
    background: linear-gradient(135deg, rgba(255,60,60,0.35), rgba(200,20,20,0.28));
    border: 1px solid rgba(255,80,80,0.28);
    color: #fff; font-size: 13px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif; transition: all 0.2s;
}
.btn-del-confirm:hover { background: linear-gradient(135deg, rgba(255,80,80,0.52), rgba(220,30,30,0.42)); transform: translateY(-1px); }
.empty-cell { text-align: center; padding: 50px 20px; color: rgba(255,255,255,0.28); font-size: 14px; }
@media(max-width:1100px){ .content{ margin-left:0; padding:20px 18px 56px; } }
</style>
</head>
<body>

<%@ include file="menu.jsp" %>

<div class="prism-accent"></div>

<!-- TOAST -->
<div class="toast" id="toastBox">
    <span>&#10005;</span>
    <span id="toastMsg"></span>
</div>

<!-- CONFIRM DELETE -->
<div class="popup" id="confirmPopup">
    <div class="popup-box">
        <div class="confirm-icon">&#10005;</div>
        <div class="confirm-title">Xóa tài khoản</div>
        <div class="confirm-sub">Bạn có chắc muốn xóa tài khoản này?<br>Hành động không thể hoàn tác.</div>
        <div class="popup-btns">
            <button class="btn-cancel" onclick="closeConfirm()">Hủy bỏ</button>
            <button class="btn-del-confirm" id="confirmDeleteBtn">&#10005; Xóa</button>
        </div>
    </div>
</div>

<!-- ADD POPUP -->
<div class="popup" id="addPopup">
    <div class="popup-box">
        <div class="popup-title">&#43; Thêm khách hàng</div>
        <form method="post" action="customers.jsp">
            <div class="form-group">
                <label class="form-label">Tên đăng nhập</label>
                <input class="form-input" type="text" name="username" placeholder="Nhập tên đăng nhập" required>
            </div>
            <div class="form-group">
                <label class="form-label">Email</label>
                <input class="form-input" type="email" name="email" placeholder="Nhập email" required>
            </div>
            <div class="form-group">
                <label class="form-label">Mật khẩu</label>
                <input class="form-input" type="text" name="password" placeholder="Nhập mật khẩu" required>
            </div>
            <div class="popup-btns">
                <button type="button" class="btn-cancel" onclick="closeAdd()">Hủy</button>
                <button type="submit" class="btn-submit">Thêm khách hàng</button>
            </div>
        </form>
    </div>
</div>

<!-- EDIT POPUP -->
<div class="popup" id="editPopup">
    <div class="popup-box">
        <div class="popup-title">&#9998; Sửa khách hàng</div>
        <form method="post" action="customers.jsp">
            <input type="hidden" name="edit_id" id="edit_id">
            <div class="form-group">
                <label class="form-label">Tên đăng nhập</label>
                <input class="form-input" type="text" name="edit_username" id="edit_username" placeholder="Tên đăng nhập">
            </div>
            <div class="form-group">
                <label class="form-label">Email</label>
                <input class="form-input" type="email" name="edit_email" id="edit_email" placeholder="Email">
            </div>
            <div class="form-group">
                <label class="form-label">Mật khẩu</label>
                <input class="form-input" type="text" name="edit_password" id="edit_password" placeholder="Mật khẩu">
            </div>
            <div class="popup-btns">
                <button type="button" class="btn-cancel" onclick="closeEdit()">Hủy</button>
                <button type="submit" class="btn-submit">Lưu thay đổi</button>
            </div>
        </form>
    </div>
</div>

<div class="content">
    <div class="page-header">
        <div>
            <div class="page-title">Khách hàng</div>
            <div class="page-sub">Quản lý tài khoản khách hàng hệ thống</div>
        </div>
        <button class="btn-add" onclick="openAdd()">&#43; Thêm khách hàng</button>
    </div>

    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Tên đăng nhập</th>
                    <th>Email</th>
                    <th>Mật khẩu</th>
                    <th class="center">Trạng thái</th>
                    <th class="center">Ngày tạo</th>
                    <th class="center" style="width:210px;">Hành động</th>
                </tr>
            </thead>
            <tbody>
            <%
            if (danhSach.isEmpty()) {
            %>
                <tr><td colspan="7" class="empty-cell">Chưa có khách hàng nào</td></tr>
            <%
            } else {
                for (java.util.Map<String, String> rowItem : danhSach) {
                    boolean isActive = "active".equals(rowItem.get("status"));
                    String passRaw   = rowItem.get("password");
                    String passShow  = passRaw.length() > 14 ? passRaw.substring(0, 14) + "&#8230;" : passRaw;
                    String passSafe  = passRaw.replace("'", "\\'").replace("\"", "&#34;");
                    String userSafe  = rowItem.get("username").replace("'", "\\'");
                    String emailSafe = rowItem.get("email").replace("'", "\\'");
            %>
                <tr>
                    <td class="id-cell"><%=rowItem.get("id")%></td>
                    <td class="name-cell"><%=rowItem.get("username")%></td>
                    <td class="email-cell"><%=rowItem.get("email").isEmpty() ? "&#8212;" : rowItem.get("email")%></td>
                    <td class="pass-cell"><%=passShow%></td>
                    <td class="center-cell">
                        <%if (isActive) {%>
                            <span class="pill-status pill-active">&#9679; Hoạt động</span>
                        <%} else {%>
                            <span class="pill-status pill-locked">&#9679; Đã khóa</span>
                        <%}%>
                    </td>
                    <td class="date-cell"><%=rowItem.get("created_at")%></td>
                    <td>
                        <div class="actions">
                            <button class="btn-row btn-edit"
                                onclick="openEdit('<%=rowItem.get("id")%>','<%=userSafe%>','<%=emailSafe%>','<%=passSafe%>')">
                                &#9998; Sửa
                            </button>
                            <a href="customers.jsp?lock=<%=rowItem.get("id")%>" style="text-decoration:none;">
                                <button class="btn-row btn-lock">
                                    <%=isActive ? "&#128274; Khóa" : "&#128275; Mở"%>
                                </button>
                            </a>
                            <button class="btn-row btn-delete"
                                onclick="askDelete(<%=rowItem.get("id")%>)">
                                &#10005; Xóa
                            </button>
                        </div>
                    </td>
                </tr>
            <%
                }
            }
            %>
            </tbody>
        </table>
    </div>
</div>

<script>
var _deleteId = null;

function openAdd()   { document.getElementById('addPopup').style.display  = 'flex'; }
function closeAdd()  { document.getElementById('addPopup').style.display  = 'none'; }
function closeEdit() { document.getElementById('editPopup').style.display = 'none'; }
function closeConfirm() {
    document.getElementById('confirmPopup').style.display = 'none';
    _deleteId = null;
}

function openEdit(id, user, email, pass) {
    document.getElementById('edit_id').value       = id;
    document.getElementById('edit_username').value = user;
    document.getElementById('edit_email').value    = email;
    document.getElementById('edit_password').value = pass;
    document.getElementById('editPopup').style.display = 'flex';
}

function askDelete(id) {
    _deleteId = id;
    document.getElementById('confirmPopup').style.display = 'flex';
}

document.getElementById('confirmDeleteBtn').addEventListener('click', function() {
    if (_deleteId !== null) {
        window.location.href = 'customers.jsp?delete=' + _deleteId;
    }
});

document.querySelectorAll('.popup').forEach(function(p) {
    p.addEventListener('click', function(e) {
        if (e.target === p) { p.style.display = 'none'; _deleteId = null; }
    });
});

<%if (errorMessage != null) {%>
window.addEventListener('load', function() {
    var box = document.getElementById('toastBox');
    document.getElementById('toastMsg').textContent = '<%=errorMessage.replace("'", "\\'")%>';
    box.style.display = 'flex';
    setTimeout(function() { box.style.display = 'none'; }, 4500);
});
<%}%>
</script>

</body>
</html>
