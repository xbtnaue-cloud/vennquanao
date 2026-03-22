<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>

<jsp:include page="menu.jsp"/>

<%
request.setCharacterEncoding("UTF-8");
Connection conn = DBConnection.getConnection();

/* THÊM */

if(request.getParameter("them") != null){

int sanpham = Integer.parseInt(request.getParameter("sanpham_id"));
int size = Integer.parseInt(request.getParameter("size_id"));
int mau = Integer.parseInt(request.getParameter("mau_id"));
int soluong = Integer.parseInt(request.getParameter("soluong"));

PreparedStatement ps = conn.prepareStatement(
"INSERT INTO sanpham_chitiet(sanpham_id,size_id,mau_id,soluong) VALUES(?,?,?,?)"
);

ps.setInt(1,sanpham);
ps.setInt(2,size);
ps.setInt(3,mau);
ps.setInt(4,soluong);

ps.executeUpdate();
ps.close();

response.sendRedirect("product_detail.jsp");
}

/* SỬA */

if(request.getParameter("sua") != null){

int id = Integer.parseInt(request.getParameter("id"));
int sanpham = Integer.parseInt(request.getParameter("sanpham_id"));
int size = Integer.parseInt(request.getParameter("size_id"));
int mau = Integer.parseInt(request.getParameter("mau_id"));
int soluong = Integer.parseInt(request.getParameter("soluong"));

PreparedStatement ps = conn.prepareStatement(
"UPDATE sanpham_chitiet SET sanpham_id=?,size_id=?,mau_id=?,soluong=? WHERE id=?"
);

ps.setInt(1,sanpham);
ps.setInt(2,size);
ps.setInt(3,mau);
ps.setInt(4,soluong);
ps.setInt(5,id);

ps.executeUpdate();
ps.close();

response.sendRedirect("product_detail.jsp");
}

/* XOÁ */

if(request.getParameter("xoa") != null){

int id = Integer.parseInt(request.getParameter("xoa"));

PreparedStatement ps = conn.prepareStatement(
"DELETE FROM sanpham_chitiet WHERE id=?"
);

ps.setInt(1,id);
ps.executeUpdate();
ps.close();

response.sendRedirect("product_detail.jsp");
}
%>

<html>
<head>
<title>Chi tiết sản phẩm</title>

<style>

