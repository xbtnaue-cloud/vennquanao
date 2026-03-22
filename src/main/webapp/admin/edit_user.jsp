<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection"%>

<%

request.setCharacterEncoding("UTF-8");

String username=request.getParameter("username");

Connection conn=DBConnection.getConnection();

PreparedStatement ps=conn.prepareStatement("SELECT * FROM taikhoan WHERE username=?");
ps.setString(1,username);

ResultSet rs=ps.executeQuery();
rs.next();

%>

<style>

body{
margin:0;
font-family:Arial;
height:100vh;
display:flex;
justify-content:center;
align-items:center;
background:linear-gradient(120deg,#0f2027,#203a43,#2c5364);
color:white;
}

/* overlay */

.overlay{
position:absolute;
top:0;
left:0;
width:100%;
height:100%;
background:rgba(0,0,0,0.55);
backdrop-filter:blur(8px);
display:flex;
justify-content:center;
align-items:center;
}

/* popup */

.popup{
width:420px;
padding:40px;
border-radius:28px;
background:rgba(255,255,255,0.08);
border:1px solid rgba(255,255,255,0.35);
backdrop-filter:blur(35px);
box-shadow:
0 30px 80px rgba(0,0,0,0.7),
inset 0 1px 1px rgba(255,255,255,0.45);
text-align:center;
}

/* input */

input,select{
width:90%;
padding:13px 18px;
margin:10px 0;
border-radius:999px;
border:1px solid rgba(255,255,255,0.35);
background:rgba(255,255,255,0.15);
color:white;
outline:none;
}

/* button */

button{
margin-top:15px;
padding:10px 25px;
border:none;
border-radius:999px;
cursor:pointer;
font-size:15px;
}

/* cập nhật */

.save{
background:linear-gradient(135deg,#4facfe,#00c6ff);
color:white;
}

/* hủy */

.cancel{
display:inline-block;
padding:10px 25px;
border-radius:999px;
background:rgba(255,255,255,0.25);
color:white;
text-decoration:none;
margin-left:10px;
}

button:hover,.cancel:hover{
transform:translateY(-2px);
box-shadow:0 10px 20px rgba(0,0,0,0.6);
}

</style>

<div class="overlay">

<div class="popup">

<h2>Sửa tài khoản</h2>

<form method="post">

<input name="username" value="<%=rs.getString("username")%>" readonly>

<input type="password" name="password" placeholder="Mật khẩu mới (để trống nếu không đổi)">

<select name="role">

<option value="admin" <%=rs.getString("role").equals("admin")?"selected":""%>>Quản trị viên</option>

<option value="manager" <%=rs.getString("role").equals("manager")?"selected":""%>>Quản lý</option>

<option value="staff" <%=rs.getString("role").equals("staff")?"selected":""%>>Nhân viên</option>

</select>

<select name="trangthai">

<option value="hoatdong" <%=rs.getString("trangthai").equals("hoatdong")?"selected":""%>>Hoạt động</option>

<option value="khoa" <%=rs.getString("trangthai").equals("khoa")?"selected":""%>>Khóa</option>

</select>

<br>

<button type="submit" class="save">Cập nhật</button>

<a href="users.jsp" class="cancel">Hủy</a>

</form>

</div>

</div>

<%

if(request.getMethod().equalsIgnoreCase("POST")){

String password=request.getParameter("password");
String role=request.getParameter("role");
String trangthai=request.getParameter("trangthai");

PreparedStatement update;

if(password!=null && !password.trim().equals("")){
    
    update=conn.prepareStatement(
    "UPDATE taikhoan SET password=?,role=?,trangthai=? WHERE username=?");
    
    update.setString(1,password);
    update.setString(2,role);
    update.setString(3,trangthai);
    update.setString(4,username);

}else{

    update=conn.prepareStatement(
    "UPDATE taikhoan SET role=?,trangthai=? WHERE username=?");

    update.setString(1,role);
    update.setString(2,trangthai);
    update.setString(3,username);

}

update.executeUpdate();

response.sendRedirect("users.jsp");

}

%>