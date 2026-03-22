<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection" %>
<%
request.setCharacterEncoding("UTF-8");
%>

<jsp:include page="menu.jsp"/>

<style>

body{
    margin:0;
    font-family:Arial;
    background: linear-gradient(135deg,#0f2027,#203a43,#2c5364);
    min-height:100vh;
}

/* khung chính */

.admin-box{
    margin-left:350px;
    margin-top:40px;
    margin-right:40px;
    padding:30px;
    border-radius:20px;
    background: rgba(255,255,255,0.08);
    backdrop-filter: blur(25px);
    border:1px solid rgba(255,255,255,0.25);
    box-shadow:
        0 20px 60px rgba(0,0,0,0.6),
        inset 0 1px 1px rgba(255,255,255,0.4);
    color:white;
}

/* tiêu đề */

.admin-box h2{
    margin-bottom:20px;
}

/* thanh trên */

.top-bar{
    display:flex;
    justify-content:space-between;
    align-items:center;
    margin-bottom:20px;
}

/* form */

.add-form,
.search-form{
    display:flex;
    gap:10px;
}

/* input */

.ios-input{

padding:10px 18px;
border-radius:999px;
border:1px solid rgba(255,255,255,0.5);

background: linear-gradient(
    180deg,
    rgba(255,255,255,0.35),
    rgba(255,255,255,0.18)
);

backdrop-filter: blur(20px);
color:white;
font-weight:500;
outline:none;
width:220px;

box-shadow:
    inset 0 1px 1px rgba(255,255,255,0.6),
    0 6px 18px rgba(0,0,0,0.4);

}

.ios-input::placeholder{
color:rgba(255,255,255,0.8);
}

/* nút iOS */

.ios-btn{

padding:8px 18px;
border-radius:999px;
border:1px solid rgba(255,255,255,0.35);

background: linear-gradient(
    180deg,
    rgba(255,255,255,0.35),
    rgba(255,255,255,0.12)
);

backdrop-filter: blur(20px);

color:white;
font-weight:500;
cursor:pointer;

transition: all 0.25s ease;

box-shadow:
    inset 0 1px 1px rgba(255,255,255,0.6),
    0 8px 20px rgba(0,0,0,0.35);

}

.ios-btn:hover{
transform:translateY(-2px);
}

/* nút thêm */

.add-form button{
background:linear-gradient(135deg,#00dbde,#00a6ff) !important;
}

/* nút tìm */

.search-form button{
background:linear-gradient(135deg,#f7971e,#ffd200) !important;
}

/* bảng */

table{
width:100%;
border-collapse:collapse;
}

th{
background: rgba(255,255,255,0.15);
padding:12px;
}

td{
padding:12px;
text-align:center;
background: rgba(255,255,255,0.05);
}

tr:hover{
background: rgba(255,255,255,0.12);
}

/* nhóm nút */

.action-buttons{
display:flex;
justify-content:center;
gap:10px;
}

/* nút sửa */

.edit-btn{
background:linear-gradient(135deg,#4facfe,#00c6ff) !important;
padding:8px 16px;
font-size:14px;
}

/* nút xóa */

.delete-btn{
background:linear-gradient(135deg,#ff6a6a,#ff3d3d) !important;
padding:8px 16px;
font-size:14px;
text-decoration:none;
}

.delete-btn:hover,
.edit-btn:hover{
box-shadow:0 10px 20px rgba(0,0,0,0.5);
}

/* popup */

.modal{

display:none;
position:fixed;
top:0;
left:0;

width:100%;
height:100%;

background:rgba(0,0,0,0.5);
backdrop-filter:blur(8px);

justify-content:center;
align-items:center;

z-index:999;

}

.modal-box{

background: rgba(255,255,255,0.1);
backdrop-filter: blur(25px);

padding:30px;

border-radius:20px;

border:1px solid rgba(255,255,255,0.3);

color:white;

text-align:center;

width:350px;

}

</style>


<div class="admin-box">

<h2>Quản lý danh mục</h2>

<div class="top-bar">

<form method="post" class="add-form">

<input class="ios-input"
type="text"
name="tendanhmuc"
placeholder="Tên danh mục">

<button class="ios-btn" type="submit" name="them">
Thêm
</button>

</form>

<form method="get" class="search-form">

<input class="ios-input"
type="text"
name="search"
placeholder="🔍 Tìm danh mục">

<button class="ios-btn" type="submit">
Tìm
</button>

</form>

</div>

<table>

<tr>
<th>ID</th>
<th>Tên danh mục</th>
<th>Chức năng</th>
</tr>

<%

Connection conn = DBConnection.getConnection();

/* thêm */

if(request.getParameter("them")!=null){

String ten = request.getParameter("tendanhmuc");

PreparedStatement ps = conn.prepareStatement(
"INSERT INTO danhmuc(tendanhmuc) VALUES(?)"
);

ps.setString(1,ten);
ps.executeUpdate();

response.sendRedirect("danhmuc.jsp");

}

/* xóa */

if(request.getParameter("xoa")!=null){

int id = Integer.parseInt(request.getParameter("xoa"));

PreparedStatement ps = conn.prepareStatement(
"DELETE FROM danhmuc WHERE id=?"
);

ps.setInt(1,id);
ps.executeUpdate();

}

/* sửa */

if(request.getParameter("sua")!=null){

int id = Integer.parseInt(request.getParameter("id"));

String ten = request.getParameter("tendanhmuc");

PreparedStatement ps = conn.prepareStatement(
"UPDATE danhmuc SET tendanhmuc=? WHERE id=?"
);

ps.setString(1,ten);
ps.setInt(2,id);

ps.executeUpdate();

response.sendRedirect("danhmuc.jsp");

}

/* tìm kiếm */

String search = request.getParameter("search");

PreparedStatement ps;
ResultSet rs;

if(search != null && !search.trim().equals("")){

ps = conn.prepareStatement(
"SELECT * FROM danhmuc WHERE tendanhmuc LIKE ?"
);

ps.setString(1,"%"+search+"%");

}else{

ps = conn.prepareStatement("SELECT * FROM danhmuc");

}

rs = ps.executeQuery();

while(rs.next()){
%>

<tr>

<td><%=rs.getInt("id")%></td>

<td><%=rs.getString("tendanhmuc")%></td>

<td>

<div class="action-buttons">

<button class="ios-btn edit-btn"
onclick="openEdit(<%=rs.getInt("id")%>,'<%=rs.getString("tendanhmuc")%>')">
Sửa
</button>

<a class="ios-btn delete-btn"
href="danhmuc.jsp?xoa=<%=rs.getInt("id")%>"
onclick="return confirm('Xóa danh mục?')">
Xóa
</a>

</div>

</td>

</tr>

<%
}
%>

</table>

<!-- popup sửa -->

<div id="editModal" class="modal">

<div class="modal-box">

<h3>Sửa danh mục</h3>

<form method="post">

<input type="hidden" name="id" id="edit_id">

<input class="ios-input"
type="text"
name="tendanhmuc"
id="edit_ten">

<br><br>

<button class="ios-btn edit-btn" name="sua">
Lưu
</button>

<button type="button"
class="ios-btn delete-btn"
onclick="closeEdit()">
Đóng
</button>

</form>

</div>
</div>

</div>

<script>

function openEdit(id,ten){

document.getElementById("editModal").style.display="flex";

document.getElementById("edit_id").value=id;

document.getElementById("edit_ten").value=ten;

}

function closeEdit(){

document.getElementById("editModal").style.display="none";

}

</script>