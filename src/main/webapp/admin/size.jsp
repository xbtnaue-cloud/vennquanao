<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>
<jsp:include page="menu.jsp"/>
<%
request.setCharacterEncoding("UTF-8");
Connection conn = DBConnection.getConnection();

/* thêm size */
if(request.getParameter("them")!=null){
    String size = request.getParameter("ten_size");

    PreparedStatement ps = conn.prepareStatement(
    "INSERT INTO size(ten_size) VALUES(?)");

    ps.setString(1,size);
    ps.executeUpdate();

    response.sendRedirect("size.jsp");
}
/* sửa size */
if(request.getParameter("sua")!=null){

    int id = Integer.parseInt(request.getParameter("id"));
    String size = request.getParameter("ten_size");

    PreparedStatement ps = conn.prepareStatement(
    "UPDATE size SET ten_size=? WHERE id=?");

    ps.setString(1,size);
    ps.setInt(2,id);

    ps.executeUpdate();

    response.sendRedirect("size.jsp");
}

/* xoá size */
if(request.getParameter("xoa")!=null){

    int id = Integer.parseInt(request.getParameter("xoa"));

    PreparedStatement ps = conn.prepareStatement(
    "DELETE FROM size WHERE id=?");

    ps.setInt(1,id);
    ps.executeUpdate();

    response.sendRedirect("size.jsp");
}
%>
<style>
body{

margin:0;
padding:0;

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
.glass-box{

width:720px; /* giảm từ 900px */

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

h2{
margin-bottom:20px;
}

.top-bar{
display:flex;
justify-content:space-between;
margin-bottom:20px;
}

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
.ios-input{

padding:10px 16px;

border-radius:20px;
border:none;

background:rgba(255,255,255,0.25);

backdrop-filter:blur(10px);

color:white;

outline:none;

box-shadow:
0 4px 10px rgba(0,0,0,0.2),
inset 0 1px 2px rgba(255,255,255,0.4);

}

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

box-shadow:
0 5px 15px rgba(0,0,0,0.3),
inset 0 1px 1px rgba(255,255,255,0.4);

transition:0.25s;

}

.ios-btn:hover{

transform:translateY(-2px);

box-shadow:
0 8px 20px rgba(0,0,0,0.4);

}
.glass-btn{

padding:6px 14px;

border-radius:20px;

border:1px solid rgba(255,255,255,0.25);

background:rgba(255,255,255,0.15);

backdrop-filter:blur(12px);

color:white;

cursor:pointer;

box-shadow:
0 4px 10px rgba(0,0,0,0.25),
inset 0 1px 1px rgba(255,255,255,0.4);

transition:0.2s;

}

.delete-btn{

background:linear-gradient(
135deg,
rgba(255,80,80,0.6),
rgba(255,0,80,0.6)
);

}

.glass-btn:hover{

transform:scale(1.05);

}
.action-btn{
display:flex;
justify-content:center;
align-items:center;
gap:10px;
}
.add-form{

display:flex;
align-items:center;
gap:12px;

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

}
</style>
<div class="glass-box">

<h2>Quản lý Size</h2>

<div class="top-bar">

<form method="post" class="add-form">

<input class="ios-input"
type="text"
name="ten_size"
placeholder="Tên size">

<button class="ios-btn add-btn"
type="submit"
name="them">Thêm</button>


</form>

<form method="get" class="search-form">

<input class="ios-input"
type="text"
name="search"
placeholder="Tìm size">

<button class="ios-btn">Tìm</button>

</form>

</div>


<table>

<tr>
<th>ID</th>
<th>Tên Size</th>
<th>Chức năng</th>
</tr>

<%
String search = request.getParameter("search");

PreparedStatement ps;

if(search!=null && !search.equals("")){
    ps = conn.prepareStatement(
    "SELECT * FROM size WHERE ten_size LIKE ?");
    ps.setString(1,"%"+search+"%");
}else{
    ps = conn.prepareStatement(
    "SELECT * FROM size");
}

ResultSet rs = ps.executeQuery();

while(rs.next()){
%>

<tr>

<td><%=rs.getInt("id")%></td>

<td><%=rs.getString("ten_size")%></td>

<td>

<div class="action-btn">

<button class="glass-btn"
onclick="openEdit('<%=rs.getInt("id")%>','<%=rs.getString("ten_size")%>')">
Sửa
</button>

<a href="size.jsp?xoa=<%=rs.getInt("id")%>"
onclick="return confirm('Xóa size này?')">

<button class="glass-btn delete-btn" type="button">
Xóa
</button>

</a>

</div>

</td>

</tr>

<% } %>

</table>

</div>
<div class="popup" id="editPopup">

<div class="popup-box">

<h3>Sửa Size</h3>

<form method="post">

<input type="hidden" name="sua">
<input type="hidden" id="eid" name="id">

<input class="ios-input"
id="esize"
name="ten_size"
placeholder="Tên size">

<br><br>

<button class="ios-btn">
Cập nhật
</button>

<button type="button"
class="glass-btn delete-btn"
onclick="closeEdit()">

Đóng

</button>

</form>

</div>
</div>
<script>

function openEdit(id,size){

document.getElementById("editPopup").style.display="flex";

document.getElementById("eid").value=id;

document.getElementById("esize").value=size;

}

function closeEdit(){

document.getElementById("editPopup").style.display="none";

}

</script>