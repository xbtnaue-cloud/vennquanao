<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<% request.setCharacterEncoding("UTF-8"); response.setCharacterEncoding("UTF-8"); %>
<%@ page import="java.sql.*,util.DBConnection"%>

<jsp:include page="menu.jsp"/>

<%
    request.setCharacterEncoding("UTF-8");
    Connection conn = null;
    String thongbao = "";
    
    try {
        conn = DBConnection.getConnection();
        // 1. XỬ LÝ THÊM ĐƠN HÀNG THỦ CÔNG
        if(request.getParameter("them") != null) {
            int tkId = Integer.parseInt(request.getParameter("khachhang_id"));
            int tongtien = Integer.parseInt(request.getParameter("tongtien"));
            String hoten = request.getParameter("hoten");
            String sdt = request.getParameter("sdt");
            String diachi = request.getParameter("diachi");
            PreparedStatement ps = conn.prepareStatement("INSERT INTO donhang(khachhang_id, tongtien, hoten, sdt, diachi, trangthai) VALUES(?, ?, ?, ?, ?, 'choduyet')");
            ps.setInt(1, tkId); ps.setInt(2, tongtien); ps.setString(3, hoten); ps.setString(4, sdt); ps.setString(5, diachi);
            ps.executeUpdate(); response.sendRedirect("orders.jsp"); return;
        }
        // 2. CẬP NHẬT TRẠNG THÁI
        if(request.getParameter("capnhat") != null) {
            int id = Integer.parseInt(request.getParameter("id"));
            String trangthai = request.getParameter("trangthai");
            PreparedStatement ps = conn.prepareStatement("UPDATE donhang SET trangthai=? WHERE id=?");
            ps.setString(1, trangthai); ps.setInt(2, id);
            ps.executeUpdate(); response.sendRedirect("orders.jsp"); return;
        }
        // 3. XOÁ ĐƠN HÀNG
        if(request.getParameter("xoa") != null) {
            try {
                int id = Integer.parseInt(request.getParameter("xoa"));
                PreparedStatement ps = conn.prepareStatement("DELETE FROM donhang WHERE id=?");
                ps.setInt(1, id); ps.executeUpdate(); response.sendRedirect("orders.jsp"); return;
            } catch(Exception ex) { thongbao = "Đơn hàng này đã có chi tiết sản phẩm, không thể xóa!"; }
        }
    } catch(Exception e) { thongbao = "Lỗi hệ thống: " + e.getMessage(); }
%>

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&family=Plus+Jakarta+Sans:wght@300;500;700&display=swap" rel="stylesheet">

