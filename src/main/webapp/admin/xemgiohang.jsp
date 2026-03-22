<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection"%>

<%
Connection conn = DBConnection.getConnection();
PreparedStatement ps;
ResultSet rs;

int id = Integer.parseInt(request.getParameter("id"));

String sql =
"SELECT s.tensp,s.gia,s.hinhanh,g.soluong "+
"FROM giohang g JOIN sanpham s ON g.sanpham_id=s.id WHERE g.id=?";

ps = conn.prepareStatement(sql);
ps.setInt(1,id);

rs = ps.executeQuery();

if(rs.next()){
%>
<style>
.view-img{

width:200px;

border-radius:18px;

margin:20px 0;

box-shadow:
0 10px 25px rgba(0,0,0,0.4);

}
</style>
<h2><%=rs.getString("tensp")%></h2>

<img class="view-img"
src="images/<%=rs.getString("hinhanh")%>">

<p>Giá: <%=rs.getInt("gia")%> đ</p>

<p>Số lượng: <%=rs.getInt("soluong")%></p>

<p>Tổng: <%=rs.getInt("gia")*rs.getInt("soluong")%> đ</p>

<%
}
%>