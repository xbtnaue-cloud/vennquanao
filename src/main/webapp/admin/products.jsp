<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>

<jsp:include page="menu.jsp"/>

<%
request.setCharacterEncoding("UTF-8");

Connection conn=null;
PreparedStatement ps=null;

/* THÊM */
if("add".equals(request.getParameter("action"))){
    conn=DBConnection.getConnection();
    String sql="INSERT INTO sanpham(tensp,gia,mota,hinhanh,danhmuc_id,soluong) VALUES(?,?,?,?,?,?)";
    ps=conn.prepareStatement(sql);
    ps.setString(1,request.getParameter("tensp"));
    ps.setString(2,request.getParameter("gia"));
    ps.setString(3,request.getParameter("mota"));
    ps.setString(4,request.getParameter("hinhanh"));
    ps.setString(5,request.getParameter("danhmuc"));
    ps.setString(6,request.getParameter("soluong"));
    ps.executeUpdate();
    response.sendRedirect("products.jsp");
    return;
}

/* UPDATE */
if("update".equals(request.getParameter("action"))){
    conn=DBConnection.getConnection();
    String sql="UPDATE sanpham SET tensp=?,gia=?,mota=?,hinhanh=?,danhmuc_id=?,soluong=? WHERE id=?";
    ps=conn.prepareStatement(sql);
    ps.setString(1,request.getParameter("tensp"));
    ps.setString(2,request.getParameter("gia"));
    ps.setString(3,request.getParameter("mota"));
    ps.setString(4,request.getParameter("hinhanh"));
    ps.setString(5,request.getParameter("danhmuc"));
    ps.setString(6,request.getParameter("soluong"));
    ps.setString(7,request.getParameter("id"));
    ps.executeUpdate();
    response.sendRedirect("products.jsp");
    return;
}

/* DELETE */
if(request.getParameter("delete")!=null){
    conn=DBConnection.getConnection();
    int id=Integer.parseInt(request.getParameter("delete"));
    PreparedStatement ps1=conn.prepareStatement("DELETE FROM giohang WHERE sanpham_id=?");
    ps1.setInt(1,id); ps1.executeUpdate();
    PreparedStatement ps2=conn.prepareStatement("DELETE FROM chitietdonhang WHERE sanpham_id=?");
    ps2.setInt(1,id); ps2.executeUpdate();
    PreparedStatement ps3=conn.prepareStatement("DELETE FROM sanpham WHERE id=?");
    ps3.setInt(1,id); ps3.executeUpdate();
    response.sendRedirect("products.jsp");
    return;
}
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Quản lý sản phẩm — VennShop</title>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600&display=swap" rel="stylesheet">
<style>
/* ============================================================
   RESET & BASE
   ============================================================ */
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

/* Prismatic mesh overlay */
body::before {
    content: '';
    position: fixed; inset: 0; pointer-events: none; z-index: 0;
    background-image:
        repeating-linear-gradient(45deg,  rgba(255,255,255,0.012) 0px, rgba(255,255,255,0.012) 1px, transparent 1px, transparent 8px),
        repeating-linear-gradient(-45deg, rgba(255,255,255,0.008) 0px, rgba(255,255,255,0.008) 1px, transparent 1px, transparent 12px);
}

/* ============================================================
   SIDEBAR — inherited from menu.jsp, style override here
   ============================================================ */
/* If your menu.jsp renders a sidebar, target its wrapper below.
   Adjust the selector to match your actual menu markup. */
.sidebar, #sidebar, nav.side-menu {
    position: fixed;
    left: 0; top: 0; bottom: 0;
    width: 260px;
    background: rgba(255,255,255,0.04);
    backdrop-filter: blur(32px) saturate(180%);
    -webkit-backdrop-filter: blur(32px) saturate(180%);
    border-right: 1px solid rgba(255,255,255,0.10);
    box-shadow: inset -1px 0 0 rgba(255,255,255,0.06), 4px 0 40px rgba(0,0,0,0.28);
    z-index: 50;
}

/* ============================================================
   PRISM TOP ACCENT LINE
   ============================================================ */
