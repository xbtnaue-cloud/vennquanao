
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<% request.setCharacterEncoding("UTF-8"); response.setCharacterEncoding("UTF-8"); %>
<%@ page import="java.sql.*,util.DBConnection"%>
<%
    request.setCharacterEncoding("UTF-8");
    Connection conn = null;
    String thongbao = "";
    String thongbaoLoai = "";

    try {
        conn = DBConnection.getConnection();

        // 1. THÊM ĐƠN HÀNG
        if(request.getParameter("them") != null) {
            conn.setAutoCommit(false);
            try {
                String sqlOrder = "INSERT INTO donhang(khachhang_id, tamtinh, phiship, giamgia, ma_giam_gia, phuong_thuc_tt, tongtien, hoten, sdt, diachi, trangthai) VALUES(?,?,?,?,?,?,?,?,?,?,'choduyet')";
                PreparedStatement ps = conn.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS);
                ps.setInt(1, Integer.parseInt(request.getParameter("khachhang_id")));
                ps.setDouble(2, Double.parseDouble(request.getParameter("tamtinh")));
                ps.setDouble(3, Double.parseDouble(request.getParameter("phiship")));
                ps.setDouble(4, Double.parseDouble(request.getParameter("giamgia")));
                ps.setString(5, request.getParameter("ma_giam_gia"));
                ps.setString(6, "cod");
                ps.setDouble(7, Double.parseDouble(request.getParameter("tongtien")));
                ps.setString(8, request.getParameter("hoten"));
                ps.setString(9, request.getParameter("sdt"));
                ps.setString(10, request.getParameter("diachi"));
                ps.executeUpdate();

                ResultSet rsKey = ps.getGeneratedKeys();
                if(rsKey.next()) {
                    int newOrderId = rsKey.getInt(1);
                    String jsonStr = request.getParameter("json_products");
                    if(jsonStr != null && !jsonStr.equals("[]")) {
                        com.google.gson.JsonArray items = com.google.gson.JsonParser.parseString(jsonStr).getAsJsonArray();
                        PreparedStatement psDetail = conn.prepareStatement(
                            "INSERT INTO chitietdonhang(donhang_id, sanpham_id, size_id, mau_id, soluong, gia) VALUES(?,?,?,?,?,?)");
                        for (com.google.gson.JsonElement el : items) {
                            com.google.gson.JsonObject obj = el.getAsJsonObject();
                            psDetail.setInt(1, newOrderId);
                            psDetail.setInt(2, obj.get("id").getAsInt());
                            psDetail.setInt(3, obj.get("sizeId").getAsInt());
                            psDetail.setInt(4, obj.get("mauId").getAsInt());
                            psDetail.setInt(5, obj.get("qty").getAsInt());
                            psDetail.setDouble(6, obj.get("price").getAsDouble());
                            psDetail.executeUpdate();
                        }
                    }
                }
                conn.commit();
                response.sendRedirect("orders.jsp?msg=them_ok"); return;
            } catch (Exception e) {
                if(conn != null) conn.rollback();
                thongbao = "Lỗi lưu: " + e.getMessage(); thongbaoLoai = "error";
            } finally { conn.setAutoCommit(true); }
        }

        // 2. CẬP NHẬT TRẠNG THÁI ĐƠN HÀNG
        if(request.getParameter("capnhat") != null) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                String tt = request.getParameter("trangthai");
                String ldh = request.getParameter("ly_do_huy");
                if(!"huy".equals(tt)) { ldh = null; }

                PreparedStatement ps = conn.prepareStatement("UPDATE donhang SET trangthai=?, ly_do_huy=? WHERE id=?");
                ps.setString(1, tt);
                ps.setString(2, ldh);
                ps.setInt(3, id);
                ps.executeUpdate();
                response.sendRedirect("orders.jsp?msg=capnhat_ok"); return;
            } catch(Exception e) {
                thongbao = "Lỗi cập nhật: " + e.getMessage();
                thongbaoLoai = "error";
            }
        }

    } catch(Exception e) {
        thongbao = "Lỗi hệ thống: " + e.getMessage();
        thongbaoLoai = "error";
    }

    String msgParam = request.getParameter("msg");
    if("capnhat_ok".equals(msgParam)){
        thongbao = "Cập nhật trạng thái thành công!";
        thongbaoLoai = "success";
    } else if("them_ok".equals(msgParam)){
        thongbao = "Tạo đơn hàng mới thành công!";
        thongbaoLoai = "success";
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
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

/* ── LAYOUT ── */
.content { margin-left: 260px; padding: 36px 40px; position: relative; z-index: 1; }
.page-header { margin-bottom: 28px; display: flex; align-items: center; justify-content: space-between; }
.page-title  { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub    { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* ── GLASS BUTTON ── */
.glass-btn-primary {
    padding: 10px 22px; border-radius: 14px;
    border: 1px solid rgba(0,140,255,0.28);
    background: linear-gradient(135deg, rgba(0,120,255,0.38), rgba(0,60,200,0.30));
    color: #fff; font-size: 13.5px; font-weight: 500;
    font-family: 'Outfit', sans-serif; cursor: pointer;
    display: inline-flex; align-items: center; gap: 8px;
    transition: all 0.2s;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.16), 0 4px 20px rgba(0,80,255,0.2);
}
.glass-btn-primary:hover {
    background: linear-gradient(135deg, rgba(0,140,255,0.52), rgba(0,80,220,0.42));
    transform: translateY(-1px);
}

/* ── TABLE CARD ── */
.glass-card {
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(28px) saturate(160%);
    -webkit-backdrop-filter: blur(28px) saturate(160%);
    border: 1px solid rgba(255,255,255,0.10);
    border-radius: 20px;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.10), inset 0 -1px 0 rgba(0,0,0,0.08), 0 20px 60px rgba(0,0,0,0.22);
    overflow: hidden;
}
table { width: 100%; border-collapse: collapse; }
thead tr { background: rgba(255,255,255,0.06); border-bottom: 1px solid rgba(255,255,255,0.08); }
th {
    padding: 13px 14px; font-size: 11px; font-weight: 500;
    letter-spacing: 0.08em; text-transform: uppercase;
    color: rgba(255,255,255,0.36); text-align: left;
}
th.center { text-align: center; }
td {
    padding: 14px 14px; font-size: 13px;
    color: rgba(255,255,255,0.78);
    border-bottom: 1px solid rgba(255,255,255,0.05);
    vertical-align: middle;
}
tr:last-child td { border-bottom: none; }
tbody tr { transition: background 0.15s; }
tbody tr:hover { background: rgba(255,255,255,0.04); }

.id-cell   { color: rgba(255,255,255,0.28); font-size: 12px; font-weight: 500; }
.name-cell { font-weight: 500; color: #fff; }
.sub-text  { font-size: 11px; color: rgba(255,255,255,0.35); margin-top: 2px; }
.money-cell { font-weight: 600; color: #a8c8ff; font-size: 14px; }
.date-cell  { font-size: 11px; color: rgba(255,255,255,0.35); }
.center-cell { text-align: center; }

/* ── STATUS PILLS ── */
.pill { display: inline-block; padding: 3px 11px; border-radius: 20px; font-size: 11px; font-weight: 600; }
.pill-choduyet { background: rgba(255,200,0,0.12);  color: #ffc940; border: 1px solid rgba(255,200,0,0.25); }
.pill-dangiao  { background: rgba(0,140,255,0.12);  color: #60b0ff; border: 1px solid rgba(0,140,255,0.25); }
.pill-dagiao   { background: rgba(0,220,140,0.12);  color: #40e0a0; border: 1px solid rgba(0,220,140,0.25); }
.pill-huy      { background: rgba(255,60,60,0.12);  color: #ff7070; border: 1px solid rgba(255,80,80,0.25); }

.update-link {
    display: inline-block; margin-top: 5px;
    font-size: 10px; color: rgba(0,160,255,0.8);
    border: 1px solid rgba(0,140,255,0.25);
    background: rgba(0,140,255,0.07);
    border-radius: 8px; padding: 2px 9px;
    cursor: pointer; transition: all 0.15s; text-decoration: none;
}
.update-link:hover { background: rgba(0,140,255,0.18); color: #60d0ff; }

.reason-input {
    background: rgba(255,255,255,0.05);
    border: 1px solid rgba(255,255,255,0.10);
    color: rgba(255,255,255,0.7);
    padding: 6px 10px; border-radius: 10px;
    font-size: 11.5px; width: 130px; outline: none;
    transition: 0.2s; font-family: 'Outfit', sans-serif; text-align: center;
}
.reason-input::placeholder { color: rgba(255,255,255,0.22); }
.reason-input:focus {
    border-color: rgba(0,140,255,0.45);
    box-shadow: 0 0 0 3px rgba(0,120,255,0.12);
    background: rgba(255,255,255,0.08);
}

/* ── ROW ACTION BUTTONS ── */
.actions { display: flex; justify-content: center; gap: 7px; }
.btn-row {
    width: 32px; height: 32px; border-radius: 10px;
    display: flex; align-items: center; justify-content: center;
    cursor: pointer; font-size: 13px; transition: all 0.2s; border: none;
}
.btn-detail {
    background: rgba(0,140,255,0.1) !important;
    border: 1px solid rgba(0,140,255,0.3) !important;
    color: #60b0ff !important;
}
.btn-detail:hover { background: rgba(0,140,255,0.25) !important; box-shadow: 0 0 15px rgba(0,140,255,0.3); }

/* ── POPUP ── */
.popup {
    position: fixed; inset: 0;
    background: rgba(0,8,24,0.72);
    backdrop-filter: blur(8px); -webkit-backdrop-filter: blur(8px);
    z-index: 200; display: none; align-items: center; justify-content: center;
}
.popup-box {
    width: 480px;
    background: rgba(0,10,30,0.78);
    backdrop-filter: blur(40px) saturate(180%); -webkit-backdrop-filter: blur(40px) saturate(180%);
    border: 1px solid rgba(0,120,255,0.20);
    border-radius: 24px; padding: 34px;
    box-shadow: inset 0 1px 0 rgba(0,160,255,0.20), inset 1px 0 0 rgba(0,100,255,0.08),
                0 40px 80px rgba(0,0,0,0.55), 0 0 100px rgba(0,80,255,0.08);
    position: relative; overflow: hidden;
}
.popup-box::before {
    content: ''; position: absolute; top: -80px; right: -80px;
    width: 200px; height: 200px;
    background: radial-gradient(circle, rgba(0,100,255,0.20) 0%, transparent 70%);
    pointer-events: none;
}
.popup-box::after {
    content: ''; position: absolute; bottom: -60px; left: -60px;
    width: 160px; height: 160px;
    background: radial-gradient(circle, rgba(0,160,255,0.13) 0%, transparent 70%);
    pointer-events: none;
}
.popup-title {
    font-size: 17px; font-weight: 600; color: #fff;
    margin-bottom: 22px; display: flex; align-items: center; justify-content: space-between;
}
.popup-close {
    width: 28px; height: 28px; border-radius: 50%;
    background: rgba(255,255,255,0.07); border: 1px solid rgba(255,255,255,0.12);
    color: rgba(255,255,255,0.45); display: flex; align-items: center; justify-content: center;
    cursor: pointer; font-size: 13px; transition: all 0.15s;
}
.popup-close:hover { background: rgba(255,80,80,0.18); color: #ff7070; border-color: rgba(255,80,80,0.25); }

.form-row { margin-bottom: 14px; }
.form-label {
    display: block; font-size: 11px; font-weight: 500;
    color: rgba(255,255,255,0.36); text-transform: uppercase;
    letter-spacing: 0.07em; margin-bottom: 7px;
}
.form-field {
    width: 100%; padding: 10px 14px;
    background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.10);
    border-radius: 12px; color: #e8f0fe; font-size: 13.5px;
    font-family: 'Outfit', sans-serif; outline: none; transition: all 0.2s;
    -webkit-appearance: none; appearance: none;
}
.form-field::placeholder { color: rgba(255,255,255,0.22); }
.form-field:focus {
    background: rgba(255,255,255,0.10); border-color: rgba(0,140,255,0.45);
    box-shadow: 0 0 0 3px rgba(0,120,255,0.12);
}
.form-field option { background: #001433; }
textarea.form-field { resize: vertical; min-height: 72px; }
.form-grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }

.modal-actions {
    display: flex; gap: 10px; margin-top: 22px; padding-top: 18px;
    border-top: 1px solid rgba(255,255,255,0.07);
}
.btn-save {
    flex: 1; padding: 11px; border-radius: 14px;
    border: 1px solid rgba(0,140,255,0.25);
    background: linear-gradient(135deg, rgba(0,120,255,0.38), rgba(0,60,200,0.30));
    color: #fff; font-size: 14px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.15); transition: all 0.2s;
}
.btn-save:hover { background: linear-gradient(135deg, rgba(0,140,255,0.52), rgba(0,80,220,0.42)); transform: translateY(-1px); }
.btn-cancel-modal {
    padding: 11px 20px; border-radius: 14px;
    background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.10);
    color: rgba(255,255,255,0.45); font-size: 14px;
    cursor: pointer; font-family: 'Outfit', sans-serif; transition: all 0.2s;
}
.btn-cancel-modal:hover { background: rgba(255,255,255,0.12); color: rgba(255,255,255,0.8); }

/* ── TOAST ── */
.toast {
    position: fixed; top: 28px; right: 28px;
    padding: 14px 22px; border-radius: 16px;
    backdrop-filter: blur(24px); z-index: 10000;
    font-size: 13px; font-weight: 500;
    display: none; align-items: center; gap: 10px;
    min-width: 260px; animation: slideInToast 0.35s ease;
    font-family: 'Outfit', sans-serif;
}
.toast.success {
    background: rgba(0,220,140,0.12); border: 1px solid rgba(0,220,140,0.30);
    color: #40e0a0; box-shadow: 0 0 28px rgba(0,200,120,0.14);
}
.toast.error {
    background: rgba(255,60,60,0.12); border: 1px solid rgba(255,80,80,0.28);
    color: #ff7070; box-shadow: 0 0 28px rgba(255,60,60,0.14);
}
@keyframes slideInToast {
    from { transform: translateX(110%); opacity: 0; }
    to   { transform: translateX(0);    opacity: 1; }
}
.empty-row td { text-align: center; padding: 50px 20px; color: rgba(255,255,255,0.28); font-size: 14px; }

/* ── DETAIL POPUP ── */
#detailPopup .popup-box { width: 950px; max-width: 95vw; padding: 30px; }
.summary-row {
    display: flex; justify-content: space-between; align-items: center;
    padding: 20px; margin-top: 15px;
    border-top: 1px solid rgba(255,255,255,0.1);
    background: rgba(255,255,255,0.03); border-radius: 16px;
}
.summary-item { display: flex; flex-direction: column; gap: 4px; }
.summary-label { font-size: 11px; color: rgba(255,255,255,0.4); text-transform: uppercase; letter-spacing: 1px; }
.summary-value { font-size: 14px; font-weight: 600; color: #fff; white-space: nowrap; }
.summary-total { padding-left: 25px; border-left: 1px solid rgba(255,255,255,0.1); }
/* ── PRINT POPUP CUSTOM ── */
.print-box {
    width: 360px;
    text-align: center;
    padding: 28px;
}

/* layout nút */
.print-actions {
    display: flex;
    flex-direction: column;
    gap: 14px;
    margin-top: 20px;
}

/* nút chung */
.btn-print {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 10px;

    padding: 14px;
    border-radius: 16px;
    font-weight: 600;
    font-size: 14px;

    border: 1px solid transparent;
    cursor: pointer;

    transition: all 0.25s ease;
}

/* icon */
.btn-print i {
    font-size: 14px;
}

/* ── BLUE (TẠI QUẦY) ── */
.btn-print-blue {
    background: linear-gradient(135deg, rgba(0,140,255,0.35), rgba(0,60,200,0.25));
    border: 1px solid rgba(0,140,255,0.35);
    color: #60b0ff;
    box-shadow: 0 0 20px rgba(0,140,255,0.15);
}

.btn-print-blue:hover {
    background: linear-gradient(135deg, rgba(0,140,255,0.55), rgba(0,80,220,0.4));
    transform: translateY(-2px);
    box-shadow: 0 0 30px rgba(0,140,255,0.35);
}

/* ── GREEN (SHIP) ── */
.btn-print-green {
    background: linear-gradient(135deg, rgba(0,220,140,0.25), rgba(0,160,100,0.2));
    border: 1px solid rgba(0,220,140,0.35);
    color: #40e0a0;
    box-shadow: 0 0 20px rgba(0,200,120,0.12);
}

.btn-print-green:hover {
    background: linear-gradient(135deg, rgba(0,220,140,0.45), rgba(0,180,120,0.35));
    transform: translateY(-2px);
    box-shadow: 0 0 30px rgba(0,220,140,0.3);
}
.btn-print-action {
    background: rgba(0,220,140,0.1);
    border: 1px solid rgba(0,220,140,0.3);
    color: #40e0a0;
}

.btn-print-action:hover {
    background: rgba(0,220,140,0.25);
    box-shadow: 0 0 15px rgba(0,220,140,0.3);
}
</style>
</head>
<body>
<jsp:include page="menu.jsp"/>

<!-- ── TOAST ── -->
<div class="toast" id="toastBox">
    <span id="toastIcon"></span>
    <span id="toastMsg"></span>
</div>

<div class="prism-accent"></div>

<div class="content">
    <div class="page-header">
    <div>
        <div class="page-title">Quản lý đơn hàng</div>
        <div class="page-sub">Theo dõi và xử lý tất cả đơn hàng VennShop</div>
    </div>
    
    <div style="display: flex; gap: 12px; align-items: center;">
        <div style="position: relative;">
            <i class="fas fa-search" style="position: absolute; left: 12px; top: 50%; transform: translateY(-50%); color: rgba(255,255,255,0.3); font-size: 13px;"></i>
            <input type="text" id="orderSearchInput" onkeyup="searchOrder()" 
                   placeholder="Tìm ID, Tên, SĐT..." 
                   style="width: 220px; padding: 9px 12px 9px 35px; background: rgba(255,255,255,0.05); border-radius: 20px; border: 1px solid rgba(255,255,255,0.1); font-size: 13px; color: #fff; outline: none;">
        </div>
        
        <button class="glass-btn-primary" onclick="openPopup('addPopup')">＋ Tạo đơn mới</button>
    </div>
</div>

    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th style="width:70px;">ID</th>
                    <th>Khách hàng</th>
                    <th>Địa chỉ giao</th>
                    <th>Tổng tiền</th>
                    <th class="center">Trạng thái</th>
                    <th class="center">Lý do hủy</th>
                    <th>Ngày đặt</th>
                    <th class="center" style="width:100px;">Hành động</th>
                </tr>
            </thead>
            <tbody>
            <%
    boolean hasRows = false;
    if(conn != null) {
        String sql = "SELECT d.*, t.username FROM donhang d " +
                     "LEFT JOIN taikhoan_khach t ON d.khachhang_id = t.id " +
                     "ORDER BY d.id DESC";
        ResultSet rs = conn.prepareStatement(sql).executeQuery();
        while(rs.next()){
            hasRows = true;
            
            // --- ĐÂY LÀ ĐOẠN SỬA ---
            int khId = rs.getInt("khachhang_id");
            String uname = rs.getString("username");
            
            // Nếu là ID 1 thì ép tên hiển thị là Khách vãng lai
            if (khId == 1) {
                uname = "Khách ngoài (Vãng lai)";
            } else {
                uname = (uname != null) ? uname : "—";
            }
            
            String hoten  = rs.getString("hoten")   != null ? rs.getString("hoten")   : "Chưa nhập tên";
            String sdt    = rs.getString("sdt")     != null ? rs.getString("sdt")     : "";
            // ------------------------

            String tt = rs.getString("trangthai");
            String pillClass = "pill-choduyet", pillText = "Chờ duyệt";
            if("dangiao".equals(tt))  { pillClass="pill-dangiao"; pillText="Đang giao"; }
            else if("dagiao".equals(tt))  { pillClass="pill-dagiao"; pillText="Đã giao"; }
            else if("huy".equals(tt))     { pillClass="pill-huy";    pillText="Đã hủy"; }
            
            String lyDoHuy = rs.getString("ly_do_huy"); if(lyDoHuy==null) lyDoHuy="";
            String diachi = rs.getString("diachi")  != null ? rs.getString("diachi")  : "—";
%>
                <tr>
                    <td class="id-cell">#<%=rs.getInt("id")%></td>
                    <td>
                        <div class="name-cell"><%=hoten%></div>
                        <div class="sub-text">TK: <%=uname%> &nbsp;·&nbsp; <%=sdt%></div>
                    </td>
                    <td style="max-width:160px;font-size:12px;color:rgba(255,255,255,0.55);">
                        <%=diachi.length()>50 ? diachi.substring(0,50)+"…" : diachi%>
                    </td>
                    <td class="money-cell"><%=String.format("%,.0f", rs.getDouble("tongtien"))%>₫</td>
                    <td class="center-cell">
                        <span class="pill <%=pillClass%>"><%=pillText%></span><br>
                        <a class="update-link" onclick="openStatus(<%=rs.getInt("id")%>)">Cập nhật</a>
                    </td>
                    <td class="center-cell">
                        <input type="text" class="reason-input"
                               value="<%=lyDoHuy%>" placeholder="..."
                               onchange="saveReason(<%=rs.getInt("id")%>, this.value)">
                    </td>
                    <td class="date-cell">
                        <%=new java.text.SimpleDateFormat("dd/MM/yy HH:mm").format(rs.getTimestamp("ngaydat"))%>
                    </td>
                    <td>
    <div class="actions">
        
        <!-- XEM CHI TIẾT -->
        <button class="btn-row btn-detail" title="Xem chi tiết"
            onclick="viewOrderDetail(<%=rs.getInt("id")%>)">
            <i class="fa-regular fa-eye"></i>
        </button>

        <!-- IN HOÁ ĐƠN -->
        <button class="btn-row btn-print-action"
    onclick="openPrintPopup(<%=rs.getInt("id")%>)">
    <i class="fa-solid fa-print"></i>
</button>

    </div>
</td>
                </tr>
            <% } }
               if(!hasRows){ %>
                <tr class="empty-row"><td colspan="8">Chưa có đơn hàng nào</td></tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>


<!-- ====== POPUP: TẠO ĐƠN MỚI ====== -->
<div class="popup" id="addPopup" style="position:fixed;inset:0;background:rgba(0,0,0,0.85);backdrop-filter:blur(10px);z-index:9999;display:none;align-items:center;justify-content:center;">
    <div class="popup-box" style="width:1000px;max-height:90vh;background:#000d1f;border:1px solid rgba(0,240,255,0.2);border-radius:24px;padding:30px;display:flex;flex-direction:column;overflow:hidden;box-shadow:0 50px 100px rgba(0,0,0,0.5);">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:20px;flex-shrink:0;">
            <span style="font-size:18px;font-weight:800;letter-spacing:1px;color:#fff;">TẠO ĐƠN HÀNG MỚI</span>
            <div style="cursor:pointer;color:rgba(255,255,255,0.5);font-size:20px;" onclick="closePopup('addPopup')">✕</div>
        </div>

        <form method="post" id="formAddOrder" style="display:flex;flex-direction:column;flex:1;overflow:hidden;">
            <div style="display:grid;grid-template-columns:1fr 1fr;gap:30px;flex:1;overflow-y:auto;padding-right:10px;">

                <!-- CỘT TRÁI: THÔNG TIN KHÁCH -->
                <div>
                    <p style="font-size:11px;color:#00f0ff;font-weight:800;margin-bottom:15px;letter-spacing:1px;">① KHÁCH HÀNG SHIP</p>
                    <select class="form-field" name="khachhang_id" id="add_select_khachhang">
                        <option value="1" data-hoten="Khách lẻ" data-sdt="" data-diachi="">-- Khách vãng lai --</option>
                        <% if(conn != null) {
                            ResultSet rsk = conn.createStatement().executeQuery("SELECT id, username FROM taikhoan_khach WHERE id != 1");
                            while(rsk.next()){ %>
                            <option value="<%=rsk.getInt("id")%>" data-hoten="<%=rsk.getString("username")%>"><%=rsk.getString("username")%></option>
                        <% } } %>
                    </select>
                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:10px;">
                        <input class="form-field" type="text" name="hoten" id="add_hoten" placeholder="Họ tên" required>
                        <input class="form-field" type="text" name="sdt"   id="add_sdt"   placeholder="SĐT"    required>
                    </div>
                    <textarea class="form-field" name="diachi" id="add_diachi" placeholder="Địa chỉ giao hàng" style="height:70px;margin-top:10px;resize:none;"></textarea>
                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:15px;">
                        <div>
                            <label style="font-size:10px;color:rgba(255,255,255,0.4);display:block;margin-bottom:5px;">PHÍ SHIP</label>
                            <input class="form-field" type="number" name="phiship" id="add_phiship" value="0" oninput="calculateFinalTotal()">
                        </div>
                        <div>
                            <label style="font-size:10px;color:rgba(255,255,255,0.4);display:block;margin-bottom:5px;">MÃ GIẢM GIÁ</label>
                            <div style="display:flex;gap:5px;">
                                <input class="form-field" type="text" name="ma_giam_gia" id="promo-input-add" placeholder="Mã..." style="margin-bottom:0;">
                                <button type="button" onclick="checkPromoAdd()" style="background:#00f0ff;color:#000;border:none;padding:0 12px;border-radius:10px;font-weight:800;font-size:10px;cursor:pointer;">CHECK</button>
                            </div>
                        </div>
                    </div>
                    <input type="hidden" name="giamgia" id="add_giamgia" value="0">
                </div>

                <!-- CỘT PHẢI: SẢN PHẨM -->
                <div style="background:rgba(255,255,255,0.02);padding:20px;border-radius:18px;border:1px solid rgba(255,255,255,0.05);display:flex;flex-direction:column;">
                    <p style="font-size:11px;color:#34c759;font-weight:800;margin-bottom:15px;letter-spacing:1px;">② DANH SÁCH MÓN HÀNG</p>
                    <select class="form-field" id="sel_prod" onchange="updatePriceByVariant()">
    <option value="">-- Chọn sản phẩm --</option>
                        <% if(conn != null) {
                           ResultSet rsP = conn.createStatement().executeQuery("SELECT id, tensp, gia FROM sanpham");
                           while(rsP.next()){ %>
                            <option value="<%=rsP.getInt("id")%>" data-price="<%=rsP.getDouble("gia")%>"><%=rsP.getString("tensp")%></option>
                        <% } } %>
                    </select>
                    
                    <div style="display:grid;grid-template-columns:1fr 1fr 60px;gap:8px;margin:10px 0;">
                        <select class="form-field" id="sel_size" onchange="onChangeSize()">
                            <% if(conn != null){ ResultSet rsS = conn.createStatement().executeQuery("SELECT * FROM size"); while(rsS.next()){ %>
                            <option value="<%=rsS.getInt("id")%>"><%=rsS.getString("ten_size")%></option><% } } %>
                        </select>
                        <select class="form-field" id="sel_mau" onchange="onChangeMau()">
                            <% if(conn != null){ ResultSet rsM = conn.createStatement().executeQuery("SELECT * FROM mau"); while(rsM.next()){ %>
                            <option value="<%=rsM.getInt("id")%>"><%=rsM.getString("ten_mau")%></option><% } } %>
                        </select>
                        <input type="number" class="form-field" id="sel_qty" value="1" min="1" style="margin-bottom:0;">
                    </div>
                    <button type="button" onclick="addToTempList()" style="width:100%;height:40px;background:rgba(52,199,89,0.15);color:#34c759;border:1px solid #34c759;border-radius:12px;font-weight:800;cursor:pointer;transition:0.2s;">＋ THÊM VÀO ĐƠN</button>
                    <div style="margin-top:15px;flex:1;min-height:100px;max-height:200px;overflow-y:auto;">
                        <table style="width:100%;border-collapse:collapse;font-size:12px;">
                            <tbody id="tempListBody"></tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- FOOTER FORM -->
            <div style="margin-top:20px;padding-top:20px;border-top:1px solid rgba(255,255,255,0.1);display:flex;justify-content:space-between;align-items:center;flex-shrink:0;">
                <div style="display:flex;gap:30px;">
                    <div style="display:flex;flex-direction:column;">
                        <span style="font-size:10px;color:rgba(255,255,255,0.4);">GIẢM GIÁ</span>
                        <span id="display_giamgia_txt" style="font-size:16px;font-weight:700;color:#34c759;">-0₫</span>
                    </div>
                    <div style="display:flex;flex-direction:column;">
                        <span style="font-size:10px;color:#00f0ff;font-weight:800;">TỔNG THANH TOÁN</span>
                        <span id="display_tongtien" style="font-size:26px;font-weight:900;color:#fff;">0₫</span>
                    </div>
                </div>
                <input type="hidden" id="add_tongtien"     name="tongtien"     value="0">
                <input type="hidden" id="add_tamtinh_val"  name="tamtinh"      value="0">
                <input type="hidden"                        name="json_products" id="val_json" value="[]">
                <button type="submit" name="them" style="background:#00f0ff;color:#000;border:none;padding:15px 40px;border-radius:14px;font-weight:900;font-size:14px;cursor:pointer;box-shadow:0 10px 25px rgba(0,240,255,0.25);">LƯU ĐƠN HÀNG</button>
            </div>
        </form>
    </div>
</div>


<!-- ====== POPUP: CẬP NHẬT TRẠNG THÁI ====== -->
<div class="popup" id="statusPopup">
    <div class="popup-box" style="width:380px;">
        <div class="popup-title">
            ↻ Cập nhật trạng thái
            <div class="popup-close" onclick="closePopup('statusPopup')">✕</div>
        </div>
        <form method="post" action="orders.jsp">
            <input type="hidden" name="capnhat" value="1">
            <input type="hidden" id="status_order_id" name="id">
            <div class="form-row">
                <label class="form-label">Trạng thái đơn hàng</label>
                <select class="form-field" name="trangthai" id="status_select" onchange="toggleCancelReason()">
                    <option value="choduyet">Chờ duyệt</option>
                    <option value="dangiao">Đang giao</option>
                    <option value="dagiao">Đã giao</option>
                    <option value="huy">Hủy đơn</option>
                </select>
            </div>
            <div class="form-row" id="reason_row" style="display:none;">
                <label class="form-label">Lý do hủy đơn</label>
                <textarea class="form-field" name="ly_do_huy" id="status_ly_do"
                    placeholder="VD: Khách đổi ý, Hết hàng..." style="height:80px;"></textarea>
            </div>
            <div class="modal-actions">
                <button type="submit" class="btn-save">Xác nhận</button>
                <button type="button" class="btn-cancel-modal" onclick="closePopup('statusPopup')">Hủy</button>
            </div>
        </form>
    </div>
</div>


<!-- ====== POPUP: CHI TIẾT ĐƠN HÀNG ====== -->
<div class="popup" id="detailPopup">
    <div class="popup-box" style="width:1000px;max-height:90vh;display:flex;flex-direction:column;">
        <div class="popup-title">
            <div style="display: flex; align-items: center; gap: 10px;">
                <span>📦 Chi tiết đơn hàng</span>
                <span id="labelOrderId" style="color: #a8ffcd;"></span>
            </div>
            <div class="popup-close" onclick="closePopup('detailPopup')">✕</div>
        </div>
        
        <div style="max-height:400px;overflow-y:auto;margin-top:15px;border-radius:12px;background:rgba(0,0,0,0.2);">
            <table style="width:100%;border-collapse:collapse;">
                <thead style="position:sticky;top:0;background:#001433;z-index:5;">
                    <tr>
                        <th style="padding:12px; width: 80px;">Ảnh</th>
                        <th style="padding:12px;">Sản phẩm</th>
                        <th class="center">Size</th>
                        <th class="center">Màu sắc</th>
                        <th class="center">SL</th>
                        <th class="center">Giá bán</th>
                        <th class="center">Thành tiền</th>
                    </tr>
                </thead>
                <tbody id="detailBody"></tbody>
            </table>
        </div>
        <div id="detailSummary"></div>
    </div>
</div>


<div class="popup" id="printPopup">
    <div class="popup-box print-box">
        
        <div class="popup-title">
            🖨 Chọn kiểu in
            <div class="popup-close" onclick="closePopup('printPopup')">✕</div>
        </div>

        <input type="hidden" id="printOrderId">

        <div class="print-actions">
            
            <button class="btn-print btn-print-blue" onclick="printType('taiquay')">
                <i class="fa-solid fa-receipt"></i>
                <span>In tại quầy</span>
            </button>

            <button class="btn-print btn-print-green" onclick="printType('ship')">
                <i class="fa-solid fa-box"></i>
                <span>In giao hàng</span>
            </button>

        </div>

    </div>
</div>


<script>
/* ── POPUP ── */
function openPopup(id) {
    document.getElementById(id).style.display = 'flex';
    if(id === 'addPopup') {
        tempItems = [];
        document.getElementById('tempListBody').innerHTML = '';
        document.getElementById('add_tamtinh_val').value = 0;
        document.getElementById('add_giamgia').value = 0;
        document.getElementById('display_giamgia_txt').innerText = "-0₫";
        document.getElementById('add_phiship').value = 0;
        calculateFinalTotal();
    }
}
function closePopup(id) { document.getElementById(id).style.display = 'none'; }

/* ── CLICK OUTSIDE ── */
document.addEventListener('DOMContentLoaded', function(){
    ['addPopup','statusPopup','detailPopup'].forEach(function(id){
        var el = document.getElementById(id);
        if(el) el.addEventListener('click', function(e){ if(e.target === el) closePopup(id); });
    });

    <% if(!thongbao.isEmpty()){ %>
    showToast("<%=thongbao%>", "<%=thongbaoLoai%>");
    <% } %>
});

/* ── AUTO FILL KHÁCH ── */
document.getElementById('add_select_khachhang').addEventListener('change', function() {
    const opt = this.options[this.selectedIndex];
    document.getElementById('add_hoten').value  = opt.dataset.hoten  || '';
    document.getElementById('add_sdt').value    = opt.dataset.sdt    || '';
    document.getElementById('add_diachi').value = opt.dataset.diachi || '';
});

/* ── GIỎ HÀNG ── */
function addToTempList() {
    const p = document.getElementById('sel_prod');
    const s = document.getElementById('sel_size');
    const m = document.getElementById('sel_mau');
    const q = document.getElementById('sel_qty');

    if (!p.value) return alert("Vui lòng chọn sản phẩm!");

    // ✅ Ưu tiên dùng giá từ biến global (được set sau khi fetch xong)
    const currentPrice = window._currentPrice 
        || parseFloat(p.options[p.selectedIndex].dataset.price) 
        || 0;

    if (!s.value || !m.value) return alert("Vui lòng chọn size và màu!");

    tempItems.push({
        id:       parseInt(p.value),
        name:     p.options[p.selectedIndex].text,
        price:    currentPrice,
        sizeId:   parseInt(s.value),
        sizeName: s.options[s.selectedIndex].text,
        mauId:    parseInt(m.value),
        mauName:  m.options[m.selectedIndex].text,
        qty:      parseInt(q.value) || 1
    });

    renderTempCart();
}

function renderTempCart() {
    let html = '', sub = 0;
    tempItems.forEach((it, i) => {
        sub += it.price * it.qty;
        html += `<tr>
            <td style="padding:8px 0;color:#fff;">${it.name} (${it.sizeName} - ${it.mauName})</td>
            <td style="text-align:right;">${it.qty} x ${it.price.toLocaleString()}₫</td>
            <td style="color:#ff7070;cursor:pointer;" onclick="removeItem(${i})">✕</td>
        </tr>`;
    });
    document.getElementById('tempListBody').innerHTML = html;
    document.getElementById('add_tamtinh_val').value = sub;
    calculateFinalTotal();
    checkPromoAdd();
}

function removeItem(index) { tempItems.splice(index, 1); renderTempCart(); }

/* ── TÍNH TIỀN ── */
function calculateFinalTotal() {
    const sub  = parseFloat(document.getElementById('add_tamtinh_val').value) || 0;
    const ship = parseFloat(document.getElementById('add_phiship').value) || 0;
    const dis  = parseFloat(document.getElementById('add_giamgia').value) || 0;
    const final = Math.max(0, sub + ship - dis);
    document.getElementById('add_tongtien').value    = final;
    document.getElementById('display_tongtien').innerText = final.toLocaleString() + '₫';
    const jsonInput = document.getElementById('val_json');
    if(jsonInput) jsonInput.value = JSON.stringify(tempItems);
}

/* ── PROMO ── */
var ADD_PROMOS = {
<%
    try {
        ResultSet rsP2 = conn.createStatement().executeQuery(
            "SELECT ma_code, phan_tram_giam FROM magiamgia WHERE trang_thai=1 AND ngay_het_han > NOW()");
        while(rsP2.next()){
%>
    '<%=rsP2.getString("ma_code")%>': <%=rsP2.getDouble("phan_tram_giam")%>,
<% } } catch(Exception e) {} %>
};

function checkPromoAdd() {
    const code = document.getElementById('promo-input-add').value.trim().toUpperCase();
    const sub  = parseFloat(document.getElementById('add_tamtinh_val').value) || 0;
    if(!code) { updateDiscount(0); return; }
    if(ADD_PROMOS[code]) {
        const pct = ADD_PROMOS[code];
        updateDiscount(sub * pct);
        showToast("Áp dụng mã " + (pct * 100) + "%", "success");
    } else {
        updateDiscount(0);
        showToast("Mã không hợp lệ", "error");
    }
}
function updateDiscount(amount) {
    document.getElementById('add_giamgia').value = amount;
    document.getElementById('display_giamgia_txt').innerText = "-" + amount.toLocaleString() + "₫";
    calculateFinalTotal();
}

/* ── TRẠNG THÁI ── */
function openStatus(id) {
    document.getElementById('status_order_id').value = id;
    document.getElementById('status_select').value = 'choduyet';
    document.getElementById('status_ly_do').value = '';
    document.getElementById('reason_row').style.display = 'none';
    document.getElementById('statusPopup').style.display = 'flex';
}
function toggleCancelReason() {
    const status = document.getElementById('status_select').value;
    const row    = document.getElementById('reason_row');
    const input  = document.getElementById('status_ly_do');
    if(status === 'huy') { row.style.display = 'block'; input.setAttribute('required','true'); }
    else                  { row.style.display = 'none';  input.removeAttribute('required'); input.value = ''; }
}
function saveReason(id, val) {
    fetch('updateOrderReason.jsp?id=' + id + '&reason=' + encodeURIComponent(val))
    .then(r => r.text())
    .then(data => { if(data.trim()==="success") showToast("Đã lưu lý do hủy","success"); });
}

/* ── CHI TIẾT ĐƠN ── */
function viewOrderDetail(id) {
    document.getElementById('labelOrderId').innerText = '#' + id;
    document.getElementById('detailBody').innerHTML = '<tr><td colspan="6">Đang tải...</td></tr>';
    openPopup('detailPopup');
    fetch('order_detail.jsp?id=' + id)
    .then(r => r.text())
    .then(html => {
        document.getElementById('detailBody').innerHTML = html;
        const ds = document.getElementById('data-summary');
        if(ds) { document.getElementById('detailSummary').innerHTML = ds.innerHTML; ds.remove(); }
    });
}

/* ── TOAST ── */
function showToast(msg, type) {
    const box = document.getElementById('toastBox');
    box.className = 'toast ' + type;
    document.getElementById('toastMsg').innerText = msg;
    box.style.display = 'flex';
    setTimeout(() => box.style.display = 'none', 3000);
}

//Khi đổi màu hoặc size → cập nhật giá đúng
// Cập nhật giá đúng khi người dùng chọn Màu hoặc Size
let cachedData = null;

/* ── Khi đổi SẢN PHẨM: fetch data, render màu, rồi trigger đổi màu ── */
function updatePriceByVariant() {
    const prodSelect = document.getElementById('sel_prod');
    const spId = prodSelect.value;
    if (!spId) return;

    const contextPath = "<%=request.getContextPath()%>";

    if (!cachedData || String(cachedData.id) !== String(spId)) {
        cachedData = null;
        fetch(contextPath + "/ProductDetailServlet?id=" + spId)
            .then(res => {
                if (!res.ok) throw new Error("Server lỗi " + res.status);
                return res.json();
            })
            .then(data => {
                cachedData = data;

                // 1. Render danh sách MÀU
                const mauSelect = document.getElementById('sel_mau');
                mauSelect.innerHTML = '';
                (data.listMau || []).forEach(m => {
                    const opt = document.createElement('option');
                    opt.value = m.id;
                    opt.textContent = m.ten;
                    mauSelect.appendChild(opt);
                });

                // 2. Trigger onChangeMau để render size + giá đúng cho màu đầu tiên
                onChangeMau();
            })
            .catch(err => {
                console.error("Lỗi fetch:", err);
                // Fallback: dùng giá gốc, không disable nút
                updateButton(999);
            });
    } else {
        onChangeMau();
    }
}

/* ── Khi đổi MÀU: lọc size có hàng của màu đó + cập nhật giá ── */
function onChangeMau() {
    if (!cachedData) return;

    const mauSelect  = document.getElementById('sel_mau');
    const sizeSelect = document.getElementById('sel_size');
    const mauId = parseInt(mauSelect.value) || 0;

    // Lọc chỉ các size tồn tại (soluong >= 0) của màu này
    const sizesOfMau = (cachedData.variants || []).filter(v => v.mauId === mauId);

    sizeSelect.innerHTML = '';
    sizesOfMau.forEach(v => {
        // Tìm tên size từ listSize
        const sizeInfo = (cachedData.listSize || []).find(s => s.id === v.sizeId);
        if (!sizeInfo) return;
        const opt = document.createElement('option');
        opt.value = v.sizeId;
        opt.textContent = sizeInfo.ten;
        opt.dataset.soluong = v.soluong;
        opt.dataset.gia = v.gia;
        sizeSelect.appendChild(opt);
    });

    // Trigger tính giá + tồn kho cho size đầu tiên
    onChangeSize();
}

/* ── Khi đổi SIZE: cập nhật giá + tồn kho ── */
function onChangeSize() {
    if (!cachedData) return;

    const prodSelect = document.getElementById('sel_prod');
    const mauSelect  = document.getElementById('sel_mau');
    const sizeSelect = document.getElementById('sel_size');

    const mauId  = parseInt(mauSelect.value)  || 0;
    const sizeId = parseInt(sizeSelect.value) || 0;

    let giaCuoi = parseFloat(cachedData.gia) || 0;
    let tonKho  = 0;

    // ✅ Ép kiểu rõ ràng khi so sánh vì JSON có thể trả number hoặc string
    const variant = (cachedData.variants || []).find(
        v => parseInt(v.mauId) === mauId && parseInt(v.sizeId) === sizeId
    );

    console.log("DEBUG variants:", cachedData.variants);
    console.log("DEBUG tìm:", { mauId, sizeId }, "→ kết quả:", variant);

    if (variant) {
        giaCuoi = variant.gia > 0 ? parseFloat(variant.gia) : giaCuoi;
        tonKho  = parseInt(variant.soluong) || 0;
    }

    // ✅ Lưu giá vào dataset để addToTempList() đọc được
    prodSelect.options[prodSelect.selectedIndex].dataset.price = giaCuoi;
    // ✅ Lưu thêm vào biến global để addToTempList() không bị race condition
    window._currentPrice  = giaCuoi;
    window._currentTonKho = tonKho;

    updateButton(tonKho);
}

/* ── Cập nhật nút THÊM ── */
function updateButton(tonKho) {
    const btnThem = document.querySelector('button[onclick="addToTempList()"]');
    if (!btnThem) return;

    // ✅ Ép kiểu int phòng trường hợp truyền vào string/undefined
    tonKho = parseInt(tonKho) || 0;

    if (tonKho <= 0) {
        btnThem.disabled = true;
        btnThem.innerText = "HẾT HÀNG (Kho: 0)";
        btnThem.style.opacity = "0.5";
        btnThem.style.cursor = "not-allowed";
    } else {
        btnThem.disabled = false;
        btnThem.innerText = `＋ THÊM VÀO ĐƠN (Còn: ${tonKho})`;  // ✅ số hiện ra đây
        btnThem.style.opacity = "1";
        btnThem.style.cursor = "pointer";
    }
}

function searchOrder() {
    let input = document.getElementById("orderSearchInput");
    let filter = input.value.toUpperCase();
    let table = document.querySelector("table");
    let tr = table.getElementsByTagName("tr");

    for (let i = 1; i < tr.length; i++) {
        // Cột ID (index 0)
        let tdId = tr[i].getElementsByTagName("td")[0];
        // Cột Khách hàng (index 1 - chứa cả tên và SĐT trong div name-cell và sub-text)
        let tdCustomer = tr[i].getElementsByTagName("td")[1];
        
        if (tdId || tdCustomer) {
            let idText = tdId.textContent || tdId.innerText;
            let customerText = tdCustomer.textContent || tdCustomer.innerText;
            
            // Nếu filter khớp với ID hoặc khớp với bất kỳ chữ nào trong cột Khách hàng (Tên/SĐT)
            if (idText.toUpperCase().indexOf(filter) > -1 || 
                customerText.toUpperCase().indexOf(filter) > -1) {
                tr[i].style.display = "";
            } else {
                tr[i].style.display = "none";
            }
        }
    }
}

function openPrintPopup(orderId) {
    document.getElementById('printOrderId').value = orderId;

    // 👉 MỞ popup in (KHÔNG LIÊN QUAN detail nữa)
    document.getElementById('printPopup').style.display = 'flex';
}

function printType(type) {
    const id = document.getElementById('printOrderId').value;

    if(type === "taiquay") {
        window.open('print_invoice.jsp?id=' + id, '_blank');
    }
    else if(type === "ship") {
        window.open('print_ship.jsp?id=' + id, '_blank');
    }

    closePopup('printPopup');
}
</script>
</body>
</html>
