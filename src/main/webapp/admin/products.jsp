<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>

<jsp:include page="menu.jsp"/>

<%
request.setCharacterEncoding("UTF-8");

Connection conn=null;
PreparedStatement ps=null;

/* THÊM */

if("add".equals(request.getParameter("action"))){

conn=DBConnection.getConnection();

String sql="INSERT INTO sanpham(tensp,gia,mota,hinhanh,danhmuc_id,soluong) VALUES(?,?,?,?,?,?)";

ps=conn.prepareStatement(sql);

ps.setString(1,request.getParameter("tensp"));
ps.setString(2,request.getParameter("gia"));
ps.setString(3,request.getParameter("mota"));
ps.setString(4,request.getParameter("hinhanh"));
ps.setString(5,request.getParameter("danhmuc"));
ps.setString(6,request.getParameter("soluong"));

ps.executeUpdate();

response.sendRedirect("products.jsp");
return;
}

/* UPDATE */

if("update".equals(request.getParameter("action"))){

conn=DBConnection.getConnection();

String sql="UPDATE sanpham SET tensp=?,gia=?,mota=?,hinhanh=?,danhmuc_id=?,soluong=? WHERE id=?";

ps=conn.prepareStatement(sql);

ps.setString(1,request.getParameter("tensp"));
ps.setString(2,request.getParameter("gia"));
ps.setString(3,request.getParameter("mota"));
ps.setString(4,request.getParameter("hinhanh"));
ps.setString(5,request.getParameter("danhmuc"));
ps.setString(6,request.getParameter("soluong"));
ps.setString(7,request.getParameter("id"));

ps.executeUpdate();

response.sendRedirect("products.jsp");
return;
}

/* DELETE */

if(request.getParameter("delete")!=null){

conn=DBConnection.getConnection();

int id=Integer.parseInt(request.getParameter("delete"));

PreparedStatement ps1=conn.prepareStatement("DELETE FROM giohang WHERE sanpham_id=?");
ps1.setInt(1,id);
ps1.executeUpdate();

PreparedStatement ps2=conn.prepareStatement("DELETE FROM chitietdonhang WHERE sanpham_id=?");
ps2.setInt(1,id);
ps2.executeUpdate();

PreparedStatement ps3=conn.prepareStatement("DELETE FROM sanpham WHERE id=?");
ps3.setInt(1,id);
ps3.executeUpdate();

response.sendRedirect("products.jsp");
return;
}
%>

<html>

<head>

<title>Quản lý sản phẩm</title>

<style>

