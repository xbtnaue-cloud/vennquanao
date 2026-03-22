<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Chi tiết đơn hàng</title>

<style>

body{
margin:0;
font-family:Arial;
background:linear-gradient(135deg,#0f2027,#203a43,#2c5364);
color:white;
padding-left:260px;   /* đúng bằng width menu */
}

/* khung chính */

.glass-box{

max-width:900px;

margin-top:40px;

margin-left:75px;   /* cách menu */

margin-right:40px;

padding:30px;

background:rgba(255,255,255,0.08);

border-radius:20px;

border:1px solid rgba(255,255,255,0.2);

backdrop-filter:blur(20px);

box-shadow:0 10px 30px rgba(0,0,0,0.3);

}

/* form */

.form-row{
display:flex;
align-items:center;
gap:10px;
flex-wrap:wrap;
margin-bottom:20px;
}

/* input */

select,input{
padding:7px 10px;
border-radius:10px;
border:none;
outline:none;
}

/* button */

.glass-btn{
padding:7px 16px;
border:none;
border-radius:15px;
cursor:pointer;
color:white;
background:linear-gradient(135deg,#00d2ff,#3a7bd5);
}

.delete-btn{
background:linear-gradient(135deg,#ff6a6a,#ff3d3d);
}

/* table */

table{
width:100%;
border-collapse:collapse;
margin-top:20px;
}

th,td{
padding:10px;
text-align:center;
}

th{
background:rgba(255,255,255,0.1);
}

tr:hover{
background:rgba(255,255,255,0.08);
}
/* popup nền */

/* nền mờ */

.popup-bg{
position:fixed;
top:0;
left:0;
width:100%;
height:100%;
background:rgba(0,0,0,0.55);
backdrop-filter:blur(6px);
display:none;
justify-content:center;
align-items:center;
z-index:999;
}

/* hộp popup */

.popup-box{

width:520px;

padding:30px;

border-radius:25px;

background:rgba(255,255,255,0.08);

border:1px solid rgba(255,255,255,0.25);

backdrop-filter:blur(25px);

box-shadow:0 20px 60px rgba(0,0,0,0.5);

animation:popupShow .25s ease;

}

/* animation */

@keyframes popupShow{

from{
transform:scale(.9);
opacity:0;
}

to{
transform:scale(1);
opacity:1;
}

}

.popup-box h3{
text-align:center;
margin-bottom:20px;
}

/* grid form */

.popup-grid{

display:grid;

grid-template-columns:1fr 1fr;

gap:12px;

}

/* input đẹp */

.popup-box select,
.popup-box input{

width:100%;

padding:10px 12px;

border-radius:12px;

border:none;

outline:none;

font-size:14px;

background:rgba(255,255,255,0.9);

}

/* full width */

.full{
grid-column:1/3;
}

/* button */

.popup-actions{

margin-top:15px;

display:flex;

justify-content:center;

gap:12px;

}

.save-btn{

background:linear-gradient(135deg,#00d2ff,#3a7bd5);

padding:8px 20px;

border:none;

border-radius:15px;

color:white;

cursor:pointer;

}

.close-btn{

background:#888;

padding:8px 20px;

border:none;

border-radius:15px;

color:white;

cursor:pointer;

}
</style>

</head>

<body>

<jsp:include page="menu.jsp"/>

<%

request.setCharacterEncoding("UTF-8");

Connection conn = DBConnection.getConnection();

/* thêm */

if(request.getParameter("them")!=null){

String slStr = request.getParameter("soluong");
String giaStr = request.getParameter("gia");

if(slStr!=null && !slStr.isEmpty() && giaStr!=null && !giaStr.isEmpty()){

int donhang = Integer.parseInt(request.getParameter("donhang_id"));
int sanpham = Integer.parseInt(request.getParameter("sanpham_id"));
int size = Integer.parseInt(request.getParameter("size_id"));
int mau = Integer.parseInt(request.getParameter("mau_id"));
int soluong = Integer.parseInt(slStr);
int gia = Integer.parseInt(giaStr);

PreparedStatement ps = conn.prepareStatement(
"INSERT INTO chitietdonhang(donhang_id,sanpham_id,size_id,mau_id,soluong,gia) VALUES(?,?,?,?,?,?)"
);

ps.setInt(1,donhang);
ps.setInt(2,sanpham);
ps.setInt(3,size);
ps.setInt(4,mau);
ps.setInt(5,soluong);
ps.setInt(6,gia);

ps.executeUpdate();

response.sendRedirect("order_detail.jsp");

}else{

out.println("<script>alert('Vui lòng nhập số lượng và giá');</script>");

}

}
/* sửa */

/* sửa */

if(request.getParameter("sua")!=null){

int id = Integer.parseInt(request.getParameter("id"));

int donhang = Integer.parseInt(request.getParameter("donhang_id"));
int sanpham = Integer.parseInt(request.getParameter("sanpham_id"));
int size = Integer.parseInt(request.getParameter("size_id"));
int mau = Integer.parseInt(request.getParameter("mau_id"));

int soluong = Integer.parseInt(request.getParameter("soluong"));
int gia = Integer.parseInt(request.getParameter("gia"));

PreparedStatement ps = conn.prepareStatement(
"UPDATE chitietdonhang SET donhang_id=?, sanpham_id=?, size_id=?, mau_id=?, soluong=?, gia=? WHERE id=?"
);

ps.setInt(1,donhang);
ps.setInt(2,sanpham);
ps.setInt(3,size);
ps.setInt(4,mau);
ps.setInt(5,soluong);
ps.setInt(6,gia);
ps.setInt(7,id);

ps.executeUpdate();

response.sendRedirect("order_detail.jsp");

}
/* xóa */

if(request.getParameter("xoa")!=null){

int id = Integer.parseInt(request.getParameter("xoa"));

PreparedStatement ps = conn.prepareStatement(
"DELETE FROM chitietdonhang WHERE id=?"
);

ps.setInt(1,id);

ps.executeUpdate();

response.sendRedirect("order_detail.jsp");

}

%>

<div class="glass-box">

<h2>Chi tiết đơn hàng</h2>

<form method="post">

<div class="form-row">

<select name="donhang_id">

<%
PreparedStatement ps1 = conn.prepareStatement("SELECT * FROM donhang");
ResultSet rs1 = ps1.executeQuery();

while(rs1.next()){
%>

<option value="<%=rs1.getInt("id")%>">
Đơn #<%=rs1.getInt("id")%>
</option>

<% } %>

</select>


<select name="sanpham_id">

<%
PreparedStatement ps2 = conn.prepareStatement("SELECT * FROM sanpham");
ResultSet rs2 = ps2.executeQuery();

while(rs2.next()){
%>

<option value="<%=rs2.getInt("id")%>">
<%=rs2.getString("tensp")%>
</option>

<% } %>

</select>


<select name="size_id">

<%
PreparedStatement ps3 = conn.prepareStatement("SELECT * FROM size");
ResultSet rs3 = ps3.executeQuery();

while(rs3.next()){
%>

<option value="<%=rs3.getInt("id")%>">
<%=rs3.getString("ten_size")%>
</option>

<% } %>

</select>


<select name="mau_id">

<%
PreparedStatement ps4 = conn.prepareStatement("SELECT * FROM mau");
ResultSet rs4 = ps4.executeQuery();

while(rs4.next()){
%>

<option value="<%=rs4.getInt("id")%>">
<%=rs4.getString("ten_mau")%>
</option>

<% } %>

</select>

<input type="number" name="soluong" placeholder="Số lượng">

<input type="number" name="gia" placeholder="Giá">

<button class="glass-btn" name="them">
Thêm
</button>

</div>

</form>


<table>

<tr>

<th>ID</th>
<th>Đơn</th>
<th>Sản phẩm</th>
<th>Size</th>
<th>Màu</th>
<th>SL</th>
<th>Giá</th>
<th>Chức năng</th>

</tr>

<%

PreparedStatement ps = conn.prepareStatement(

"SELECT c.id,d.id as donhang,sp.tensp,s.ten_size,m.ten_mau,c.soluong,c.gia " +
"FROM chitietdonhang c " +
"JOIN donhang d ON c.donhang_id=d.id " +
"JOIN sanpham sp ON c.sanpham_id=sp.id " +
"JOIN size s ON c.size_id=s.id " +
"JOIN mau m ON c.mau_id=m.id"

);

ResultSet rs = ps.executeQuery();

while(rs.next()){
%>

<tr>

<td><%=rs.getInt("id")%></td>

<td>#<%=rs.getInt("donhang")%></td>

<td><%=rs.getString("tensp")%></td>

<td><%=rs.getString("ten_size")%></td>

<td><%=rs.getString("ten_mau")%></td>

<td><%=rs.getInt("soluong")%></td>

<td><%=rs.getBigDecimal("gia")%> đ</td>

<td>

<button 
class="glass-btn"
onclick="openEdit(
'<%=rs.getInt("id")%>',
'<%=rs.getInt("soluong")%>',
'<%=rs.getBigDecimal("gia")%>'
)">
Sửa
</button>

<a href="order_detail.jsp?xoa=<%=rs.getInt("id")%>">

<button type="button" class="glass-btn delete-btn">
Xóa
</button>

</a>

</td>

</tr>

<% } %>

</table>

</div>
<div class="popup-bg" id="editPopup">

<div class="popup-box">

<h3>Sửa chi tiết đơn</h3>

<form method="post">

<input type="hidden" name="id" id="edit_id">

<div class="popup-grid">

<!-- đơn hàng -->
<select name="donhang_id">

<%
PreparedStatement p1 = conn.prepareStatement("SELECT * FROM donhang");
ResultSet r1 = p1.executeQuery();

while(r1.next()){
%>

<option value="<%=r1.getInt("id")%>">
Đơn #<%=r1.getInt("id")%>
</option>

<% } %>

</select>


<!-- sản phẩm -->
<select name="sanpham_id">

<%
PreparedStatement p2 = conn.prepareStatement("SELECT * FROM sanpham");
ResultSet r2 = p2.executeQuery();

while(r2.next()){
%>

<option value="<%=r2.getInt("id")%>">
<%=r2.getString("tensp")%>
</option>

<% } %>

</select>


<!-- size -->
<select name="size_id">

<%
PreparedStatement p3 = conn.prepareStatement("SELECT * FROM size");
ResultSet r3 = p3.executeQuery();

while(r3.next()){
%>

<option value="<%=r3.getInt("id")%>">
<%=r3.getString("ten_size")%>
</option>

<% } %>

</select>


<!-- màu -->
<select name="mau_id">

<%
PreparedStatement p4 = conn.prepareStatement("SELECT * FROM mau");
ResultSet r4 = p4.executeQuery();

while(r4.next()){
%>

<option value="<%=r4.getInt("id")%>">
<%=r4.getString("ten_mau")%>
</option>

<% } %>

</select>


<input class="full" type="number" name="soluong" id="edit_soluong" placeholder="Số lượng">

<input class="full" type="number" name="gia" id="edit_gia" placeholder="Giá">

</div>

<div class="popup-actions">

<button class="save-btn" name="sua">Lưu</button>

<button type="button" class="close-btn" onclick="closeEdit()">
Đóng
</button>

</div>

</form>

</div>

</div>
<script>

function openEdit(id,sl,gia){

document.getElementById("editPopup").style.display="flex";

document.getElementById("edit_id").value=id;
document.getElementById("edit_soluong").value=sl;
document.getElementById("edit_gia").value=gia;

}

function closeEdit(){

document.getElementById("editPopup").style.display="none";

}

</script>
</body>
</html>