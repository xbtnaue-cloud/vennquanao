<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>

<jsp:include page="menu.jsp"/>

<%
request.setCharacterEncoding("UTF-8");
Connection conn = DBConnection.getConnection();

/* THÊM */
if(request.getParameter("them") != null){
    String size = request.getParameter("ten_size");
    PreparedStatement ps = conn.prepareStatement(
        "INSERT INTO size(ten_size) VALUES(?)");
    ps.setString(1, size);
    ps.executeUpdate(); ps.close();
    response.sendRedirect("size.jsp"); return;
}

/* SỬA */
if(request.getParameter("sua") != null){
    int id = Integer.parseInt(request.getParameter("id"));
    String size = request.getParameter("ten_size");
    PreparedStatement ps = conn.prepareStatement(
        "UPDATE size SET ten_size=? WHERE id=?");
    ps.setString(1, size); ps.setInt(2, id);
    ps.executeUpdate(); ps.close();
    response.sendRedirect("size.jsp"); return;
}

/* XOÁ */
if(request.getParameter("xoa") != null){
    int id = Integer.parseInt(request.getParameter("xoa"));
    PreparedStatement ps = conn.prepareStatement("DELETE FROM size WHERE id=?");
    ps.setInt(1, id); ps.executeUpdate(); ps.close();
    response.sendRedirect("size.jsp"); return;
}
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Quản lý Size — VennShop</title>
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

/* LAYOUT */
.content {
    margin-left: 260px;
    padding: 36px 40px;
    position: relative; z-index: 1;
}

.page-header   { margin-bottom: 28px; }
.page-title    { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub      { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* ADD CARD */
.add-card {
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(28px) saturate(160%);
    -webkit-backdrop-filter: blur(28px) saturate(160%);
    border: 1px solid rgba(255,255,255,0.10);
    border-radius: 20px;
    padding: 24px 28px;
    margin-bottom: 24px;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.10), 0 16px 48px rgba(0,0,0,0.2);
}
.add-card-title {
    font-size: 13px; font-weight: 500;
    color: rgba(255,255,255,0.38);
    text-transform: uppercase; letter-spacing: 0.08em;
    margin-bottom: 18px;
}
.add-row {
    display: flex; align-items: flex-end; gap: 12px; flex-wrap: wrap;
}
.add-row-label {
    font-size: 11px; font-weight: 500;
    color: rgba(255,255,255,0.35);
    text-transform: uppercase; letter-spacing: 0.07em;
    margin-bottom: 6px; display: block;
}
.field-wrap { display: flex; flex-direction: column; }

/* GLASS INPUT */
.glass-input {
    padding: 10px 16px;
    border-radius: 12px;
    background: rgba(255,255,255,0.06);
    border: 1px solid rgba(255,255,255,0.11);
    backdrop-filter: blur(16px);
    -webkit-backdrop-filter: blur(16px);
    color: #e8f0fe;
    font-size: 13.5px;
    font-family: 'Outfit', sans-serif;
    outline: none;
    transition: all 0.2s;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.07);
}
.glass-input::placeholder { color: rgba(255,255,255,0.25); }
.glass-input:focus {
    background: rgba(255,255,255,0.10);
    border-color: rgba(0,140,255,0.45);
    box-shadow: 0 0 0 3px rgba(0,120,255,0.12), inset 0 1px 0 rgba(255,255,255,0.10);
}

/* SEARCH */
.search-wrap {
    display: flex; align-items: center; gap: 10px;
    margin-bottom: 18px; flex-wrap: wrap;
}
.search-wrap .glass-input { min-width: 260px; }

/* BUTTONS */
.glass-btn {
    padding: 10px 20px;
    border-radius: 12px;
    border: 1px solid rgba(255,255,255,0.13);
    background: rgba(255,255,255,0.07);
    backdrop-filter: blur(16px);
    color: #fff;
    font-size: 13.5px; font-weight: 500;
    font-family: 'Outfit', sans-serif;
    cursor: pointer;
    transition: all 0.2s;
    white-space: nowrap;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.12), 0 4px 16px rgba(0,0,0,0.18);
    text-decoration: none;
    display: inline-flex; align-items: center; gap: 6px;
    align-self: flex-end;
}
.glass-btn:hover { transform: translateY(-1px); background: rgba(255,255,255,0.12); }

