<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>

<jsp:include page="menu.jsp"/>

<%
request.setCharacterEncoding("UTF-8");
Connection conn = DBConnection.getConnection();

/* THÊM */
if(request.getParameter("them") != null){
    int sanpham = Integer.parseInt(request.getParameter("sanpham_id"));
    int size    = Integer.parseInt(request.getParameter("size_id"));
    int mau     = Integer.parseInt(request.getParameter("mau_id"));
    int soluong = Integer.parseInt(request.getParameter("soluong"));
    PreparedStatement ps = conn.prepareStatement(
        "INSERT INTO sanpham_chitiet(sanpham_id,size_id,mau_id,soluong) VALUES(?,?,?,?)");
    ps.setInt(1,sanpham); ps.setInt(2,size); ps.setInt(3,mau); ps.setInt(4,soluong);
    ps.executeUpdate(); ps.close();
    response.sendRedirect("product_detail.jsp"); return;
}

/* SỬA */
if(request.getParameter("sua") != null){
    int id      = Integer.parseInt(request.getParameter("id"));
    int sanpham = Integer.parseInt(request.getParameter("sanpham_id"));
    int size    = Integer.parseInt(request.getParameter("size_id"));
    int mau     = Integer.parseInt(request.getParameter("mau_id"));
    int soluong = Integer.parseInt(request.getParameter("soluong"));
    PreparedStatement ps = conn.prepareStatement(
        "UPDATE sanpham_chitiet SET sanpham_id=?,size_id=?,mau_id=?,soluong=? WHERE id=?");
    ps.setInt(1,sanpham); ps.setInt(2,size); ps.setInt(3,mau); ps.setInt(4,soluong); ps.setInt(5,id);
    ps.executeUpdate(); ps.close();
    response.sendRedirect("product_detail.jsp"); return;
}

/* XOÁ */
if(request.getParameter("xoa") != null){
    int id = Integer.parseInt(request.getParameter("xoa"));
    PreparedStatement ps = conn.prepareStatement("DELETE FROM sanpham_chitiet WHERE id=?");
    ps.setInt(1,id); ps.executeUpdate(); ps.close();
    response.sendRedirect("product_detail.jsp"); return;
}
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Chi tiết sản phẩm — VennShop</title>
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

/* Prism accent line */
.prism-accent {
    position: fixed; top: 0; left: 260px; right: 0; height: 1px;
    background: linear-gradient(90deg, transparent, rgba(0,140,255,0.5),
                rgba(30,100,255,0.38), rgba(0,180,255,0.28), transparent);
    z-index: 2; pointer-events: none;
}

/* ============================================================
   LAYOUT
   ============================================================ */
.content {
    margin-left: 260px;
    padding: 36px 40px;
    position: relative; z-index: 1;
}

