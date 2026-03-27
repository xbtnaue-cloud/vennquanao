<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<% request.setCharacterEncoding("UTF-8"); response.setCharacterEncoding("UTF-8"); %>
<%@ page import="java.sql.*,util.DBConnection"%>

<jsp:include page="menu.jsp"/>

<%
    request.setCharacterEncoding("UTF-8");
    Connection conn = null;
    String thongbao = "";
    String thongbaoLoai = ""; // "success" hoặc "error"

    try {
        conn = DBConnection.getConnection();

        // 1. THÊM ĐƠN HÀNG THỦ CÔNG
        if(request.getParameter("them") != null) {
            int tkId     = Integer.parseInt(request.getParameter("khachhang_id"));
            int tongtien = Integer.parseInt(request.getParameter("tongtien"));
            String hoten  = request.getParameter("hoten");
            String sdt    = request.getParameter("sdt");
            String diachi = request.getParameter("diachi");
            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO donhang(khachhang_id,tongtien,hoten,sdt,diachi,trangthai) VALUES(?,?,?,?,?,'choduyet')");
            ps.setInt(1,tkId); ps.setInt(2,tongtien);
            ps.setString(3,hoten); ps.setString(4,sdt); ps.setString(5,diachi);
            ps.executeUpdate();
            response.sendRedirect("orders.jsp?msg=them_ok"); return;
        }

        // 2. CẬP NHẬT TRẠNG THÁI
        if(request.getParameter("capnhat") != null) {
            int id         = Integer.parseInt(request.getParameter("id"));
            String trangthai = request.getParameter("trangthai");
            PreparedStatement ps = conn.prepareStatement(
                "UPDATE donhang SET trangthai=? WHERE id=?");
            ps.setString(1,trangthai); ps.setInt(2,id);
            ps.executeUpdate();
            response.sendRedirect("orders.jsp?msg=capnhat_ok"); return;
        }

        // 2b. SỬA THÔNG TIN ĐƠN HÀNG
        if(request.getParameter("suadon") != null) {
            int id = Integer.parseInt(request.getParameter("id"));
            String hoten  = request.getParameter("hoten");
            String sdt    = request.getParameter("sdt");
            String diachi = request.getParameter("diachi");
            long tongtien = Long.parseLong(request.getParameter("tongtien"));
            PreparedStatement ps = conn.prepareStatement(
                "UPDATE donhang SET hoten=?, sdt=?, diachi=?, tongtien=? WHERE id=?");
            ps.setString(1, hoten);
            ps.setString(2, sdt);
            ps.setString(3, diachi);
            ps.setLong(4, tongtien);
            ps.setInt(5, id);
            ps.executeUpdate();
            response.sendRedirect("orders.jsp?msg=sua_ok"); return;
        }

        // 3. XÓA ĐƠN HÀNG (xóa chi tiết trước, rồi mới xóa đơn)
        if(request.getParameter("xoa") != null) {
            try {
                int id = Integer.parseInt(request.getParameter("xoa"));
                conn.setAutoCommit(false);

                PreparedStatement ps1 = conn.prepareStatement(
                    "DELETE FROM chitietdonhang WHERE donhang_id=?");
                ps1.setInt(1,id);
                ps1.executeUpdate();

                PreparedStatement ps2 = conn.prepareStatement(
                    "DELETE FROM donhang WHERE id=?");
                ps2.setInt(1,id);
                ps2.executeUpdate();

                conn.commit();
                response.sendRedirect("orders.jsp?msg=xoa_ok&xoa_id=" + id); return;
            } catch(Exception ex) {
                try{ conn.rollback(); }catch(Exception ignored){}
                thongbao = "Không thể xóa đơn hàng: " + ex.getMessage();
                thongbaoLoai = "error";
            } finally {
                try{ conn.setAutoCommit(true); }catch(Exception ignored){}
            }
        }

    } catch(Exception e) {
        thongbao  = "Lỗi hệ thống: " + e.getMessage();
        thongbaoLoai = "error";
    }

    // Đọc msg từ redirect
    String msgParam = request.getParameter("msg");
    String xoaId    = request.getParameter("xoa_id");
    if("xoa_ok".equals(msgParam)){
        thongbao  = "Đã xóa thành công đơn #" + (xoaId!=null?xoaId:"");
        thongbaoLoai = "success";
    } else if("sua_ok".equals(msgParam)){
        thongbao  = "Cập nhật đơn hàng thành công!";
        thongbaoLoai = "success";
    } else if("capnhat_ok".equals(msgParam)){
        thongbao  = "Cập nhật trạng thái thành công!";
        thongbaoLoai = "success";
    } else if("them_ok".equals(msgParam)){
        thongbao  = "Tạo đơn hàng mới thành công!";
        thongbaoLoai = "success";
    }
