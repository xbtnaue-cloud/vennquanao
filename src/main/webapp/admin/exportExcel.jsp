<%@ page contentType="application/vnd.ms-excel;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection,java.text.*,java.util.*" %>
<%
    // Thiết lập header để trình duyệt hiểu đây là file tải về
    String fileName = "Bao-Cao-Doanh-Thu-" + new SimpleDateFormat("dd-MM-yyyy").format(new java.util.Date()) + ".xls";
    response.setHeader("Content-Disposition", "attachment; filename=" + fileName);

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    DecimalFormat df = new DecimalFormat("#,###");
%>

<style>
    .header { background-color: #004a99; color: #ffffff; font-weight: bold; }
    .number { mso-number-format: "\#\,\#\#0"; } /* Định dạng số trong Excel */
    .text { mso-number-format: "\@"; } /* Định dạng text */
</style>

<table border="1">
    <thead>
        <tr>
            <th colspan="5" style="font-size: 16pt; font-weight: bold;">BÁO CÁO DOANH THU VENNSHOP</th>
        </tr>
        <tr>
            <th colspan="5">Ngày xuất: <%= new SimpleDateFormat("dd/MM/yyyy HH:mm").format(new java.util.Date()) %></th>
        </tr>
        <tr class="header">
            <th width="15">Mã đơn hàng</th>
            <th width="25">Khách hàng</th>
            <th width="20">Ngày đặt</th>
            <th width="20">Tổng tiền (VNĐ)</th>
            <th width="20">Trạng thái</th>
        </tr>
    </thead>
    <tbody>
    <%
        try {
            conn = DBConnection.getConnection();
            // Lấy toàn bộ đơn hàng hoặc theo điều kiện bạn muốn
            ps = conn.prepareStatement(
                "SELECT d.id, k.username as ten, d.ngaydat, d.tongtien, d.trangthai " +
                "FROM donhang d " +
                "JOIN taikhoan_khach k ON d.khachhang_id = k.id " +
                "ORDER BY d.ngaydat DESC"
            );
            rs = ps.executeQuery();
            double tongCong = 0;
            
            while(rs.next()){
                double tien = rs.getDouble("tongtien");
                tongCong += tien;
    %>
        <tr>
            <td class="text">#DH<%= rs.getInt("id") %></td>
            <td><%= rs.getString("ten") %></td>
            <td><%= new SimpleDateFormat("dd/MM/yyyy HH:mm").format(rs.getTimestamp("ngaydat")) %></td>
            <td class="number"><%= (long)tien %></td>
            <td><%= rs.getString("trangthai") %></td>
        </tr>
    <%
            }
    %>
        <tr style="font-weight: bold; background-color: #f2f2f2;">
            <td colspan="3" align="right">TỔNG CỘNG:</td>
            <td class="number"><%= (long)tongCong %></td>
            <td></td>
        </tr>
    <%
        } catch(Exception e) {
            e.printStackTrace();
        } finally {
            if(conn != null) conn.close();
        }
    %>
    </tbody>
</table>