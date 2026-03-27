<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection" %>
<%
request.setCharacterEncoding("UTF-8");
%>

<jsp:include page="menu.jsp"/>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Quản lý danh mục — VennShop</title>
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

/* Top accent */
.prism-accent {
    position: fixed; top: 0; left: 260px; right: 0; height: 1px;
    background: linear-gradient(90deg, transparent, rgba(0,140,255,0.5),
                rgba(30,100,255,0.38), rgba(0,180,255,0.28), transparent);
    z-index: 2; pointer-events: none;
}

/* ============================================================
   MAIN CONTENT
   ============================================================ */
.content {
    margin-left: 260px;
    padding: 36px 40px;
    position: relative;
    z-index: 1;
}

/* ============================================================
   PAGE HEADER
   ============================================================ */
.page-header {
    margin-bottom: 28px;
}
.page-title { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub   { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* ============================================================
   TOOLBAR
   ============================================================ */
.toolbar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 16px;
    margin-bottom: 24px;
    flex-wrap: wrap;
}

/* ============================================================
   GLASS INPUT + BUTTON
   ============================================================ */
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

/* ============================================================
   STAT ROW
   ============================================================ */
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

/* ============================================================
   GLASS TABLE CARD
   ============================================================ */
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

.id-cell  { color: rgba(255,255,255,0.28); font-size: 12px; }
.cat-name { font-weight: 500; color: #fff; }
.cat-badge {
    display: inline-flex; align-items: center; gap: 6px;
}
.cat-dot {
    width: 8px; height: 8px; border-radius: 50%;
    background: linear-gradient(135deg, #0078ff, #00b4ff);
    flex-shrink: 0;
}
.actions { display: flex; justify-content: center; gap: 8px; }

/* ============================================================
   EMPTY STATE
   ============================================================ */
.empty-state {
    text-align: center;
    padding: 60px 20px;
    color: rgba(255,255,255,0.3);
}
.empty-icon { font-size: 40px; margin-bottom: 12px; opacity: 0.4; }
.empty-text { font-size: 14px; }

/* ============================================================
   MODAL
   ============================================================ */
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
    width: 400px;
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
.popup-title {
    font-size: 17px; font-weight: 600; color: #fff;
    margin-bottom: 22px;
    display: flex; align-items: center; justify-content: space-between;
}
.popup-close {
    width: 28px; height: 28px; border-radius: 50%;
    background: rgba(255,255,255,0.07);
    border: 1px solid rgba(255,255,255,0.12);
    color: rgba(255,255,255,0.45);
    display: flex; align-items: center; justify-content: center;
    cursor: pointer; font-size: 13px;
    transition: all 0.15s;
}
.popup-close:hover { background: rgba(255,80,80,0.18); color: #ff7070; border-color: rgba(255,80,80,0.25); }

.form-label {
    display: block;
    font-size: 11px; font-weight: 500;
    color: rgba(255,255,255,0.36);
    text-transform: uppercase; letter-spacing: 0.07em;
    margin-bottom: 8px;
}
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
.modal-actions {
    display: flex; gap: 10px;
    margin-top: 24px; padding-top: 20px;
    border-top: 1px solid rgba(255,255,255,0.07);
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
.btn-cancel {
    padding: 11px 20px; border-radius: 14px;
    background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.10);
    color: rgba(255,255,255,0.45); font-size: 14px;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    transition: all 0.2s;
}
.btn-cancel:hover { background: rgba(255,255,255,0.12); color: rgba(255,255,255,0.8); }
</style>

<script>
function openEdit(id, ten) {
    document.getElementById("editModal").style.display = "flex";
    document.getElementById("edit_id").value  = id;
    document.getElementById("edit_ten").value = ten;
}
function closeEdit() {
    document.getElementById("editModal").style.display = "none";
}
document.addEventListener('DOMContentLoaded', function() {
    var m = document.getElementById("editModal");
    if(m) m.addEventListener('click', function(e){ if(e.target===m) closeEdit(); });
});
</script>
</head>

<body>
<div class="prism-accent"></div>

<div class="content">

    <!-- PAGE HEADER -->
    <div class="page-header">
        <div class="page-title">Quản lý danh mục</div>
        <div class="page-sub">Phân loại sản phẩm trong hệ thống</div>
    </div>

    <%
    Connection conn = DBConnection.getConnection();

    /* THÊM */
    if(request.getParameter("them") != null) {
        String ten = request.getParameter("tendanhmuc");
        PreparedStatement ps = conn.prepareStatement("INSERT INTO danhmuc(tendanhmuc) VALUES(?)");
        ps.setString(1, ten);
        ps.executeUpdate();
        response.sendRedirect("danhmuc.jsp");
        return;
    }

    /* XÓA */
    if(request.getParameter("xoa") != null) {
        int id = Integer.parseInt(request.getParameter("xoa"));
        PreparedStatement ps = conn.prepareStatement("DELETE FROM danhmuc WHERE id=?");
        ps.setInt(1, id);
        ps.executeUpdate();
    }

    /* SỬA */
    if(request.getParameter("sua") != null) {
        int id = Integer.parseInt(request.getParameter("id"));
        String ten = request.getParameter("tendanhmuc");
        PreparedStatement ps = conn.prepareStatement("UPDATE danhmuc SET tendanhmuc=? WHERE id=?");
        ps.setString(1, ten);
        ps.setInt(2, id);
        ps.executeUpdate();
        response.sendRedirect("danhmuc.jsp");
        return;
    }

    /* ĐẾM TỔNG */
    ResultSet rsTotal = conn.createStatement().executeQuery("SELECT COUNT(*) as total FROM danhmuc");
    int total = 0; if(rsTotal.next()) total = rsTotal.getInt("total");

    String search = request.getParameter("search");
    PreparedStatement ps;
    if(search != null && !search.trim().equals("")) {
        ps = conn.prepareStatement("SELECT * FROM danhmuc WHERE tendanhmuc LIKE ?");
        ps.setString(1, "%" + search + "%");
    } else {
        ps = conn.prepareStatement("SELECT * FROM danhmuc ORDER BY id ASC");
    }
    ResultSet rs = ps.executeQuery();
    %>

    <!-- STAT CARDS -->
    

    <!-- TOOLBAR -->
    <div class="toolbar">
        <!-- ADD FORM -->
        <form method="post" class="form-inline">
            <input class="glass-input"
                   type="text"
                   name="tendanhmuc"
                   placeholder="Tên danh mục mới..."
                   required>
            <button class="glass-btn btn-add" type="submit" name="them">
                ＋ Thêm
            </button>
        </form>

        <!-- SEARCH FORM -->
        <form method="get" class="form-inline">
            <input class="glass-input"
                   type="text"
                   name="search"
                   placeholder="Tìm danh mục..."
                   value="<%=search != null ? search : ""%>">
            <button class="glass-btn btn-search" type="submit">
                ⌕ Tìm
            </button>
            <% if(search != null && !search.trim().equals("")) { %>
            <a class="glass-btn" href="danhmuc.jsp">✕ Xóa lọc</a>
            <% } %>
        </form>
    </div>

    <!-- TABLE CARD -->
    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th style="width:80px;">ID</th>
                    <th>Tên danh mục</th>
                    <th style="width:180px; text-align:center;">Hành động</th>
                </tr>
            </thead>
            <tbody>
            <%
            boolean hasRows = false;
            while(rs.next()) {
                hasRows = true;
            %>
            <tr>
                <td class="id-cell">#<%=rs.getInt("id")%></td>
                <td>
                    <div class="cat-badge">
                        <span class="cat-dot"></span>
                        <span class="cat-name"><%=rs.getString("tendanhmuc")%></span>
                    </div>
                </td>
                <td>
                    <div class="actions">
                        <button class="glass-btn btn-edit"
                            onclick="openEdit(<%=rs.getInt("id")%>,'<%=rs.getString("tendanhmuc").replace("'","\\'")%>')">
                            ✎ Sửa
                        </button>
                        <a class="glass-btn btn-delete"
                           href="danhmuc.jsp?xoa=<%=rs.getInt("id")%>"
                           onclick="return confirm('Xác nhận xóa danh mục «<%=rs.getString("tendanhmuc")%>»?')">
                            ✕ Xóa
                        </a>
                    </div>
                </td>
            </tr>
            <% } %>
            <% if(!hasRows) { %>
            <tr>
                <td colspan="3">
                    <div class="empty-state">
                        <div class="empty-icon">◈</div>
                        <div class="empty-text">Không tìm thấy danh mục nào</div>
                    </div>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>

</div><!-- /.content -->


<!-- ====================================================
     MODAL: SỬA DANH MỤC
     ==================================================== -->
<div id="editModal" class="popup">
    <div class="popup-box">
        <div class="popup-title">
            ✎ Chỉnh sửa danh mục
            <div class="popup-close" onclick="closeEdit()">✕</div>
        </div>
        <form method="post">
            <input type="hidden" name="id" id="edit_id">
            <label class="form-label">Tên danh mục</label>
            <input class="form-field"
                   type="text"
                   name="tendanhmuc"
                   id="edit_ten"
                   placeholder="Nhập tên mới...">
            <div class="modal-actions">
                <button type="submit" name="sua" class="btn-save">Lưu thay đổi</button>
                <button type="button" class="btn-cancel" onclick="closeEdit()">Hủy</button>
            </div>
        </form>
    </div>
</div>

</body>
</html>