body{
margin:0;
font-family:Arial;
background:linear-gradient(135deg,#1f3c44,#2b5876,#4e4376);
}

/* khung */

.glass-box{
width:750px;
margin-left:380px;
margin-top:40px;
padding:25px;
background:rgba(255,255,255,0.08);
border-radius:20px;
border:1px solid rgba(255,255,255,0.2);
backdrop-filter:blur(20px);
box-shadow:0 10px 30px rgba(0,0,0,0.3);
color:white;
}

/* thanh thêm */

.top-bar{
margin-bottom:20px;
}

/* input */

.ios-input{
padding:8px 14px;
border-radius:20px;
border:none;
background:rgba(255,255,255,0.25);
color:white;
outline:none;
}

/* select */

select{
padding:8px 12px;
border-radius:15px;
border:none;
background:rgba(255,255,255,0.25);
color:white;
}

/* nút */

.ios-btn{
padding:6px 14px;
border:none;
border-radius:20px;
background:linear-gradient(135deg,#42e695,#3bb2b8);
color:white;
cursor:pointer;
box-shadow:0 5px 15px rgba(0,0,0,0.3);
}

.delete-btn{
padding:6px 14px;
border:none;
border-radius:20px;
background:linear-gradient(135deg,#ff6a6a,#ff3d3d);
color:white;
cursor:pointer;
}

/* bảng */

table{
width:100%;
border-collapse:collapse;
background:rgba(255,255,255,0.05);
border-radius:10px;
overflow:hidden;
}

th,td{
padding:10px;
text-align:center;
}

th{
background:rgba(255,255,255,0.1);
}

/* popup */

.popup{
position:fixed;
top:0;
left:0;
width:100%;
height:100%;
display:none;
align-items:center;
justify-content:center;
background:rgba(0,0,0,0.6);
}

.popup-box{

width:420px;

padding:30px;

background:rgba(255,255,255,0.08);

border-radius:20px;

backdrop-filter:blur(25px);

border:1px solid rgba(255,255,255,0.2);

box-shadow:0 10px 40px rgba(0,0,0,0.4);

color:white;

}

/* form */

.form-group{

display:flex;

align-items:center;

margin-bottom:16px;

}

/* label */

.form-group label{

width:90px;

font-weight:bold;

}

/* select input */

.form-group select,
.form-group input{

flex:1;

padding:8px 12px;

border-radius:15px;

border:none;

background:rgba(255,255,255,0.25);

color:white;

outline:none;

}

/* button group */

.btn-group{

margin-top:20px;

display:flex;

gap:10px;

}

.btn-update{

padding:7px 16px;

border:none;

border-radius:20px;

background:linear-gradient(135deg,#42e695,#3bb2b8);

color:white;

cursor:pointer;

}

.btn-close{

padding:7px 16px;

border:none;

border-radius:20px;

background:linear-gradient(135deg,#ff6a6a,#ff3d3d);

color:white;

cursor:pointer;

}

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

</script>

</head>

<body>

<div class="glass-box">

<h2>Chi tiết sản phẩm</h2>

<div class="top-bar">

<form method="post">

<select name="sanpham_id">

<%
PreparedStatement ps1 = conn.prepareStatement("SELECT * FROM sanpham");
ResultSet rs1 = ps1.executeQuery();

while(rs1.next()){
%>

<option value="<%=rs1.getInt("id")%>">
<%=rs1.getString("tensp")%>
</option>

<% } %>

</select>

<select name="size_id">

<%
PreparedStatement ps2 = conn.prepareStatement("SELECT * FROM size");
ResultSet rs2 = ps2.executeQuery();

while(rs2.next()){
%>

<option value="<%=rs2.getInt("id")%>">
<%=rs2.getString("ten_size")%>
</option>

<% } %>

</select>

<select name="mau_id">

<%
PreparedStatement ps3 = conn.prepareStatement("SELECT * FROM mau");
ResultSet rs3 = ps3.executeQuery();

while(rs3.next()){
%>

<option value="<%=rs3.getInt("id")%>">
<%=rs3.getString("ten_mau")%>
</option>

<% } %>

</select>

<input class="ios-input"
type="number"
name="soluong"
placeholder="Số lượng"
min="1"
required>

<button class="ios-btn" name="them">
Thêm
</button>

</form>

</div>

<table>

<tr>
<th>ID</th>
<th>Sản phẩm</th>
<th>Size</th>
<th>Màu</th>
<th>Số lượng</th>
<th>Chức năng</th>
</tr>

<%

PreparedStatement ps = conn.prepareStatement(

"SELECT spct.id,sp.id as sanpham_id,sp.tensp,s.id as size_id,s.ten_size,m.id as mau_id,m.ten_mau,spct.soluong "+
"FROM sanpham_chitiet spct "+
"JOIN sanpham sp ON spct.sanpham_id=sp.id "+
"JOIN size s ON spct.size_id=s.id "+
"JOIN mau m ON spct.mau_id=m.id"

);

ResultSet rs = ps.executeQuery();

while(rs.next()){
%>

<tr>

<td><%=rs.getInt("id")%></td>
<td><%=rs.getString("tensp")%></td>
<td><%=rs.getString("ten_size")%></td>
<td><%=rs.getString("ten_mau")%></td>
<td><%=rs.getInt("soluong")%></td>

<td>

<button class="ios-btn"

onclick="openEdit(
'<%=rs.getInt("id")%>',
'<%=rs.getInt("sanpham_id")%>',
'<%=rs.getInt("size_id")%>',
'<%=rs.getInt("mau_id")%>',
'<%=rs.getInt("soluong")%>'
)">

Sửa

</button>

<a href="product_detail.jsp?xoa=<%=rs.getInt("id")%>"
onclick="return confirm('Xóa sản phẩm?')">

<button class="delete-btn" type="button">
Xóa
</button>

</a>

</td>

</tr>

<% } %>

</table>

</div>

<!-- POPUP SỬA -->

<div class="popup" id="editPopup">

<div class="popup-box">

<h3 style="margin-bottom:20px;">Sửa chi tiết</h3>

<form method="post">

<input type="hidden" name="sua">
<input type="hidden" id="eid" name="id">

<div class="form-group">

<label>Sản phẩm</label>

<select id="esanpham" name="sanpham_id">

<%
PreparedStatement ps4 = conn.prepareStatement("SELECT * FROM sanpham");
ResultSet rs4 = ps4.executeQuery();

while(rs4.next()){
%>

<option value="<%=rs4.getInt("id")%>">
<%=rs4.getString("tensp")%>
</option>

<% } %>

</select>

</div>


<div class="form-group">

<label>Size</label>

<select id="esize" name="size_id">

<%
PreparedStatement ps5 = conn.prepareStatement("SELECT * FROM size");
ResultSet rs5 = ps5.executeQuery();

while(rs5.next()){
%>

<option value="<%=rs5.getInt("id")%>">
<%=rs5.getString("ten_size")%>
</option>

<% } %>

</select>

</div>


<div class="form-group">

<label>Màu</label>

<select id="emau" name="mau_id">

<%
PreparedStatement ps6 = conn.prepareStatement("SELECT * FROM mau");
ResultSet rs6 = ps6.executeQuery();

while(rs6.next()){
%>

<option value="<%=rs6.getInt("id")%>">
<%=rs6.getString("ten_mau")%>
</option>

<% } %>

</select>

</div>


<div class="form-group">

<label>Số lượng</label>

<input class="ios-input" id="esoluong" name="soluong">

</div>


<div class="btn-group">

<button class="btn-update">
Cập nhật
</button>

<button type="button" class="btn-close" onclick="closeEdit()">
Đóng
</button>

</div>

</form>

</div>

</div>

</body>
</html>