.page-header   { margin-bottom: 28px; }
.page-title    { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub      { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* ============================================================
   ADD FORM CARD
   ============================================================ */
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
    display: flex; align-items: center; gap: 12px; flex-wrap: wrap;
}
.add-row-label {
    font-size: 11px; font-weight: 500;
    color: rgba(255,255,255,0.35);
    text-transform: uppercase; letter-spacing: 0.07em;
    margin-bottom: 6px; display: block;
}
.field-wrap { display: flex; flex-direction: column; }

/* ============================================================
   GLASS INPUTS & SELECTS
   ============================================================ */
.glass-input, .glass-select {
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
    -webkit-appearance: none; appearance: none;
}
.glass-input::placeholder { color: rgba(255,255,255,0.25); }
.glass-input:focus, .glass-select:focus {
    background: rgba(255,255,255,0.10);
    border-color: rgba(0,140,255,0.45);
    box-shadow: 0 0 0 3px rgba(0,120,255,0.12), inset 0 1px 0 rgba(255,255,255,0.10);
}
.glass-select { cursor: pointer; min-width: 160px; }
.glass-select option { background: #001433; color: #e8f0fe; }
.glass-input[type=number] { width: 110px; }

/* ============================================================
   BUTTONS
   ============================================================ */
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

/* ============================================================
   TABLE CARD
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

/* Pills */
.pill {
    display: inline-block;
    padding: 3px 10px; border-radius: 20px;
    font-size: 12px; font-weight: 500;
}
.pill-size {
    background: rgba(0,120,255,0.14);
    color: #70b8ff;
    border: 1px solid rgba(0,120,255,0.22);
}
.pill-color {
    background: rgba(80,200,160,0.13);
    color: #60d4b0;
    border: 1px solid rgba(80,200,160,0.22);
}
.qty-cell { font-weight: 600; color: #a8ffcd; }

.actions { display: flex; justify-content: center; gap: 8px; }

/* ============================================================
   POPUP / MODAL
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
    width: 460px;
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
    -webkit-appearance: none; appearance: none;
}
.form-field::placeholder { color: rgba(255,255,255,0.22); }
.form-field:focus {
    background: rgba(255,255,255,0.10);
    border-color: rgba(0,140,255,0.45);
    box-shadow: 0 0 0 3px rgba(0,120,255,0.12);
}
.form-field option { background: #001433; }
.form-grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }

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
function openEdit(id,sp,size,mau,sl){
    document.getElementById("editPopup").style.display="flex";
    document.getElementById("eid").value=id;
    document.getElementById("esanpham").value=sp;
    document.getElementById("esize").value=size;
    document.getElementById("emau").value=mau;
    document.getElementById("esoluong").value=sl;
}
function closeEdit(){
    document.getElementById("editPopup").style.display="none";
}
document.addEventListener('DOMContentLoaded',function(){
    var m=document.getElementById("editPopup");
    if(m) m.addEventListener('click',function(e){ if(e.target===m) closeEdit(); });
});
</script>
</head>

<body>
<div class="prism-accent"></div>

<div class="content">

    <!-- PAGE HEADER -->
    <div class="page-header">
        <div class="page-title">Chi tiết sản phẩm</div>
        <div class="page-sub">Quản lý biến thể theo size và màu sắc</div>
    </div>

    <!-- ADD FORM CARD -->
    <div class="add-card">
        <div class="add-card-title">＋ Thêm biến thể mới</div>
        <form method="post">
            <div class="add-row">

                <div class="field-wrap">
                    <span class="add-row-label">Sản phẩm</span>
                    <select class="glass-select" name="sanpham_id">
                    <%
                    PreparedStatement ps1 = conn.prepareStatement("SELECT * FROM sanpham");
                    ResultSet rs1 = ps1.executeQuery();
                    while(rs1.next()){ %>
                        <option value="<%=rs1.getInt("id")%>"><%=rs1.getString("tensp")%></option>
                    <% } %>
                    </select>
                </div>

                <div class="field-wrap">
                    <span class="add-row-label">Size</span>
                    <select class="glass-select" name="size_id">
                    <%
                    PreparedStatement ps2 = conn.prepareStatement("SELECT * FROM size");
                    ResultSet rs2 = ps2.executeQuery();
                    while(rs2.next()){ %>
                        <option value="<%=rs2.getInt("id")%>"><%=rs2.getString("ten_size")%></option>
                    <% } %>
                    </select>
                </div>

                <div class="field-wrap">
                    <span class="add-row-label">Màu sắc</span>
                    <select class="glass-select" name="mau_id">
                    <%
                    PreparedStatement ps3 = conn.prepareStatement("SELECT * FROM mau");
                    ResultSet rs3 = ps3.executeQuery();
                    while(rs3.next()){ %>
                        <option value="<%=rs3.getInt("id")%>"><%=rs3.getString("ten_mau")%></option>
                    <% } %>
                    </select>
                </div>

                <div class="field-wrap">
                    <span class="add-row-label">Số lượng</span>
                    <input class="glass-input" type="number" name="soluong" placeholder="0" min="1" required>
                </div>

                <button class="glass-btn btn-add" name="them" type="submit">
                    ＋ Thêm
                </button>

            </div>
        </form>
    </div>

    <!-- TABLE CARD -->
    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th style="width:70px;">ID</th>
                    <th>Sản phẩm</th>
                    <th>Size</th>
                    <th>Màu sắc</th>
                    <th>Số lượng</th>
                    <th style="width:160px; text-align:center;">Hành động</th>
                </tr>
            </thead>
            <tbody>
            <%
            PreparedStatement ps = conn.prepareStatement(
                "SELECT spct.id, sp.id as sanpham_id, sp.tensp, " +
                "s.id as size_id, s.ten_size, m.id as mau_id, m.ten_mau, spct.soluong " +
                "FROM sanpham_chitiet spct " +
                "JOIN sanpham sp ON spct.sanpham_id=sp.id " +
                "JOIN size s ON spct.size_id=s.id " +
                "JOIN mau m ON spct.mau_id=m.id");
            ResultSet rs = ps.executeQuery();
            boolean hasRows = false;
            while(rs.next()){
                hasRows = true;
            %>
            <tr>
                <td class="id-cell">#<%=rs.getInt("id")%></td>
                <td class="name-cell"><%=rs.getString("tensp")%></td>
                <td><span class="pill pill-size"><%=rs.getString("ten_size")%></span></td>
                <td><span class="pill pill-color"><%=rs.getString("ten_mau")%></span></td>
                <td class="qty-cell"><%=rs.getInt("soluong")%></td>
                <td>
                    <div class="actions">
                        <button class="glass-btn btn-edit"
                            onclick="openEdit(
                                '<%=rs.getInt("id")%>',
                                '<%=rs.getInt("sanpham_id")%>',
                                '<%=rs.getInt("size_id")%>',
                                '<%=rs.getInt("mau_id")%>',
                                '<%=rs.getInt("soluong")%>')">
                            ✎ Sửa
                        </button>
                        <a class="glass-btn btn-delete"
                           href="product_detail.jsp?xoa=<%=rs.getInt("id")%>"
                           onclick="return confirm('Xác nhận xóa biến thể này?')">
                            ✕ Xóa
                        </a>
                    </div>
                </td>
            </tr>
            <% } %>
            <% if(!hasRows){ %>
            <tr>
                <td colspan="6" style="text-align:center;padding:50px 20px;color:rgba(255,255,255,0.28);font-size:14px;">
                    Chưa có biến thể nào
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>

</div><!-- /.content -->


<!-- ====================================================
     POPUP: SỬA CHI TIẾT
     ==================================================== -->
<div class="popup" id="editPopup">
    <div class="popup-box">
        <div class="popup-title">
            ✎ Chỉnh sửa biến thể
            <div class="popup-close" onclick="closeEdit()">✕</div>
        </div>
        <form method="post">
            <input type="hidden" name="sua" value="1">
            <input type="hidden" id="eid" name="id">

            <div class="form-row">
                <label class="form-label">Sản phẩm</label>
                <select class="form-field" id="esanpham" name="sanpham_id">
                <%
                PreparedStatement ps4 = conn.prepareStatement("SELECT * FROM sanpham");
                ResultSet rs4 = ps4.executeQuery();
                while(rs4.next()){ %>
                    <option value="<%=rs4.getInt("id")%>"><%=rs4.getString("tensp")%></option>
                <% } %>
                </select>
            </div>

            <div class="form-grid-2">
                <div class="form-row">
                    <label class="form-label">Size</label>
                    <select class="form-field" id="esize" name="size_id">
                    <%
                    PreparedStatement ps5 = conn.prepareStatement("SELECT * FROM size");
                    ResultSet rs5 = ps5.executeQuery();
                    while(rs5.next()){ %>
                        <option value="<%=rs5.getInt("id")%>"><%=rs5.getString("ten_size")%></option>
                    <% } %>
                    </select>
                </div>
                <div class="form-row">
                    <label class="form-label">Màu sắc</label>
                    <select class="form-field" id="emau" name="mau_id">
                    <%
                    PreparedStatement ps6 = conn.prepareStatement("SELECT * FROM mau");
                    ResultSet rs6 = ps6.executeQuery();
                    while(rs6.next()){ %>
                        <option value="<%=rs6.getInt("id")%>"><%=rs6.getString("ten_mau")%></option>
                    <% } %>
                    </select>
                </div>
            </div>

            <div class="form-row">
                <label class="form-label">Số lượng</label>
                <input class="form-field" type="number" id="esoluong" name="soluong" min="1">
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