.btn-add {
    background: linear-gradient(135deg, rgba(0,120,255,0.38), rgba(0,60,200,0.30)) !important;
    border-color: rgba(0,140,255,0.28) !important;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.16), 0 4px 20px rgba(0,80,255,0.2) !important;
}
.btn-add:hover { background: linear-gradient(135deg, rgba(0,140,255,0.52), rgba(0,80,220,0.42)) !important; }

.btn-edit {
    background: rgba(0,120,255,0.14) !important;
    border-color: rgba(0,120,255,0.28) !important;
    color: #60b0ff !important;
    padding: 7px 14px !important; font-size: 12.5px !important;
    border-radius: 10px !important;
}
.btn-edit:hover { background: rgba(0,120,255,0.28) !important; }

.btn-delete {
    background: rgba(255,60,60,0.12) !important;
    border-color: rgba(255,80,80,0.22) !important;
    color: #ff7070 !important;
    padding: 7px 14px !important; font-size: 12.5px !important;
    border-radius: 10px !important;
}
.btn-delete:hover { background: rgba(255,60,60,0.26) !important; }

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
    padding: 13px 18px;
    font-size: 11px; font-weight: 500;
    letter-spacing: 0.08em; text-transform: uppercase;
    color: rgba(255,255,255,0.36);
    text-align: left;
}
th:last-child { text-align: center; }
td {
    padding: 14px 18px;
    font-size: 13.5px;
    color: rgba(255,255,255,0.78);
    border-bottom: 1px solid rgba(255,255,255,0.05);
    vertical-align: middle;
}
tr:last-child td { border-bottom: none; }
tbody tr { transition: background 0.15s; }
tbody tr:hover { background: rgba(255,255,255,0.04); }