body{
margin:0;
font-family:Arial;
background:linear-gradient(120deg,#0f2027,#203a43,#2c5364);
color:white;
}

.content{
margin-left:300px;
padding:40px;
}

.glass-box{
background:rgba(255,255,255,0.08);
backdrop-filter:blur(20px);
border-radius:18px;
padding:30px;
}

.liquid-btn{

padding:8px 18px;

border:none;

border-radius:20px;

font-size:13px;
font-weight:500;

cursor:pointer;

color:white;

text-decoration:none;

backdrop-filter:blur(14px);

box-shadow:
0 6px 18px rgba(0,0,0,0.35),
inset 0 1px 0 rgba(255,255,255,0.4);

transition:all .25s ease;

}

table{
width:100%;
border-collapse:collapse;
margin-top:30px;
}

th,td{
padding:14px;
text-align:center;
border-bottom:1px solid rgba(255,255,255,0.2);
}

th{
background:rgba(255,255,255,0.15);
}

.popup{
position:fixed;
top:0;
left:0;
width:100%;
height:100%;
display:none;
align-items:center;
justify-content:center;
background:rgba(0,0,0,0.5);
}

.popup-box{
width:450px;
background:rgba(255,255,255,0.1);
backdrop-filter:blur(20px);
border-radius:18px;
padding:30px;
}

input,textarea,select{
width:100%;
padding:8px;
margin-bottom:12px;
border:none;
border-radius:8px;
}
/* nút thêm */

.add-btn{

background:linear-gradient(135deg,#38ef7d,#11998e);

}

/* nút sửa */

.edit-btn{

background:linear-gradient(135deg,#3ca9ff,#2e86de);

}

/* nút xoá */

.delete-btn{

background:linear-gradient(135deg,#ff5a4a,#e74c3c);

}

/* hover */

.liquid-btn:hover{

transform:translateY(-2px) scale(1.05);

box-shadow:
0 10px 25px rgba(0,0,0,0.45);

}
</style>

<script>

function openAdd(){
document.getElementById("addPopup").style.display="flex";
}

function closeAdd(){
document.getElementById("addPopup").style.display="none";
}

function openEdit(id,name,price,mota,img,dm,sl){

	document.getElementById("editPopup").style.display="flex";

	document.getElementById("eid").value=id;
	document.getElementById("egia").value=price;
	document.getElementById("emota").value=mota;
	document.getElementById("ehinhanh").value=img;
	document.getElementById("esoluong").value=sl;

	document.getElementById("edanhmuc").value=dm;

	var nameSelect=document.getElementById("etensp");

	for(var i=0;i<nameSelect.options.length;i++){

	var iddm=nameSelect.options[i].getAttribute("data-id");

	if(iddm==dm){

	nameSelect.selectedIndex=i;
	break;

	}

	}

	}

function closeEdit(){
document.getElementById("editPopup").style.display="none";
}
function syncByName(){

	var select=document.getElementById("tensp_select");
	var id=select.options[select.selectedIndex].getAttribute("data-id");

	document.getElementById("danhmuc_select").value=id;

	}

	function syncByID(){

	var select=document.getElementById("danhmuc_select");
	var name=select.options[select.selectedIndex].getAttribute("data-name");

	var nameSelect=document.getElementById("tensp_select");

	for(var i=0;i<nameSelect.options.length;i++){

	if(nameSelect.options[i].value==name){

	nameSelect.selectedIndex=i;
	break;

	}

	}

	}
	function editSyncByName(){

		var select=document.getElementById("etensp");

		var id=select.options[select.selectedIndex].getAttribute("data-id");

		document.getElementById("edanhmuc").value=id;

		}

		function editSyncByID(){

		var select=document.getElementById("edanhmuc");

		var name=select.options[select.selectedIndex].getAttribute("data-name");

		var nameSelect=document.getElementById("etensp");

		for(var i=0;i<nameSelect.options.length;i++){

		if(nameSelect.options[i].value==name){

		nameSelect.selectedIndex=i;

		break;

		}

		}

		}
	
</script>

</head>

<body>

<div class="content">

<div class="glass-box">

<h2>Quản lý sản phẩm</h2>

<button class="liquid-btn add-btn" onclick="openAdd()">+ Thêm sản phẩm</button>

<table>

<tr>
<th>ID</th>
<th>Tên</th>
<th>Giá</th>
<th>Mô tả</th>
<th>Ảnh</th>
<th>Số lượng</th>
<th>Chức năng</th>
</tr>

<%

conn=DBConnection.getConnection();

String sql = "SELECT s.*, d.tendanhmuc " +
        "FROM sanpham s " +
        "LEFT JOIN danhmuc d ON s.danhmuc_id = d.id";

Statement st=conn.createStatement();
ResultSet rs=st.executeQuery(sql);

while(rs.next()){

%>

<tr>

<td><%=rs.getInt("id")%></td>

<td><%=rs.getString("tensp")%></td>

<td><%=rs.getString("gia")%></td>
<td style="max-width: 200px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">
            <%=rs.getString("mota") != null ? rs.getString("mota") : "Chưa có mô tả"%>
        </td>
<td>
   <img src="/Vennshop/images/<%=rs.getString("hinhanh")%>" width="60">
</td>

<td><%=rs.getInt("soluong")%></td>

<td>

<button class="liquid-btn edit-btn"
onclick="openEdit('<%=rs.getInt("id")%>',
'<%=rs.getString("tensp")%>',
'<%=rs.getString("gia")%>',
'<%=rs.getString("mota")%>',
'<%=rs.getString("hinhanh")%>',
'<%=rs.getInt("danhmuc_id")%>',
'<%=rs.getInt("soluong")%>')">
Sửa
</button>

<a class="liquid-btn delete-btn"
href="products.jsp?delete=<%=rs.getInt("id")%>"
onclick="return confirm('Xóa sản phẩm?')">
Xóa
</a>

</td>

</tr>

<%
}
%>

</table>

</div>

</div>

<!-- POPUP ADD -->

<div class="popup" id="addPopup">

<div class="popup-box">

<h3>Thêm sản phẩm</h3>

<form method="post">

<input type="hidden" name="action" value="add">

Tên sản phẩm
<select id="tensp_select" name="tensp" onchange="syncByName()">

<%
Connection connDM=DBConnection.getConnection();
Statement stDM=connDM.createStatement();
ResultSet rsDM=stDM.executeQuery("SELECT * FROM danhmuc");

while(rsDM.next()){
%>

<option value="<%=rsDM.getString("tendanhmuc")%>" 
data-id="<%=rsDM.getInt("id")%>">

<%=rsDM.getString("tendanhmuc")%>

</option>

<%
}
%>

</select>

Giá
<input name="gia">

Mô tả
<textarea name="mota"></textarea>

Hình ảnh
<input name="hinhanh">

Danh mục
<select id="danhmuc_select" name="danhmuc" onchange="syncByID()">

<%
Connection connDM2=DBConnection.getConnection();
Statement stDM2=connDM2.createStatement();
ResultSet rsDM2=stDM2.executeQuery("SELECT * FROM danhmuc");

while(rsDM2.next()){
%>

<option value="<%=rsDM2.getInt("id")%>" 
data-name="<%=rsDM2.getString("tendanhmuc")%>">

<%=rsDM2.getInt("id")%>

</option>

<%
}
%>

</select>

Số lượng
<input name="soluong">

<button class="liquid-btn add-btn">Lưu</button>
<button type="button" class="liquid-btn add-btn" onclick="closeAdd()">Đóng</button>

</form>

</div>

</div>

<!-- POPUP EDIT -->

<!-- POPUP EDIT -->

<div class="popup" id="editPopup">

<div class="popup-box">

<h3>Sửa sản phẩm</h3>

<form method="post">

<input type="hidden" name="action" value="update">
<input type="hidden" id="eid" name="id">

Tên sản phẩm
<select id="etensp" name="tensp" onchange="editSyncByName()">

<%
Connection connDM3=DBConnection.getConnection();
Statement stDM3=connDM3.createStatement();
ResultSet rsDM3=stDM3.executeQuery("SELECT * FROM danhmuc");

while(rsDM3.next()){
%>

<option value="<%=rsDM3.getString("tendanhmuc")%>" 
data-id="<%=rsDM3.getInt("id")%>">

<%=rsDM3.getString("tendanhmuc")%>

</option>

<%
}
%>

</select>

Giá
<input id="egia" name="gia">

Mô tả
<textarea id="emota" name="mota"></textarea>

Hình ảnh
<input id="ehinhanh" name="hinhanh">

Danh mục
<select id="edanhmuc" name="danhmuc" onchange="editSyncByID()">

<%
Connection connDM4=DBConnection.getConnection();
Statement stDM4=connDM4.createStatement();
ResultSet rsDM4=stDM4.executeQuery("SELECT * FROM danhmuc");

while(rsDM4.next()){
%>

<option value="<%=rsDM4.getInt("id")%>" 
data-name="<%=rsDM4.getString("tendanhmuc")%>">

<%=rsDM4.getInt("id")%>

</option>

<%
}
%>

</select>

Số lượng
<input id="esoluong" name="soluong">

<button class="liquid-btn edit-btn">Cập nhật</button>
<button type="button" class="liquid-btn edit-btn" onclick="closeEdit()">Đóng</button>

</form>

</div>

</div>

</body>
</html>