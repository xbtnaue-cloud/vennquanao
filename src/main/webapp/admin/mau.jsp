<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>
<jsp:include page="menu.jsp"/>

<%
request.setCharacterEncoding("UTF-8");
Connection conn = DBConnection.getConnection();

/* thêm màu */
if(request.getParameter("them")!=null){

    String ten = request.getParameter("ten_mau");

    PreparedStatement ps = conn.prepareStatement(
    "INSERT INTO mau(ten_mau) VALUES(?)");

    ps.setString(1,ten);
    ps.executeUpdate();

    response.sendRedirect("mau.jsp");
}
/* sửa màu */
if(request.getParameter("sua")!=null){

    int id = Integer.parseInt(request.getParameter("id"));
    String ten = request.getParameter("ten_mau");

    PreparedStatement ps = conn.prepareStatement(
    "UPDATE mau SET ten_mau=? WHERE id=?");

    ps.setString(1,ten);
    ps.setInt(2,id);

    ps.executeUpdate();

    response.sendRedirect("mau.jsp");
}
/* xoá màu */
if(request.getParameter("xoa")!=null){

    int id = Integer.parseInt(request.getParameter("xoa"));

    PreparedStatement ps = conn.prepareStatement(
    "DELETE FROM mau WHERE id=?");

    ps.setInt(1,id);
    ps.executeUpdate();

    response.sendRedirect("mau.jsp");
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Quản lý màu</title>

<style>

/* nền toàn trang */

body{

margin:0;
font-family:Arial;

background:linear-gradient(
135deg,
#1f3c44,
#2b5876,
#4e4376
);

min-height:100vh;

display:flex;
justify-content:center;
align-items:center;

}

/* khung glass */

.glass-box{

width:730px; /* giảm từ 900px */

margin-top:30px;
margin-left:300px;

padding:25px;

background:rgba(255,255,255,0.08);

border-radius:18px;

border:1px solid rgba(255,255,255,0.2);

backdrop-filter:blur(20px);

box-shadow:0 8px 25px rgba(0,0,0,0.25);

color:white;

}

/* tiêu đề */

h2{
margin-bottom:20px;
}

/* thanh input */

.top-bar{

display:flex;
justify-content:space-between;
margin-bottom:20px;

}

/* input glass */

.ios-input{

padding:10px 16px;

border-radius:20px;

border:none;

background:rgba(255,255,255,0.25);

color:white;

outline:none;

box-shadow:
0 4px 10px rgba(0,0,0,0.2),
inset 0 1px 2px rgba(255,255,255,0.4);

}

.ios-input::placeholder{
color:rgba(255,255,255,0.7);
}

/* nút */

.ios-btn{

padding:8px 18px;

border:none;

border-radius:20px;

background:linear-gradient(
135deg,
#42e695,
#3bb2b8
);

color:white;

cursor:pointer;

box-shadow:0 5px 15px rgba(0,0,0,0.3);

transition:0.2s;

}

.ios-btn:hover{
transform:translateY(-2px);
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

padding:12px;

text-align:center;

}

th{
background:rgba(255,255,255,0.1);
}

tr:hover{
background:rgba(255,255,255,0.08);
}

/* nút xoá */

.glass-btn{

padding:6px 14px;

border-radius:20px;

border:none;

background:linear-gradient(
135deg,
#ff6a6a,
#ff3d3d
);

color:white;

cursor:pointer;

box-shadow:0 4px 10px rgba(0,0,0,0.3);

}
.popup{

position:fixed;
top:0;
left:0;

width:100%;
height:100%;

background:rgba(0,0,0,0.5);

display:none;

justify-content:center;
align-items:center;

}

.popup-box{

background:rgba(255,255,255,0.1);

padding:30px;

border-radius:15px;

backdrop-filter:blur(15px);

color:white;

text-align:center;

width:300px;

}
</style>
</head>

<body>

<div class="glass-box">

<h2>Quản lý màu</h2>

<div class="top-bar">

<form method="post">

<input class="ios-input"
type="text"
name="ten_mau"
placeholder="Tên màu">

<button class="ios-btn"
type="submit"
name="them">Thêm</button>

</form>

<form method="get">

<input class="ios-input"
type="text"
name="search"
placeholder="Tìm màu">

<button class="ios-btn">Tìm</button>

</form>

</div>


<table>

<tr>
<th>ID</th>
<th>Tên màu</th>
<th>Chức năng</th>
</tr>

<%
String search = request.getParameter("search");

PreparedStatement ps;

if(search!=null && !search.equals("")){
    ps = conn.prepareStatement(
    "SELECT * FROM mau WHERE ten_mau LIKE ?");
    ps.setString(1,"%"+search+"%");
}else{
    ps = conn.prepareStatement(
    "SELECT * FROM mau");
}

ResultSet rs = ps.executeQuery();

while(rs.next()){
%>

<tr>

<td><%=rs.getInt("id")%></td>

<td><%=rs.getString("ten_mau")%></td>

<td>

<button class="ios-btn"
onclick="openEdit('<%=rs.getInt("id")%>','<%=rs.getString("ten_mau")%>')">
Sửa
</button>

<a href="mau.jsp?xoa=<%=rs.getInt("id")%>"
onclick="return confirm('Xóa màu này?')">

<button class="glass-btn" type="button">
Xóa
</button>

</a>

</td>

</tr>

<% } %>

</table>

</div>
<div class="popup" id="editPopup">

<div class="popup-box">

<h3>Sửa màu</h3>

<form method="post">

<input type="hidden" name="sua">
<input type="hidden" id="eid" name="id">

<input class="ios-input"
id="emau"
name="ten_mau"
placeholder="Tên màu">

<br><br>

<button class="ios-btn">
Cập nhật
</button>

<button type="button"
class="glass-btn"
onclick="closeEdit()">
Đóng
</button>

</form>

</div>

</div>
</body>
<script>

function openEdit(id,ten){

document.getElementById("editPopup").style.display="flex";

document.getElementById("eid").value=id;

document.getElementById("emau").value=ten;

}

function closeEdit(){

document.getElementById("editPopup").style.display="none";

}

</script>
</html>