.prism-accent {
    position: fixed; top: 0; left: 260px; right: 0; height: 1px;
    background: linear-gradient(90deg, transparent, rgba(0,140,255,0.45),
                rgba(30,100,255,0.35), rgba(0,180,255,0.25), transparent);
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
   STAT CARDS ROW
   ============================================================ */
.stats-row {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 16px;
    margin-bottom: 28px;
}
.stat-card {
    padding: 18px 20px;
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    border: 1px solid rgba(255,255,255,0.09);
    border-radius: 16px;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.08);
}
.stat-label {
    font-size: 11px; font-weight: 500;
    color: rgba(255,255,255,0.35);
    text-transform: uppercase; letter-spacing: 0.08em;
}
.stat-val { font-size: 24px; font-weight: 600; color: #fff; margin-top: 5px; }
.stat-tag {
    display: inline-block; margin-top: 7px;
    font-size: 11px; padding: 3px 8px; border-radius: 20px;
    background: rgba(80,220,130,0.12); color: #50dc82;
    border: 1px solid rgba(80,220,130,0.22);
}
.stat-tag.blue  { background: rgba(0,120,255,0.14); color: #60b0ff; border-color: rgba(0,120,255,0.25); }
.stat-tag.amber { background: rgba(255,160,80,0.12);  color: #ffa050; border-color: rgba(255,160,80,0.22);  }

/* ============================================================
   PAGE HEADER
   ============================================================ */
.page-header {
    display: flex; align-items: center;
    justify-content: space-between;
    margin-bottom: 28px;
}
.page-title   { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub     { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* ============================================================
   GLASS TABLE CARD
   ============================================================ */
.glass-card {
    background: rgba(255,255,255,0.055);
    backdrop-filter: blur(28px) saturate(160%);
    -webkit-backdrop-filter: blur(28px) saturate(160%);
    border: 1px solid rgba(255,255,255,0.12);
    border-radius: 20px;
    box-shadow:
        inset 0 1px 0 rgba(255,255,255,0.12),
        inset 0 -1px 0 rgba(0,0,0,0.08),
        0 20px 60px rgba(0,0,0,0.22);
    overflow: hidden;
}

table {
    width: 100%;
    border-collapse: collapse;
}
thead tr {
    background: rgba(255,255,255,0.06);
    border-bottom: 1px solid rgba(255,255,255,0.10);
}
th {
    padding: 14px 18px;
    font-size: 11px; font-weight: 500;
    letter-spacing: 0.08em; text-transform: uppercase;
    color: rgba(255,255,255,0.38);
    text-align: left;
}
td {
    padding: 15px 18px;
    font-size: 13.5px;
    color: rgba(255,255,255,0.78);
    border-bottom: 1px solid rgba(255,255,255,0.05);
    vertical-align: middle;
}
tr:last-child td { border-bottom: none; }
tbody tr { transition: background 0.15s; }
tbody tr:hover { background: rgba(255,255,255,0.04); }

/* Product cell */
.prod-wrap  { display: flex; align-items: center; gap: 12px; }
.prod-thumb {
    width: 44px; height: 44px; border-radius: 10px; flex-shrink: 0;
    background: rgba(255,255,255,0.07);
    border: 1px solid rgba(255,255,255,0.10);
    object-fit: cover;
}
.prod-name  { font-weight: 500; color: #fff; font-size: 14px; }
.prod-desc  {
    font-size: 12px; color: rgba(255,255,255,0.38);
    white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 180px;
}

/* Price */
.price { font-weight: 600; color: #a8ffcd; }

/* Stock badge */
.stock {
    display: inline-flex; align-items: center; gap: 5px;
    padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 500;
}
.stock.ok  { background: rgba(80,220,130,0.12); color: #50dc82; border: 1px solid rgba(80,220,130,0.2); }
.stock.low { background: rgba(255,160,80,0.12);  color: #ffa050; border: 1px solid rgba(255,160,80,0.2);  }
.stock-dot { width: 5px; height: 5px; border-radius: 50%; background: currentColor; }

/* ============================================================
   BUTTONS
   ============================================================ */
.btn-group { display: flex; gap: 6px; }

.liquid-btn {
    padding: 7px 16px;
    border-radius: 20px;
    font-size: 12.5px; font-weight: 500;
    cursor: pointer; border: none;
    transition: all 0.2s;
    letter-spacing: 0.02em;
    text-decoration: none;
    display: inline-flex; align-items: center;
    font-family: 'Outfit', sans-serif;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.15);
}
.add-btn {
    padding: 10px 22px; border-radius: 24px; font-size: 14px;
    background: linear-gradient(135deg, rgba(0,120,255,0.35), rgba(0,60,200,0.28));
    border: 1px solid rgba(255,255,255,0.2) !important;
    color: #fff;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.18), 0 4px 20px rgba(0,0,0,0.2);
    backdrop-filter: blur(10px);
}
.add-btn:hover   { background: linear-gradient(135deg, rgba(0,140,255,0.48), rgba(0,80,220,0.4)); transform: translateY(-1px); }
.edit-btn        { background: rgba(0,120,255,0.14); color: #60b0ff; border: 1px solid rgba(0,120,255,0.28) !important; }
.edit-btn:hover  { background: rgba(0,120,255,0.28); }
.delete-btn      { background: rgba(255,90,90,0.12); color: #ff7070; border: 1px solid rgba(255,90,90,0.2) !important; }
.delete-btn:hover{ background: rgba(255,90,90,0.24); }
.liquid-btn:hover{ transform: translateY(-1px); }

/* ============================================================
   POPUP / MODAL
   ============================================================ */
.popup {
    position: fixed; inset: 0;
    background: rgba(5,12,30,0.72);
    backdrop-filter: blur(7px);
    -webkit-backdrop-filter: blur(7px);
    z-index: 200;
    display: none;
    align-items: center; justify-content: center;
}

.popup-box {
    width: 480px;
    background: rgba(0,10,30,0.75);
    backdrop-filter: blur(40px) saturate(180%);
    -webkit-backdrop-filter: blur(40px) saturate(180%);
    border: 1px solid rgba(0,120,255,0.18);
    border-radius: 24px;
    padding: 36px 36px 30px;
    box-shadow:
        inset 0 1px 0 rgba(0,160,255,0.18),
        inset 1px 0 0 rgba(0,100,255,0.08),
        0 40px 80px rgba(0,0,0,0.55),
        0 0 120px rgba(0,100,255,0.08);
    position: relative; overflow: hidden;
}
/* Prismatic glow orbs */
.popup-box::before {
    content: '';
    position: absolute; top: -90px; right: -90px;
    width: 220px; height: 220px;
    background: radial-gradient(circle, rgba(0,100,255,0.22) 0%, transparent 70%);
    pointer-events: none;
}
.popup-box::after {
    content: '';
    position: absolute; bottom: -70px; left: -70px;
    width: 180px; height: 180px;
    background: radial-gradient(circle, rgba(0,160,255,0.15) 0%, transparent 70%);
    pointer-events: none;
}

.popup-title {
    font-size: 18px; font-weight: 600; color: #fff;
    margin-bottom: 24px;
    display: flex; align-items: center; gap: 10px;
}
.popup-title span { opacity: 0.4; font-size: 14px; }

/* Form elements */
.form-row    { margin-bottom: 16px; }
.form-row-2  { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; margin-bottom: 16px; }
.form-label  {
    display: block;
    font-size: 11px; font-weight: 500;
    color: rgba(255,255,255,0.38);
    text-transform: uppercase; letter-spacing: 0.07em;
    margin-bottom: 7px;
}

input, textarea, select {
    width: 100%;
    padding: 10px 14px;
    background: rgba(255,255,255,0.06);
    border: 1px solid rgba(255,255,255,0.10);
    border-radius: 12px;
    color: #e8f0fe;
    font-size: 13.5px;
    font-family: 'Outfit', sans-serif;
    outline: none;
    transition: all 0.2s;
    -webkit-appearance: none;
    appearance: none;
}
input::placeholder, textarea::placeholder { color: rgba(255,255,255,0.22); }
input:focus, textarea:focus, select:focus {
    background: rgba(255,255,255,0.10);
    border-color: rgba(0,140,255,0.50);
    box-shadow: 0 0 0 3px rgba(0,120,255,0.12);
}
textarea { resize: vertical; line-height: 1.55; }
select   { cursor: pointer; }
select option { background: #0d1b3e; color: #e8f0fe; }

/* Modal actions */
.modal-actions {
    display: flex; gap: 10px;
    margin-top: 26px; padding-top: 22px;
    border-top: 1px solid rgba(255,255,255,0.07);
}
.btn-save {
    flex: 1; padding: 12px;
    border-radius: 14px; border: none;
    background: linear-gradient(135deg, rgba(0,120,255,0.38), rgba(0,60,200,0.30));
    border: 1px solid rgba(255,255,255,0.18);
    color: #fff; font-size: 14px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.15);
    transition: all 0.2s;
}
.btn-save:hover { background: linear-gradient(135deg, rgba(0,140,255,0.52), rgba(0,80,220,0.42)); transform: translateY(-1px); }
.btn-cancel {
    padding: 12px 20px; border-radius: 14px;
    background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.10);
    color: rgba(255,255,255,0.46); font-size: 14px;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    transition: all 0.2s;
}
.btn-cancel:hover { background: rgba(255,255,255,0.12); color: rgba(255,255,255,0.82); }
</style>

<script>
function openAdd(){
    document.getElementById("addPopup").style.display="flex";
}
function closeAdd(){
    document.getElementById("addPopup").style.display="none";
}
function openEdit(id,name,price,mota,img,dm,sl){
    document.getElementById("editPopup").style.display="flex";
    document.getElementById("eid").value=id;
    document.getElementById("egia").value=price;
    document.getElementById("emota").value=mota;
    document.getElementById("ehinhanh").value=img;
    document.getElementById("esoluong").value=sl;
    document.getElementById("edanhmuc").value=dm;
    var ns=document.getElementById("etensp");
    for(var i=0;i<ns.options.length;i++){
        if(ns.options[i].getAttribute("data-id")==dm){ ns.selectedIndex=i; break; }
    }
}
function closeEdit(){
    document.getElementById("editPopup").style.display="none";
}
function syncByName(){
    var s=document.getElementById("tensp_select");
    document.getElementById("danhmuc_select").value=s.options[s.selectedIndex].getAttribute("data-id");
}
function syncByID(){
    var s=document.getElementById("danhmuc_select");
    var name=s.options[s.selectedIndex].getAttribute("data-name");
    var ns=document.getElementById("tensp_select");
    for(var i=0;i<ns.options.length;i++){
        if(ns.options[i].value==name){ ns.selectedIndex=i; break; }
    }
}
function editSyncByName(){
    var s=document.getElementById("etensp");
    document.getElementById("edanhmuc").value=s.options[s.selectedIndex].getAttribute("data-id");
}
function editSyncByID(){
    var s=document.getElementById("edanhmuc");
    var name=s.options[s.selectedIndex].getAttribute("data-name");
    var ns=document.getElementById("etensp");
    for(var i=0;i<ns.options.length;i++){
        if(ns.options[i].value==name){ ns.selectedIndex=i; break; }
    }
}
// Close popup when clicking backdrop
document.addEventListener('DOMContentLoaded',function(){
    ['addPopup','editPopup'].forEach(function(id){
        var el=document.getElementById(id);
        if(el) el.addEventListener('click',function(e){ if(e.target===el) el.style.display='none'; });
    });
});
</script>
</head>

<body>

<!-- Prismatic top accent line -->
<div class="prism-accent"></div>

<!-- MAIN CONTENT -->
<div class="content">

    <!-- STAT CARDS -->
    <div class="stats-row">
        <%
        conn=DBConnection.getConnection();
        Statement stCount=conn.createStatement();

        ResultSet rsCount=stCount.executeQuery("SELECT COUNT(*) as total FROM sanpham");
        int totalSP=0; if(rsCount.next()) totalSP=rsCount.getInt("total");

        ResultSet rsLow=stCount.executeQuery("SELECT COUNT(*) as low FROM sanpham WHERE soluong < 10");
        int lowStock=0; if(rsLow.next()) lowStock=rsLow.getInt("low");

        ResultSet rsCat=stCount.executeQuery("SELECT COUNT(*) as cats FROM danhmuc");
        int totalCat=0; if(rsCat.next()) totalCat=rsCat.getInt("cats");
        %>
        <div class="stat-card">
            <div class="stat-label">Tổng sản phẩm</div>
            <div class="stat-val"><%=totalSP%></div>
            <div class="stat-tag">Đang bán</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Sắp hết hàng</div>
            <div class="stat-val"><%=lowStock%></div>
            <div class="stat-tag amber">Cần bổ sung</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Danh mục</div>
            <div class="stat-val"><%=totalCat%></div>
            <div class="stat-tag blue">Hoạt động</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Phiên bản</div>
            <div class="stat-val">v2.0</div>
            <div class="stat-tag blue">Liquid Glass</div>
        </div>
    </div>

    <!-- PAGE HEADER -->
    <div class="page-header">
        <div>
            <div class="page-title">Quản lý sản phẩm</div>
            <div class="page-sub">Tổng <%=totalSP%> sản phẩm trong hệ thống</div>
        </div>
        <button class="liquid-btn add-btn" onclick="openAdd()">＋ Thêm sản phẩm</button>
    </div>

    <!-- TABLE CARD -->
    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Sản phẩm</th>
                    <th>Giá</th>
                    <th>Danh mục</th>
                    <th>Số lượng</th>
                    <th>Hành động</th>
                </tr>
            </thead>
            <tbody>
            <%
            conn=DBConnection.getConnection();
            String sql="SELECT s.*, d.tendanhmuc FROM sanpham s LEFT JOIN danhmuc d ON s.danhmuc_id=d.id";
            Statement st=conn.createStatement();
            ResultSet rs=st.executeQuery(sql);
            while(rs.next()){
                int sl=rs.getInt("soluong");
                String stockClass=sl<10?"low":"ok";
                String stockLabel=sl<10?"Sắp hết":"Còn hàng";
            %>
            <tr>
                <td style="color:rgba(255,255,255,0.3);font-size:12px;">#<%=rs.getInt("id")%></td>
                <td>
                    <div class="prod-wrap">
                        <img class="prod-thumb"
                             src="/Vennshop/images/<%=rs.getString("hinhanh")%>"
                             alt="<%=rs.getString("tensp")%>"
                             onerror="this.style.display='none'">
                        <div>
                            <div class="prod-name"><%=rs.getString("tensp")%></div>
                            <div class="prod-desc"><%=rs.getString("mota")!=null?rs.getString("mota"):"Chưa có mô tả"%></div>
                        </div>
                    </div>
                </td>
                <td><span class="price"><%=rs.getString("gia")%> ₫</span></td>
                <td style="color:rgba(255,255,255,0.5);font-size:13px;">
                    <%=rs.getString("tendanhmuc")!=null?rs.getString("tendanhmuc"):"—"%>
                </td>
                <td>
                    <span class="stock <%=stockClass%>">
                        <span class="stock-dot"></span>
                        <%=sl%>
                    </span>
                </td>
                <td>
                    <div class="btn-group">
                        <button class="liquid-btn edit-btn"
                            onclick="openEdit(
                                '<%=rs.getInt("id")%>',
                                '<%=rs.getString("tensp")%>',
                                '<%=rs.getString("gia")%>',
                                '<%=rs.getString("mota")!=null?rs.getString("mota").replace("'","\\'"):""%>',
                                '<%=rs.getString("hinhanh")%>',
                                '<%=rs.getInt("danhmuc_id")%>',
                                '<%=sl%>')">
                            ✎ Sửa
                        </button>
                        <a class="liquid-btn delete-btn"
                           href="products.jsp?delete=<%=rs.getInt("id")%>"
                           onclick="return confirm('Xác nhận xóa sản phẩm này?')">
                            ✕ Xóa
                        </a>
                    </div>
                </td>
            </tr>
            <%
            }
            %>
            </tbody>
        </table>
    </div>

</div><!-- /.content -->


<!-- ====================================================
     POPUP: THÊM SẢN PHẨM
     ==================================================== -->
<div class="popup" id="addPopup">
    <div class="popup-box">
        <div class="popup-title">✦ Thêm sản phẩm <span>mới</span></div>
        <form method="post">
            <input type="hidden" name="action" value="add">

            <div class="form-row">
                <label class="form-label">Tên sản phẩm</label>
                <select id="tensp_select" name="tensp" onchange="syncByName()">
                <%
                Connection connDM=DBConnection.getConnection();
                Statement stDM=connDM.createStatement();
                ResultSet rsDM=stDM.executeQuery("SELECT * FROM danhmuc");
                while(rsDM.next()){
                %>
                    <option value="<%=rsDM.getString("tendanhmuc")%>"
                            data-id="<%=rsDM.getInt("id")%>">
                        <%=rsDM.getString("tendanhmuc")%>
                    </option>
                <% } %>
                </select>
            </div>

            <div class="form-row-2">
                <div>
                    <label class="form-label">Giá (VNĐ)</label>
                    <input name="gia" placeholder="0">
                </div>
                <div>
                    <label class="form-label">Số lượng</label>
                    <input name="soluong" placeholder="0">
                </div>
            </div>

            <div class="form-row">
                <label class="form-label">Mô tả</label>
                <textarea name="mota" rows="3" placeholder="Mô tả ngắn về sản phẩm..."></textarea>
            </div>

            <div class="form-row-2">
                <div>
                    <label class="form-label">Danh mục (ID)</label>
                    <select id="danhmuc_select" name="danhmuc" onchange="syncByID()">
                    <%
                    Connection connDM2=DBConnection.getConnection();
                    Statement stDM2=connDM2.createStatement();
                    ResultSet rsDM2=stDM2.executeQuery("SELECT * FROM danhmuc");
                    while(rsDM2.next()){
                    %>
                        <option value="<%=rsDM2.getInt("id")%>"
                                data-name="<%=rsDM2.getString("tendanhmuc")%>">
                            <%=rsDM2.getInt("id")%> — <%=rsDM2.getString("tendanhmuc")%>
                        </option>
                    <% } %>
                    </select>
                </div>
                <div>
                    <label class="form-label">Hình ảnh</label>
                    <input name="hinhanh" placeholder="ten-file.jpg">
                </div>
            </div>

            <div class="modal-actions">
                <button type="submit" class="btn-save">Lưu sản phẩm</button>
                <button type="button" class="btn-cancel" onclick="closeAdd()">Hủy</button>
            </div>
        </form>
    </div>
</div>


<!-- ====================================================
     POPUP: SỬA SẢN PHẨM
     ==================================================== -->
<div class="popup" id="editPopup">
    <div class="popup-box">
        <div class="popup-title">✎ Chỉnh sửa <span>sản phẩm</span></div>
        <form method="post">
            <input type="hidden" name="action" value="update">
            <input type="hidden" id="eid" name="id">

            <div class="form-row">
                <label class="form-label">Tên sản phẩm</label>
                <select id="etensp" name="tensp" onchange="editSyncByName()">
                <%
                Connection connDM3=DBConnection.getConnection();
                Statement stDM3=connDM3.createStatement();
                ResultSet rsDM3=stDM3.executeQuery("SELECT * FROM danhmuc");
                while(rsDM3.next()){
                %>
                    <option value="<%=rsDM3.getString("tendanhmuc")%>"
                            data-id="<%=rsDM3.getInt("id")%>">
                        <%=rsDM3.getString("tendanhmuc")%>
                    </option>
                <% } %>
                </select>
            </div>

            <div class="form-row-2">
                <div>
                    <label class="form-label">Giá (VNĐ)</label>
                    <input id="egia" name="gia">
                </div>
                <div>
                    <label class="form-label">Số lượng</label>
                    <input id="esoluong" name="soluong">
                </div>
            </div>

            <div class="form-row">
                <label class="form-label">Mô tả</label>
                <textarea id="emota" name="mota" rows="3"></textarea>
            </div>

            <div class="form-row-2">
                <div>
                    <label class="form-label">Danh mục (ID)</label>
                    <select id="edanhmuc" name="danhmuc" onchange="editSyncByID()">
                    <%
                    Connection connDM4=DBConnection.getConnection();
                    Statement stDM4=connDM4.createStatement();
                    ResultSet rsDM4=stDM4.executeQuery("SELECT * FROM danhmuc");
                    while(rsDM4.next()){
                    %>
                        <option value="<%=rsDM4.getInt("id")%>"
                                data-name="<%=rsDM4.getString("tendanhmuc")%>">
                            <%=rsDM4.getInt("id")%> — <%=rsDM4.getString("tendanhmuc")%>
                        </option>
                    <% } %>
                    </select>
                </div>
                <div>
                    <label class="form-label">Hình ảnh</label>
                    <input id="ehinhanh" name="hinhanh">
                </div>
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