.id-cell   { color: rgba(255,255,255,0.28); font-size: 12px; }
.name-cell { font-weight: 500; color: #fff; }

.pill {
    display: inline-block;
    padding: 3px 12px; border-radius: 20px;
    font-size: 12px; font-weight: 500;
}
.pill-size {
    background: rgba(0,120,255,0.14);
    color: #70b8ff;
    border: 1px solid rgba(0,120,255,0.22);
}

.actions { display: flex; justify-content: center; gap: 8px; }

/* POPUP */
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
    background: rgba(0,10,30,0.78);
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
    margin-bottom: 24px;
    display: flex; align-items: center; justify-content: space-between;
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

.form-row { margin-bottom: 16px; }
.form-label {
    display: block;
    font-size: 11px; font-weight: 500;
    color: rgba(255,255,255,0.36);
    text-transform: uppercase; letter-spacing: 0.07em;
    margin-bottom: 7px;
}
.form-field {
    width: 100%;
    padding: 10px 14px;
    background: rgba(255,255,255,0.06);
    border: 1px solid rgba(255,255,255,0.10);
    border-radius: 12px;
    color: #e8f0fe; font-size: 13.5px;
    font-family: 'Outfit', sans-serif;
    outline: none; transition: all 0.2s;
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
    flex: 1; padding: 11px; border-radius: 14px;
    border: 1px solid rgba(0,140,255,0.25);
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
    cursor: pointer; font-family: 'Outfit', sans-serif; transition: all 0.2s;
}
.btn-cancel:hover { background: rgba(255,255,255,0.12); color: rgba(255,255,255,0.8); }
</style>

<script>
function openEdit(id, tenSize){
    document.getElementById("editPopup").style.display = "flex";
    document.getElementById("eid").value = id;
    document.getElementById("esize").value = tenSize;
}
function closeEdit(){
    document.getElementById("editPopup").style.display = "none";
}
document.addEventListener('DOMContentLoaded', function(){
    var m = document.getElementById("editPopup");
    if(m) m.addEventListener('click', function(e){ if(e.target === m) closeEdit(); });
});
</script>
</head>

<body>
<div class="prism-accent"></div>

<div class="content">

    <div class="page-header">
        <div class="page-title">Quản lý Size</div>
        <div class="page-sub">Danh sách kích cỡ sản phẩm</div>
    </div>

    <!-- ADD + SEARCH CARD -->
    <div class="add-card">
        <div class="add-card-title">＋ Thêm size mới</div>
        <div style="display:flex; align-items:flex-end; gap:20px; flex-wrap:wrap; justify-content:space-between;">

            <!-- Form thêm (POST) -->
            <form method="post" style="display:flex; align-items:flex-end; gap:12px; flex-wrap:wrap;">
                <div class="field-wrap">
                    <span class="add-row-label">Tên size</span>
                    <input class="glass-input" type="text" name="ten_size"
                        placeholder="VD: S, M, L, XL, 38, 40..." required
                        style="min-width:220px;">
                </div>
                <button class="glass-btn btn-add" name="them" type="submit">
                    ＋ Thêm
                </button>
            </form>

            <!-- Form tìm kiếm (GET) -->
            <form method="get" style="display:flex; align-items:flex-end; gap:10px; flex-wrap:wrap;">
                <div class="field-wrap">
                    <span class="add-row-label">Tìm kiếm</span>
                    <input class="glass-input" type="text" name="search"
                        value="<%=request.getParameter("search") != null ? request.getParameter("search") : ""%>"
                        placeholder="Tìm kiếm size..."
                        style="min-width:200px;">
                </div>
                <button class="glass-btn" type="submit" style="align-self:flex-end;">Tìm kiếm</button>
                <% if(request.getParameter("search") != null && !request.getParameter("search").isEmpty()){ %>
                <a class="glass-btn" href="size.jsp" style="align-self:flex-end;">✕ Xoá lọc</a>
                <% } %>
            </form>

        </div>
    </div>

    <!-- TABLE -->
    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th style="width:80px;">ID</th>
                    <th>Tên Size</th>
                    <th style="width:180px; text-align:center;">Hành động</th>
                </tr>
            </thead>
            <tbody>
            <%
            String search = request.getParameter("search");
            PreparedStatement ps;
            if(search != null && !search.trim().isEmpty()){
                ps = conn.prepareStatement("SELECT * FROM size WHERE ten_size LIKE ? ORDER BY id");
                ps.setString(1, "%" + search.trim() + "%");
            } else {
                ps = conn.prepareStatement("SELECT * FROM size ORDER BY id");
            }
            ResultSet rs = ps.executeQuery();
            boolean hasRows = false;
            while(rs.next()){
                hasRows = true;
            %>
            <tr>
                <td class="id-cell">#<%=rs.getInt("id")%></td>
                <td class="name-cell">
                    <span class="pill pill-size"><%=rs.getString("ten_size")%></span>
                </td>
                <td>
                    <div class="actions">
                        <button class="glass-btn btn-edit"
                            onclick="openEdit('<%=rs.getInt("id")%>','<%=rs.getString("ten_size")%>')">
                            ✎ Sửa
                        </button>
                        <a class="glass-btn btn-delete"
                           href="size.jsp?xoa=<%=rs.getInt("id")%>"
                           onclick="return confirm('Xác nhận xóa size này?')">
                            ✕ Xóa
                        </a>
                    </div>
                </td>
            </tr>
            <% } %>
            <% if(!hasRows){ %>
            <tr>
                <td colspan="3" style="text-align:center;padding:50px 20px;color:rgba(255,255,255,0.28);font-size:14px;">
                    Chưa có size nào
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>

</div><!-- /.content -->


<!-- POPUP SỬA -->
<div class="popup" id="editPopup">
    <div class="popup-box">
        <div class="popup-title">
            ✎ Chỉnh sửa Size
            <div class="popup-close" onclick="closeEdit()">✕</div>
        </div>
        <form method="post">
            <input type="hidden" name="sua" value="1">
            <input type="hidden" id="eid" name="id">

            <div class="form-row">
                <label class="form-label">Tên size</label>
                <input class="form-field" type="text" id="esize" name="ten_size"
                    placeholder="Nhập tên size..." required>
            </div>

            <div class="modal-actions">
                <button type="submit" class="btn-save">Cập nhật</button>
                <button type="button" class="btn-cancel" onclick="closeEdit()">Hủy</button>
            </div>
        </form>
    </div>
</div>

</body>
</html>
