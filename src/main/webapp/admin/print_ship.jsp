<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,java.text.SimpleDateFormat,util.DBConnection"%>

<%
    request.setCharacterEncoding("UTF-8");

    String id = request.getParameter("id");
    Connection conn = DBConnection.getConnection();

    String sql = "SELECT * FROM donhang WHERE id=?";
    PreparedStatement ps = conn.prepareStatement(sql);
    ps.setString(1, id);
    ResultSet rsOrder = ps.executeQuery();

    if(rsOrder.next()){
    String pttt = rsOrder.getString("phuong_thuc_tt");
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    String ngay = sdf.format(new java.util.Date());
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Đơn ship #<%=id%></title>

<style>
@page { size: 80mm auto; margin: 0; }

body {
    width: 72mm;
    margin: auto;
    font-family: monospace;
    font-size: 12px;
}

.center { text-align:center; }
.bold { font-weight:bold; }
.line { border-top:1px dashed #000; margin:6px 0; }

.box {
    border:1px solid #000;
    padding:5px;
    margin-top:5px;
}

table { width:100%; border-collapse: collapse; }
th { border-bottom:1px solid #000; font-size:11px; }
td { padding:3px 0; font-size:11px; }

.right { text-align:right; }
.total { font-size:14px; font-weight:bold; }

.qr {
    width:90px;
    height:90px;
    display:block;
    margin:8px auto;
}
.small { font-size:10px; }
</style>
</head>

<body onload="window.print()">

<!-- HEADER -->
<div class="center">
    <div class="bold" style="font-size:18px;">VENNSHOP</div>
    <div>ĐƠN GIAO HÀNG</div>
    <div class="small">Ngày: <%=ngay%></div>
    <div class="line"></div>
    <div class="bold">MÃ ĐƠN: #<%=id%></div>
</div>

<!-- NGƯỜI GỬI -->
<div class="box">
    <div class="bold">NGƯỜI GỬI</div>
    <div>VENNSHOP</div>
    <div>Hotline: 0988.xxx.xxx</div>
    <div class="small">Địa chỉ shop: (bạn tự điền)</div>
</div>

<!-- NGƯỜI NHẬN -->
<div class="box">
    <div class="bold">NGƯỜI NHẬN</div>
    <div><%= rsOrder.getString("hoten") %></div>
    <div><%= rsOrder.getString("sdt") %></div>
    <div class="small"><%= rsOrder.getString("diachi") %></div>
</div>

<div class="line"></div>

<!-- DANH SÁCH SP -->
<table>
<tr>
    <th>SP</th>
    <th>SL</th>
    <th class="right">Tiền</th>
</tr>

<%
    String sqlDetail = "SELECT c.*, sp.tensp, s.ten_size, m.ten_mau FROM chitietdonhang c " +
                       "JOIN sanpham sp ON c.sanpham_id=sp.id " +
                       "JOIN size s ON c.size_id=s.id " +
                       "JOIN mau m ON c.mau_id=m.id WHERE c.donhang_id=?";
    PreparedStatement psD = conn.prepareStatement(sqlDetail);
    psD.setString(1, id);
    ResultSet rs = psD.executeQuery();

    while(rs.next()){
        double tt = rs.getInt("soluong") * rs.getDouble("gia");
%>

<tr>
    <td>
        <%= rs.getString("tensp") %><br>
        <span class="small">(<%= rs.getString("ten_size") %> - <%= rs.getString("ten_mau") %>)</span>
    </td>
    <td><%= rs.getInt("soluong") %></td>
    <td class="right"><%= String.format("%,.0f", tt) %></td>
</tr>

<% } %>
</table>

<div class="line"></div>

<!-- TÍNH TIỀN -->
<div>
    <div class="right">Tạm tính: <%= String.format("%,.0f", rsOrder.getDouble("tamtinh")) %>đ</div>
    <div class="right">Phí ship: <%= String.format("%,.0f", rsOrder.getDouble("phiship")) %>đ</div>

    <% if(rsOrder.getDouble("giamgia") > 0){ %>
    <div class="right">Giảm: -<%= String.format("%,.0f", rsOrder.getDouble("giamgia")) %>đ</div>
    <% } %>

    <div class="right total">
<%
    double tong = rsOrder.getDouble("tongtien");

    if("cod".equals(pttt)){
%>
    COD (thu hộ): <%= String.format("%,.0f", tong) %>đ
<%
    } else {
%>
    Đã thanh toán: <%= String.format("%,.0f", tong) %>đ
<%
    }
%>
</div>
</div>

<div class="line"></div>

<!-- QR -->
<img class="qr"
src="https://api.qrserver.com/v1/create-qr-code/?size=100x100&data=SHIP_<%=id%>">

<div class="center small">
    Quét mã để kiểm tra đơn
</div>

<div class="center small">
    ⚠ Giao hàng thu tiền (COD)
</div>

<div class="center bold">
    CẢM ƠN BẠN!
</div>

</body>
</html>

<% } %>