<style>
    :root {
        --primary: #00f0ff;
        --secondary: #7000ff;
        --bg: #040a0c;
        --glass: rgba(10, 20, 25, 0.85);
        --border: rgba(255, 255, 255, 0.08);
        --transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
    }

    body {
        margin: 0; font-family: 'Plus Jakarta Sans', sans-serif; background: var(--bg);
        background-image: radial-gradient(circle at 15% 15%, rgba(0, 240, 255, 0.05) 0%, transparent 40%),
                          radial-gradient(circle at 85% 85%, rgba(112, 0, 255, 0.05) 0%, transparent 40%);
        background-attachment: fixed; color: #fff; min-height: 100vh; padding-bottom: 50px;
    }

    .glass-container {
        max-width: 1350px; margin: 40px auto; margin-left: 310px; padding: 40px;
        background: var(--glass); backdrop-filter: blur(40px); border-radius: 40px;
        border: 1px solid var(--border); box-shadow: 0 40px 100px rgba(0, 0, 0, 0.8);
        animation: fadeInDown 0.8s ease;
    }

    @keyframes fadeInDown { from { opacity: 0; transform: translateY(-30px); } to { opacity: 1; transform: translateY(0); } }

    h2 { font-family: 'Orbitron', sans-serif; font-size: 22px; letter-spacing: 3px; text-shadow: 0 0 15px rgba(0, 240, 255, 0.3); }

    .table-wrapper { overflow-x: auto; border-radius: 25px; background: rgba(0, 0, 0, 0.3); padding: 10px; border: 1px solid var(--border); }
    table { width: 100%; border-collapse: separate; border-spacing: 0 8px; }

    th { padding: 12px 5px; font-size: 10px; text-transform: uppercase; color: var(--primary); letter-spacing: 1px; text-align: center; }
    td { padding: 12px 5px; background: rgba(255, 255, 255, 0.02); text-align: center; border-top: 1px solid var(--border); border-bottom: 1px solid var(--border); transition: var(--transition); font-size: 12px; }
    
    td:first-child { border-left: 1px solid var(--border); border-radius: 18px 0 0 18px; }
    td:last-child { border-right: 1px solid var(--border); border-radius: 0 18px 18px 0; }
    tr:hover td { background: rgba(0, 240, 255, 0.08); transform: scale(1.005); }

    /* Fix cột Thông tin khách */
    .cus-info { text-align: left; max-width: 140px; line-height: 1.2; padding-left: 10px; }
    .cus-info b { font-size: 14px; color: #fff; }
    .cus-info small { font-size: 10px; opacity: 0.6; }

    /* Fix cột Địa chỉ */
    .addr-cell { max-width: 170px; font-size: 11px; color: #ccc; text-align: left; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; text-overflow: ellipsis; }

    /* Lý do hủy */
    .reason-input { background: rgba(0,0,0,0.5); border: 1px solid var(--border); color: var(--primary); padding: 6px 10px; border-radius: 10px; font-size: 11px; width: 130px; outline: none; transition: 0.3s; text-align: center; }
    .reason-input:focus { border-color: var(--primary); box-shadow: 0 0 10px rgba(0, 240, 255, 0.2); }

    .status-pill { padding: 4px 12px; border-radius: 20px; font-size: 9px; font-weight: 800; border: 1px solid currentColor; display: inline-block; }
    .btn-liquid { padding: 10px 20px; border-radius: 15px; border: none; color: white; font-weight: 700; cursor: pointer; background: linear-gradient(45deg, var(--primary), var(--secondary)); transition: 0.3s; display: inline-flex; align-items: center; gap: 8px; font-size: 12px; }
    .btn-liquid:hover { transform: translateY(-3px); box-shadow: 0 8px 25px rgba(0, 240, 255, 0.4); }

    .btn-action { width: 32px; height: 32px; border-radius: 10px; border: none; cursor: pointer; transition: 0.3s; display: flex; align-items: center; justify-content: center; font-size: 12px; }
    .btn-edit { background: rgba(0, 240, 255, 0.15); border: 1px solid rgba(0, 240, 255, 0.3); color: var(--primary); }
    .btn-delete { background: rgba(255, 65, 108, 0.15); border: 1px solid rgba(255, 65, 108, 0.3); color: #ff416c; }
    .btn-action:hover { transform: scale(1.15); }

    #notify { position: fixed; bottom: 30px; right: 30px; padding: 15px 25px; background: rgba(0, 240, 255, 0.1); backdrop-filter: blur(20px); border: 1px solid var(--primary); color: #fff; border-radius: 15px; display: none; z-index: 9999; animation: slideIn 0.5s ease; font-weight: 700; font-size: 13px; }
    @keyframes slideIn { from { transform: translateX(100%); } to { transform: translateX(0); } }

    .modal { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.85); backdrop-filter: blur(15px); display: none; align-items: center; justify-content: center; z-index: 1000; }
    .modal-content { width: 450px; padding: 35px; background: var(--glass); border: 1px solid var(--border); border-radius: 30px; color: white; position: relative; }
    input, select, textarea { width: 100%; padding: 12px; margin-top: 12px; background: rgba(0,0,0,0.3); border: 1px solid var(--border); border-radius: 12px; color: white; outline: none; font-size: 13px; }
    
</style>

<div id="notify"><i class="fas fa-check-circle"></i> <span id="notify-msg"></span></div>

<div class="glass-container">
    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px;">
        <h2><i class="fa-solid fa-cart-shopping"></i> QUẢN LÝ ĐƠN HÀNG</h2>
        <button class="btn-liquid" onclick="showModal('addModal')"><i class="fa-solid fa-plus"></i> TẠO ĐƠN MỚI</button>
    </div>

    <% if(thongbao != null && !thongbao.isEmpty()){ %>
        <div style="background: rgba(255, 65, 108, 0.1); padding: 15px; border-radius: 15px; margin-bottom: 20px; border: 1px solid rgba(255, 65, 108, 0.3); color: #ff6b8a; font-size: 13px;">
            <i class="fa-solid fa-circle-exclamation"></i> <%=thongbao%>
        </div>
    <% } %>

    <div class="table-wrapper">
        <table>
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Thông tin khách</th>
                    <th>Địa chỉ giao</th>
                    <th>Tổng tiền</th>
                    <th>Trạng thái</th>
                    <th>Lý do hủy</th>
                    <th>Ngày đặt</th>
                    <th>Thao tác</th>
                </tr>
            </thead>
            <tbody>
                <%
                    if(conn != null) {
                        String sql = "SELECT d.*, t.username FROM donhang d JOIN taikhoan_khach t ON d.khachhang_id = t.id ORDER BY d.id DESC";
                        ResultSet rs = conn.prepareStatement(sql).executeQuery();
                        while(rs.next()){
                            String tt = rs.getString("trangthai");
                            String color = "#f1c40f"; String txt = "Chờ duyệt";
                            if("dangiao".equals(tt)){ color="#3498db"; txt="Đang giao"; }
                            else if("dagiao".equals(tt)){ color="#2ecc71"; txt="Đã giao"; }
                            else if("huy".equals(tt)){ color="#e74c3c"; txt="Hủy"; }
                %>
                <tr>
                    <td style="opacity: 0.3;">#<%=rs.getInt("id")%></td>
                    <td class="cus-info">
                        <small>TK: <%=rs.getString("username")%></small><br>
                        <b><%=rs.getString("hoten")%></b><br>
                        <span style="color: var(--primary); font-size: 10px;"><%=rs.getString("sdt")%></span>
                    </td>
                    <td><div class="addr-cell" title="<%=rs.getString("diachi")%>"><%=rs.getString("diachi")%></div></td>
                    <td><b style="color: var(--primary); font-size: 15px;"><%= String.format("%,.0f", rs.getDouble("tongtien")) %>₫</b></td>
                    <td>
                        <div class="status-pill" style="color: <%=color%>;"><%=txt%></div><br>
                        <a href="javascript:void(0)" onclick="editStatus(<%=rs.getInt("id")%>)" style="font-size: 9px; color: #aaa; text-decoration: none; margin-top: 5px; display: inline-block;">[Cập nhật]</a>
                    </td>
                    <td>
                        <input type="text" class="reason-input" value="<%= rs.getString("ly_do_huy")!=null?rs.getString("ly_do_huy"):"" %>" placeholder="..." onchange="saveReason(<%= rs.getInt("id") %>, this.value)">
                    </td>
                    <td style="font-size: 10px; opacity: 0.5;"><%= new java.text.SimpleDateFormat("dd/MM HH:mm").format(rs.getTimestamp("ngaydat")) %></td>
                    <td>
                        <div style="display: flex; gap: 5px; justify-content: center;">
                            <button class="btn-action btn-edit" title="Sửa giá" onclick="editOrder('<%=rs.getInt("id")%>', '<%=rs.getDouble("tongtien")%>')"><i class="fa-solid fa-pencil"></i></button>
                            <a href="orders.jsp?xoa=<%=rs.getInt("id")%>" onclick="return confirm('Xóa đơn này?')">
                                <button class="btn-action btn-delete"><i class="fa-solid fa-trash-can"></i></button>
                            </a>
                        </div>
                    </td>
                </tr>
                <% } } %>
            </tbody>
        </table>
    </div>
</div>

<div class="modal" id="addModal"><div class="modal-content"><span class="close-modal" onclick="hideModal('addModal')" style="position:absolute; top:15px; right:20px; cursor:pointer;">&times;</span><h3 style="color: var(--primary); font-size:18px;">TẠO ĐƠN MỚI</h3>
<form method="post"><select name="khachhang_id" required><% if(conn!=null){ ResultSet rsk = conn.prepareStatement("SELECT id, username FROM taikhoan_khach").executeQuery(); while(rsk.next()){ %><option value="<%=rsk.getInt("id")%>"><%=rsk.getString("username")%></option><% } } %></select>
<input type="text" name="hoten" placeholder="Tên khách" required><input type="text" name="sdt" placeholder="SĐT" required><textarea name="diachi" placeholder="Địa chỉ" rows="2" required></textarea><input type="number" name="tongtien" placeholder="Tổng tiền" required>
<div style="display: flex; gap: 10px; margin-top: 20px;"><button type="submit" name="them" class="btn-liquid" style="flex:1; justify-content:center;">LƯU ĐƠN</button><button type="button" onclick="hideModal('addModal')" class="btn-liquid btn-delete" style="flex:1; background: #333; justify-content:center;">HỦY</button></div>
</form></div></div>

<div class="modal" id="statusModal"><div class="modal-content"><h3 style="color: var(--primary); font-size:18px;">TRẠNG THÁI</h3><form method="post"><input type="hidden" name="id" id="status_order_id"><select name="trangthai"><option value="choduyet">Chờ duyệt</option><option value="dangiao">Đang giao</option><option value="dagiao">Đã giao</option><option value="huy">Hủy</option></select>
<div style="display: flex; gap: 10px; margin-top: 20px;"><button type="submit" name="capnhat" class="btn-liquid" style="flex:1; justify-content:center;">OK</button><button type="button" onclick="hideModal('statusModal')" class="btn-liquid btn-delete" style="flex:1; background:#333; justify-content:center;">ĐÓNG</button></div>
</form></div></div>

<script>
    function showModal(id) { document.getElementById(id).style.display = "flex"; }
    function hideModal(id) { document.getElementById(id).style.display = "none"; }
    function editStatus(id) { document.getElementById("status_order_id").value = id; showModal('statusModal'); }
    function saveReason(id, val) {
        fetch('../UpdateOrderReasonServlet', { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: 'id=' + id + '&reason=' + encodeURIComponent(val) })
        .then(res => res.json()).then(data => { if(data.status === "success") showNotify("Lưu lý do #" + id); });
    }
    function showNotify(msg) { const toast = document.getElementById('notify'); document.getElementById('notify-msg').innerText = msg; toast.style.display = 'block'; setTimeout(() => toast.style.display = 'none', 3000); }
    function editOrder(id, money) { alert("Sửa đơn #" + id + " [" + money + "₫]"); }
    window.onclick = function(e) { if (e.target.className === 'modal') e.target.style.display = "none"; }
</script>
</body>
</html>