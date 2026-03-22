<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="menu.jsp" %>
<%@ page import="java.sql.*,util.DBConnection" %>

<style>

body{
    margin:0;
    font-family:Arial;
    background: linear-gradient(120deg,#0f2027,#203a43,#2c5364);
    color:white;
}

.content{
    margin-left:300px;
    padding:40px;
}

/* nút thêm */

.add{

    margin-top:10px;
    margin-bottom:20px;

    padding:10px 24px;

    border:none;

    border-radius:999px;

    cursor:pointer;

    color:white;

    font-weight:500;

    background:linear-gradient(135deg,#00dbde,#00a6ff);

    border:1px solid rgba(255,255,255,0.3);

    backdrop-filter:blur(10px);

    transition:0.25s;

}

.add:hover{
    transform:translateY(-2px);
    box-shadow:0 10px 20px rgba(0,0,0,0.5);
}

/* bảng glass */

table{
    width:100%;
    border-collapse:collapse;
    border-radius:20px;
    overflow:hidden;

    backdrop-filter: blur(25px);

    background: rgba(255,255,255,0.06);

    border:1px solid rgba(255,255,255,0.25);

    box-shadow:
        0 20px 60px rgba(0,0,0,0.6),
        inset 0 1px 1px rgba(255,255,255,0.4);
}

th,td{
    padding:15px;
    text-align:center;
}

th{
    background: rgba(255,255,255,0.12);
}

tr:hover{
    background: rgba(255,255,255,0.10);
}

/* nút chung */

button{

    padding:8px 18px;

    border:none;

    border-radius:999px;

    cursor:pointer;

    color:white;

    font-weight:500;

    border:1px solid rgba(255,255,255,0.3);

    backdrop-filter: blur(10px);

    transition:0.25s;

}

button:hover{

    transform:translateY(-2px);

    box-shadow:0 10px 20px rgba(0,0,0,0.5);

}

/* sửa */

.edit{
    background:linear-gradient(135deg,#4facfe,#00c6ff);
}

/* xóa */

.delete{
    background:linear-gradient(135deg,#ff6a6a,#ff3d3d);
}

/* hiệu ứng lăng kính */

.prism-box{

    position:relative;

}

.prism-box:before{

    content:"";

    position:absolute;

    top:-2px;

    left:-2px;

    right:-2px;

    bottom:-2px;

    border-radius:22px;

    background:linear-gradient(
        120deg,
        rgba(255,255,255,0.4),
        rgba(255,255,255,0.05),
        rgba(255,255,255,0.4)
    );

    opacity:0.3;

    pointer-events:none;

}

</style>

<div class="content">

<h2>Phân quyền tài khoản</h2>

<!-- nút thêm nằm dưới tiêu đề -->

<a href="add_user.jsp">
<button class="add">+ Thêm tài khoản</button>
</a>

<div class="prism-box">

<table>

<tr>
<th>Tên đăng nhập</th>
<th>Vai trò</th>
<th>Trạng thái</th>
<th>Ngày tạo</th>
<th>Chức năng</th>
</tr>

<%
Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;

try{

    conn = DBConnection.getConnection();

    String sql = "SELECT * FROM taikhoan";

    ps = conn.prepareStatement(sql);

    rs = ps.executeQuery();

    while(rs.next()){

        String username = rs.getString("username");
%>

<tr>

<td><%= username %></td>

<td>
<%
String roleUser = rs.getString("role");

if(roleUser.equals("admin")){
    out.print("Quản trị viên");
}else if(roleUser.equals("manager")){
    out.print("Quản lý");
}else{
    out.print("Nhân viên");
}
%>
</td>

<td>
<%
String trangthai = rs.getString("trangthai");

if(trangthai.equals("hoatdong")){
    out.print("Hoạt động");
}else{
    out.print("Khóa");
}
%>
</td>

<td><%= rs.getTimestamp("created_at") %></td>

<td>

<a href="edit_user.jsp?username=<%=username%>">
<button class="edit">Sửa</button>
</a>

<a href="delete_user.jsp?username=<%=username%>"
onclick="return confirm('Bạn có chắc muốn xóa tài khoản này?')">
<button class="delete">Xóa</button>
</a>

</td>

</tr>

<%
    }

}catch(Exception e){
    out.println("Lỗi: "+e.getMessage());
}
%>

</table>

</div>

</div>