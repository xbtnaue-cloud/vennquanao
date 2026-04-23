<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,java.text.SimpleDateFormat,util.DBConnection"%>

<%
    request.setCharacterEncoding("UTF-8");

    String id = request.getParameter("id");
    Connection conn = DBConnection.getConnection();

    String sql = "SELECT * FROM donhang WHERE id = ?";
    PreparedStatement ps = conn.prepareStatement(sql);
    ps.setString(1, id);
    ResultSet rsOrder = ps.executeQuery();

    if(rsOrder.next()){

    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    String ngay = sdf.format(new java.util.Date());
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>In tại quầy #<%=id%></title>

<style>
@page { size: 80mm auto; margin: 0; }

body {
    width: 72mm;
    margin: 0 auto;
    padding: 5px;
    font-family: monospace;
    font-size: 12px;
}

.center { text-align: center; }
.bold { font-weight: bold; }
.line { border-top: 1px dashed #000; margin: 6px 0; }

.shop-name {
    font-size: 18px;
    font-weight: bold;
}

table {
    width: 100%;
    border-collapse: collapse;
}

th {
    border-bottom: 1px solid #000;
    text-align: left;
    font-size: 11px;
}

td {
    padding: 3px 0;
    font-size: 11px;
}

.right { text-align: right; }
.small { font-size: 10px; }

.total {
    font-size: 15px;
    font-weight: bold;
}

.qr {
    width: 100px;
    height: 100px;
    margin: 10px auto;
}
</style>
</head>

<body onload="window.print()">

<!-- HEADER -->
<div class="center">
    <div class="shop-name">VENNSHOP</div>
    <div>POS - BÁN TẠI QUẦY</div>
    <div class="line"></div>
    <div class="bold">HÓA ĐƠN #<%=id%></div>
    <div class="small"><%=ngay%></div>
</div>

<div class="line"></div>

<!-- DANH SÁCH SP -->
<table>
<thead>
<tr>
    <th>SP</th>
    <th>SL</th>
    <th class="right">Tiền</th>
</tr>
</thead>

<tbody>
<%
    String sqlDetail = "SELECT c.*, sp.tensp, s.ten_size, m.ten_mau FROM chitietdonhang c " +
                       "JOIN sanpham sp ON c.sanpham_id = sp.id " +
                       "JOIN size s ON c.size_id = s.id " +
                       "JOIN mau m ON c.mau_id = m.id " +
                       "WHERE c.donhang_id = ?";
    PreparedStatement psDetail = conn.prepareStatement(sqlDetail);
    psDetail.setString(1, id);
    ResultSet rs = psDetail.executeQuery();

    while(rs.next()){
        int sl = rs.getInt("soluong");
        double gia = rs.getDouble("gia");
        double tt = sl * gia;
%>

<tr>
    <td>
        <%= rs.getString("tensp") %><br>
        <span class="small">(<%= rs.getString("ten_size") %> - <%= rs.getString("ten_mau") %>)</span>
    </td>
    <td class="center"><%= sl %></td>
    <td class="right"><%= String.format("%,.0f", tt) %></td>
</tr>

<% } %>
</tbody>
</table>

<div class="line"></div>

<!-- TỔNG TIỀN -->
<div>
    <div class="right">Tạm tính: <%= String.format("%,.0f", rsOrder.getDouble("tamtinh")) %>đ</div>

    <% if(rsOrder.getDouble("giamgia") > 0){ %>
    <div class="right">Giảm: -<%= String.format("%,.0f", rsOrder.getDouble("giamgia")) %>đ</div>
    <% } %>

    <div class="right total">
        TỔNG: <%= String.format("%,.0f", rsOrder.getDouble("tongtien")) %>đ
    </div>
</div>

<div class="line"></div>

<!-- QR THANH TOÁN -->
<div class="center">
    <div class="small">Quét QR để thanh toán</div>

    <img class="qr"
    src="https://api.qrserver.com/v1/create-qr-code/?size=120x120&data=PAY_<%=id%>_<%=rsOrder.getDouble("tongtien")%>">

    <div class="small">Nội dung: VENN_<%=id%></div>
</div>

<div class="line"></div>

<div class="center small">
    Thanh toán: COD / Chuyển khoản
</div>

<div class="center bold" style="margin-top:5px;">
    CẢM ƠN BẠN!
</div>

</body>
</html>

<%
    }
%>