%>

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&family=Plus+Jakarta+Sans:wght@300;500;700&display=swap" rel="stylesheet">

<style>
    :root {
        --primary: #00f0ff;
        --secondary: #7000ff;
        --red: #ff416c;
        --green: #00ff88;
        --bg: #040a0c;
        --glass: rgba(10,20,25,0.85);
        --border: rgba(255,255,255,0.08);
        --ease: all 0.4s cubic-bezier(0.175,0.885,0.32,1.275);
    }
    *{ box-sizing:border-box; scrollbar-width:none; }
    *::-webkit-scrollbar{ display:none; }

    body {
        margin:0; font-family:'Plus Jakarta Sans',sans-serif;
        background:var(--bg);
        background-image:
            radial-gradient(circle at 15% 15%, rgba(0,240,255,0.05) 0%, transparent 40%),
            radial-gradient(circle at 85% 85%, rgba(112,0,255,0.05) 0%, transparent 40%);
        background-attachment:fixed; color:#fff; min-height:100vh; padding-bottom:60px;
    }

    .glass-container {
        max-width:1350px; margin:40px; margin-left:310px; padding:40px;
        background:var(--glass); backdrop-filter:blur(40px); border-radius:40px;
        border:1px solid var(--border); box-shadow:0 40px 100px rgba(0,0,0,0.8);
        animation:fadeInDown 0.8s ease;
    }
    @keyframes fadeInDown {
        from{ opacity:0; transform:translateY(-30px); }
        to  { opacity:1; transform:translateY(0); }
    }

    h2 {
        font-family:'Orbitron',sans-serif; font-size:22px;
        letter-spacing:3px; text-shadow:0 0 15px rgba(0,240,255,0.3);
    }

    /* ── TOAST ── */
    .toast {
        position:fixed; top:30px; right:30px;
        padding:16px 26px; border-radius:18px;
        backdrop-filter:blur(25px); z-index:99999;
        font-weight:700; font-size:13px; display:none;
        align-items:center; gap:12px;
        animation:slideInToast 0.4s ease;
        min-width:280px;
    }
    .toast.success {
        background:rgba(0,255,136,0.1);
        border:1px solid rgba(0,255,136,0.4);
        color:var(--green);
        box-shadow:0 0 30px rgba(0,255,136,0.15);
    }
    .toast.error {
        background:rgba(255,65,108,0.1);
        border:1px solid rgba(255,65,108,0.4);
        color:var(--red);
        box-shadow:0 0 30px rgba(255,65,108,0.15);
    }
    .toast-icon{ font-size:18px; }
    @keyframes slideInToast{
        from{ transform:translateX(120%); opacity:0; }
        to  { transform:translateX(0);    opacity:1; }
    }

    /* ── BẢNG ── */
    .table-wrapper {
        overflow-x:auto; border-radius:25px;
        background:rgba(0,0,0,0.3); padding:10px;
        border:1px solid var(--border);
    }
    table{ width:100%; border-collapse:separate; border-spacing:0 8px; }
    th {
        padding:12px 5px; font-size:10px; text-transform:uppercase;
        color:var(--primary); letter-spacing:1px; text-align:center;
    }
    td {
        padding:12px 5px; background:rgba(255,255,255,0.02);
        text-align:center; border-top:1px solid var(--border);
        border-bottom:1px solid var(--border); transition:var(--ease); font-size:12px;
    }
    td:first-child{ border-left:1px solid var(--border); border-radius:18px 0 0 18px; }
    td:last-child { border-right:1px solid var(--border); border-radius:0 18px 18px 0; }
    tr:hover td{ background:rgba(0,240,255,0.08); }

    .cus-info{ text-align:left; max-width:140px; line-height:1.4; padding-left:10px; }
    .cus-info b{ font-size:14px; color:#fff; }
    .cus-info small{ font-size:10px; opacity:0.6; }
    .addr-cell{
        max-width:170px; font-size:11px; color:#ccc; text-align:left;
        display:-webkit-box; -webkit-line-clamp:2;
        -webkit-box-orient:vertical; overflow:hidden; text-overflow:ellipsis;
    }
    .reason-input{
        background:rgba(0,0,0,0.5); border:1px solid var(--border);
        color:var(--primary); padding:6px 10px; border-radius:10px;
        font-size:11px; width:130px; outline:none; transition:0.3s; text-align:center;
    }
    .reason-input:focus{ border-color:var(--primary); box-shadow:0 0 10px rgba(0,240,255,0.2); }
    .status-pill{
        padding:4px 12px; border-radius:20px; font-size:9px;
        font-weight:800; border:1px solid currentColor; display:inline-block;
    }

    /* ── BUTTONS ── */
    .btn-liquid {
        padding:10px 20px; border-radius:15px;
        border:1px solid rgba(0,240,255,0.5);
        color:white; font-weight:700; cursor:pointer;
        background:linear-gradient(45deg,var(--primary),var(--secondary));
        transition:0.3s; display:inline-flex; align-items:center; gap:8px; font-size:12px;
    }
    .btn-liquid:hover{ transform:translateY(-3px); box-shadow:0 8px 25px rgba(0,240,255,0.4); }
    .btn-action{
        width:32px; height:32px; border-radius:10px; border:none;
        cursor:pointer; transition:0.3s;
        display:flex; align-items:center; justify-content:center; font-size:12px;
    }
    .btn-edit  { background:rgba(0,240,255,0.15);  border:1px solid rgba(0,240,255,0.3);  color:var(--primary); }
    .btn-delete{ background:rgba(255,65,108,0.15); border:1px solid rgba(255,65,108,0.3); color:var(--red); }
    .btn-action:hover{ transform:scale(1.15); }

    /* ── MODAL CHUNG ── */
    .modal{
        position:fixed; top:0; left:0; width:100%; height:100%;
        background:rgba(0,0,0,0.85); backdrop-filter:blur(18px);
        display:none; align-items:center; justify-content:center; z-index:10000;
    }
    .modal-content{
        width:450px; padding:35px;
        background:var(--glass); border:1px solid var(--border);
        border-radius:30px; color:white; position:relative;
        animation:popIn 0.35s cubic-bezier(0.175,0.885,0.32,1.275);
    }
    @keyframes popIn{
        from{ transform:scale(0.8); opacity:0; }
        to  { transform:scale(1);   opacity:1; }
    }
    input,select,textarea{
        width:100%; padding:12px; margin-top:12px;
        background:rgba(0,0,0,0.3); border:1px solid var(--border);
        border-radius:12px; color:white; outline:none; font-size:13px;
    }

    /* ── CONFIRM DELETE MODAL ── */
    #confirmModal .modal-content{ width:400px; text-align:center; }
    .confirm-icon{
        width:70px; height:70px; border-radius:50%; margin:0 auto 20px;
        background:rgba(255,65,108,0.12); border:2px solid rgba(255,65,108,0.4);
        display:flex; align-items:center; justify-content:center;
        font-size:28px; color:var(--red);
        box-shadow:0 0 30px rgba(255,65,108,0.2);
        animation:pulseRed 2s ease infinite;
    }
    @keyframes pulseRed{
        0%,100%{ box-shadow:0 0 20px rgba(255,65,108,0.2); }
        50%    { box-shadow:0 0 40px rgba(255,65,108,0.5); }
    }
    .confirm-title{ font-size:18px; font-weight:800; color:#fff; margin-bottom:10px; }
    .confirm-sub  { font-size:13px; color:rgba(255,255,255,0.5); margin-bottom:28px; line-height:1.6; }
    .confirm-id   { color:var(--red); font-weight:900; }
    .confirm-btns { display:flex; gap:12px; }
    .btn-cancel-confirm{
        flex:1; padding:12px; border-radius:14px; border:1px solid var(--border);
        background:rgba(255,255,255,0.05); color:rgba(255,255,255,0.7);
        font-weight:700; cursor:pointer; font-size:13px; transition:0.3s;
    }
    .btn-cancel-confirm:hover{ background:rgba(255,255,255,0.12); color:#fff; }
    .btn-confirm-delete{
        flex:1; padding:12px; border-radius:14px; border:none;
        background:linear-gradient(135deg,#ff416c,#ff4b2b);
        color:#fff; font-weight:800; cursor:pointer; font-size:13px;
        transition:0.3s; display:flex; align-items:center;
        justify-content:center; gap:8px;
    }
    .btn-confirm-delete:hover{
        transform:translateY(-3px);
        box-shadow:0 10px 30px rgba(255,65,108,0.5);
    }
</style>

<!-- ── TOAST NOTIFICATION ── -->
<div class="toast" id="toastBox">
    <span class="toast-icon" id="toastIcon"></span>
    <span id="toastMsg"></span>
</div>

<!-- ── CONFIRM XÓA MODAL ── -->
<div class="modal" id="confirmModal">
    <div class="modal-content">
        <div class="confirm-icon"><i class="fas fa-trash-can"></i></div>
        <div class="confirm-title">Xác nhận xóa đơn hàng</div>
        <div class="confirm-sub">
            Bạn có chắc muốn xóa đơn
            <span class="confirm-id" id="confirmOrderId"></span>?<br>
            Toàn bộ chi tiết sản phẩm trong đơn sẽ bị xóa vĩnh viễn.
        </div>
        <div class="confirm-btns">
            <button class="btn-cancel-confirm" onclick="hideModal('confirmModal')">
                <i class="fas fa-times"></i> Hủy bỏ
            </button>
            <button class="btn-confirm-delete" onclick="doDelete()">
                <i class="fas fa-trash-can"></i> Xóa vĩnh viễn
            </button>
        </div>
    </div>
</div>

<div class="glass-container">
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:25px;">
        <h2><i class="fa-solid fa-cart-shopping"></i> QUẢN LÝ ĐƠN HÀNG</h2>
        <button class="btn-liquid" onclick="showModal('addModal')">
            <i class="fa-solid fa-plus"></i> TẠO ĐƠN MỚI
        </button>
    </div>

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
                    String sql = "SELECT d.*, t.username FROM donhang d " +
                                 "LEFT JOIN taikhoan_khach t ON d.khachhang_id = t.id " +
                                 "ORDER BY d.id DESC";
                    ResultSet rs = conn.prepareStatement(sql).executeQuery();
                    while(rs.next()){
                        String tt = rs.getString("trangthai");
                        String color="#f1c40f", txt="Chờ duyệt";
                        if("dangiao".equals(tt)){ color="#3498db"; txt="Đang giao"; }
                        else if("dagiao".equals(tt)){ color="#2ecc71"; txt="Đã giao"; }
                        else if("huy".equals(tt)){ color="#e74c3c"; txt="Hủy"; }
                        String lyDoHuy = rs.getString("ly_do_huy");
                        if(lyDoHuy == null) lyDoHuy = "";
            %>
                <tr>
                    <td style="opacity:0.4; font-weight:700;">#<%=rs.getInt("id")%></td>
                    <td class="cus-info">
                        <small>TK: <%=rs.getString("username") != null ? rs.getString("username") : "—"%></small><br>
                        <b><%=rs.getString("hoten") != null ? rs.getString("hoten") : "—"%></b><br>
                        <span style="color:var(--primary); font-size:10px;"><%=rs.getString("sdt") != null ? rs.getString("sdt") : ""%></span>
                    </td>
                    <td>
                        <div class="addr-cell" title="<%=rs.getString("diachi") != null ? rs.getString("diachi") : ""%>">
                            <%=rs.getString("diachi") != null ? rs.getString("diachi") : "—"%>
                        </div>
                    </td>
                    <td>
                        <b style="color:var(--primary); font-size:15px;">
                            <%=String.format("%,.0f", rs.getDouble("tongtien"))%>₫
                        </b>
                    </td>
                    <td>
                        <div class="status-pill" style="color:<%=color%>;"><%=txt%></div><br>
                        <a href="javascript:void(0)"
                           onclick="editStatus(<%=rs.getInt("id")%>)"
                           style="font-size:9px; color:var(--primary); text-decoration:none; margin-top:5px;
                                  display:inline-block; padding:3px 10px; border-radius:8px;
                                  border:1px solid rgba(0,240,255,0.35);
                                  background:rgba(0,240,255,0.07);
                                  transition:0.3s;"
                           onmouseover="this.style.background='rgba(0,240,255,0.18)'"
                           onmouseout="this.style.background='rgba(0,240,255,0.07)'">
                           Cập nhật
                        </a>
                    </td>
                    <td>
                        <input type="text" class="reason-input"
                               value="<%=lyDoHuy%>"
                               placeholder="..."
                               onchange="saveReason(<%=rs.getInt("id")%>, this.value)">
                    </td>
                    <td style="font-size:10px; opacity:0.5;">
                        <%=new java.text.SimpleDateFormat("dd/MM HH:mm").format(rs.getTimestamp("ngaydat"))%>
                    </td>
                    <td>
                        <div style="display:flex; gap:5px; justify-content:center;">
                            <button class="btn-action btn-edit" title="Sửa đơn"
                                    onclick="editOrder(
                                        '<%=rs.getInt("id")%>',
                                        '<%=rs.getString("hoten")!=null?rs.getString("hoten").replace("'","\\'"):""%>',
                                        '<%=rs.getString("sdt")!=null?rs.getString("sdt"):""%>',
                                        '<%=rs.getString("diachi")!=null?rs.getString("diachi").replace("'","\\'").replace("\n"," "):""%>',
                                        '<%=rs.getLong("tongtien")%>'
                                    )">
                                <i class="fa-solid fa-pencil"></i>
                            </button>
                            <button class="btn-action btn-delete"
                                    onclick="askDelete(<%=rs.getInt("id")%>)"
                                    title="Xóa đơn">
                                <i class="fa-solid fa-trash-can"></i>
                            </button>
                        </div>
                    </td>
                </tr>
            <%  } } %>
            </tbody>
        </table>
    </div>
</div>

<!-- MODAL TẠO ĐƠN -->
<div class="modal" id="addModal">
    <div class="modal-content">
        <span onclick="hideModal('addModal')"
              style="position:absolute;top:15px;right:20px;cursor:pointer;font-size:22px;color:#aaa;">&times;</span>
        <h3 style="color:var(--primary); font-size:18px; margin-bottom:5px;">TẠO ĐƠN MỚI</h3>
        <form method="post">
            <select name="khachhang_id" required>
                <% if(conn!=null){
                       ResultSet rsk = conn.prepareStatement(
                           "SELECT id,username FROM taikhoan_khach ORDER BY username").executeQuery();
                       while(rsk.next()){ %>
                    <option value="<%=rsk.getInt("id")%>"><%=rsk.getString("username")%></option>
                <% } } %>
            </select>
            <input type="text"   name="hoten"    placeholder="Họ tên khách" required>
            <input type="text"   name="sdt"      placeholder="Số điện thoại" required>
            <textarea            name="diachi"   placeholder="Địa chỉ giao hàng" rows="2" required></textarea>
            <input type="number" name="tongtien" placeholder="Tổng tiền (₫)" required>
            <div style="display:flex; gap:10px; margin-top:20px;">
                <button type="submit" name="them" class="btn-liquid" style="flex:1; justify-content:center;">
                    <i class="fas fa-save"></i> LƯU ĐƠN
                </button>
                <button type="button" onclick="hideModal('addModal')"
                        style="flex:1; padding:10px; border-radius:15px; border:1px solid var(--border);
                               background:rgba(255,255,255,0.05); color:#aaa; cursor:pointer; font-weight:700;">
                    HỦY
                </button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL SỬA ĐƠN HÀNG -->
<div class="modal" id="editModal">
    <div class="modal-content" style="width:480px;">
        <span onclick="hideModal('editModal')"
              style="position:absolute;top:15px;right:20px;cursor:pointer;font-size:22px;color:#aaa;">&times;</span>
        <h3 style="color:var(--primary); font-size:18px; margin-bottom:5px;">
            <i class="fas fa-pencil"></i> SỬA ĐƠN HÀNG <span id="editOrderLabel" style="color:rgba(255,255,255,0.4); font-size:14px;"></span>
        </h3>
        <form method="post">
            <input type="hidden" name="id" id="edit_id">
            <label style="font-size:11px;color:rgba(255,255,255,0.4);letter-spacing:1px;text-transform:uppercase;margin-top:16px;display:block;">Họ tên khách</label>
            <input type="text" name="hoten" id="edit_hoten" placeholder="Họ tên khách" required>
            <label style="font-size:11px;color:rgba(255,255,255,0.4);letter-spacing:1px;text-transform:uppercase;margin-top:10px;display:block;">Số điện thoại</label>
            <input type="text" name="sdt" id="edit_sdt" placeholder="Số điện thoại" required>
            <label style="font-size:11px;color:rgba(255,255,255,0.4);letter-spacing:1px;text-transform:uppercase;margin-top:10px;display:block;">Địa chỉ giao hàng</label>
            <textarea name="diachi" id="edit_diachi" placeholder="Địa chỉ" rows="2" required></textarea>
            <label style="font-size:11px;color:rgba(255,255,255,0.4);letter-spacing:1px;text-transform:uppercase;margin-top:10px;display:block;">Tổng tiền (₫)</label>
            <input type="number" name="tongtien" id="edit_tongtien" placeholder="Tổng tiền" required>
            <div style="display:flex; gap:10px; margin-top:22px;">
                <button type="submit" name="suadon" class="btn-liquid" style="flex:1; justify-content:center;">
                    <i class="fas fa-save"></i> LƯU THAY ĐỔI
                </button>
                <button type="button" onclick="hideModal('editModal')"
                        style="flex:1; padding:10px; border-radius:15px; border:1px solid var(--border);
                               background:rgba(255,255,255,0.05); color:#aaa; cursor:pointer; font-weight:700;">
                    HỦY
                </button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL CẬP NHẬT TRẠNG THÁI -->
<div class="modal" id="statusModal">
    <div class="modal-content">
        <span onclick="hideModal('statusModal')"
              style="position:absolute;top:15px;right:20px;cursor:pointer;font-size:22px;color:#aaa;">&times;</span>
        <h3 style="color:var(--primary); font-size:18px; margin-bottom:5px;">CẬP NHẬT TRẠNG THÁI</h3>
        <form method="post">
            <input type="hidden" name="id" id="status_order_id">
            <select name="trangthai">
                <option value="choduyet">⏳ Chờ duyệt</option>
                <option value="dangiao">🚚 Đang giao</option>
                <option value="dagiao">✅ Đã giao</option>
                <option value="huy">❌ Hủy</option>
            </select>
            <div style="display:flex; gap:10px; margin-top:20px;">
                <button type="submit" name="capnhat" class="btn-liquid" style="flex:1; justify-content:center;">
                    <i class="fas fa-check"></i> CẬP NHẬT
                </button>
                <button type="button" onclick="hideModal('statusModal')"
                        style="flex:1; padding:10px; border-radius:15px; border:1px solid var(--border);
                               background:rgba(255,255,255,0.05); color:#aaa; cursor:pointer; font-weight:700;">
                    ĐÓNG
                </button>
            </div>
        </form>
    </div>
</div>

<script>
/* ── MODAL HELPERS ── */
function showModal(id){ document.getElementById(id).style.display='flex'; }
function hideModal(id){ document.getElementById(id).style.display='none'; }
function editStatus(id){
    document.getElementById('status_order_id').value = id;
    showModal('statusModal');
}

/* ── CONFIRM XÓA ── */
let _deleteUrl = '';
function askDelete(id){
    document.getElementById('confirmOrderId').textContent = '#' + id;
    _deleteUrl = 'orders.jsp?xoa=' + id;
    showModal('confirmModal');
}
function doDelete(){
    window.location.href = _deleteUrl;
}

/* ── TOAST ── */
function showToast(msg, type){
    const box = document.getElementById('toastBox');
    const ico = document.getElementById('toastIcon');
    const txt = document.getElementById('toastMsg');

    box.className = 'toast ' + type;
    ico.innerHTML = type==='success'
        ? '<i class="fas fa-check-circle"></i>'
        : '<i class="fas fa-circle-exclamation"></i>';
    txt.textContent = msg;

    box.style.display = 'flex';
    setTimeout(()=>{ box.style.display='none'; }, 3200);
}

/* ── LƯU LÝ DO HỦY ── */
function saveReason(id, val){
    fetch('../UpdateOrderReasonServlet',{
        method:'POST',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'id='+id+'&reason='+encodeURIComponent(val)
    })
    .then(r=>r.json())
    .then(d=>{ if(d.status==='success') showToast('Đã lưu lý do hủy đơn #'+id,'success'); })
    .catch(()=>{ showToast('Không thể lưu lý do!','error'); });
}

function editOrder(id, hoten, sdt, diachi, tongtien){
    document.getElementById('edit_id').value       = id;
    document.getElementById('edit_hoten').value    = hoten;
    document.getElementById('edit_sdt').value      = sdt;
    document.getElementById('edit_diachi').value   = diachi;
    document.getElementById('edit_tongtien').value = tongtien;
    document.getElementById('editOrderLabel').textContent = '#' + id;
    showModal('editModal');
}

/* Đóng modal khi click ra ngoài */
window.onclick = function(e){
    ['addModal','statusModal','confirmModal','editModal'].forEach(id=>{
        const m = document.getElementById(id);
        if(e.target === m) hideModal(id);
    });
}

/* ── HIỆN TOAST SAU REDIRECT ── */
<%
if(thongbao != null && !thongbao.isEmpty()){
    String escapedMsg = thongbao.replace("'","\\'");
%>
window.addEventListener('DOMContentLoaded',()=>{
    showToast('<%=escapedMsg%>', '<%=thongbaoLoai%>');
});
<% } %>
</script>
