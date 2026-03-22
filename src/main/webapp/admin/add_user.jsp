<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*,util.DBConnection"%>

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

/* nền tối */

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

position:relative;

}

/* viền lăng kính */

.popup:before{

content:"";

position:absolute;

top:-2px;
left:-2px;
right:-2px;
bottom:-2px;

border-radius:30px;

background:linear-gradient(
120deg,
rgba(255,255,255,0.5),
rgba(255,255,255,0.1),
rgba(255,255,255,0.5)
);

opacity:0.35;

pointer-events:none;

}

h2{
margin-bottom:25px;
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

backdrop-filter:blur(15px);

}

/* placeholder */

input::placeholder{

color:rgba(255,255,255,0.8);

}

/* button */

button{

margin-top:15px;

padding:10px 25px;

border:none;

border-radius:999px;

cursor:pointer;

font-size:15px;

font-weight:500;

transition:0.25s;

}

/* lưu */

.save{

background:linear-gradient(135deg,#38ef7d,#11998e);

color:white;

}

/* hủy */

.cancel{

background:rgba(255,255,255,0.25);

color:white;

margin-left:10px;

}

/* hover */

button:hover{

transform:translateY(-2px);

box-shadow:0 10px 20px rgba(0,0,0,0.6);

}

</style>

<div class="overlay">

<div class="popup">

<h2>Thêm tài khoản</h2>

<form method="post">

<input name="username" placeholder="Tên đăng nhập" required>

<input name="password" placeholder="Mật khẩu" required>

<select name="role">
<option value="admin">Quản trị viên</option>
<option value="manager">Quản lý</option>
<option value="staff">Nhân viên</option>
</select>

<select name="trangthai">
<option value="hoatdong">Hoạt động</option>
<option value="khoa">Khóa</option>
</select>

<br>

<button class="save">Lưu</button>

<a href="users.jsp">
<button type="button" class="cancel">Hủy</button>
</a>

</form>

</div>

</div>

<%

if("POST".equalsIgnoreCase(request.getMethod())){

try{

String username=request.getParameter("username");
String password=request.getParameter("password");
String role=request.getParameter("role");
String trangthai=request.getParameter("trangthai");

Connection conn=DBConnection.getConnection();

String sql="INSERT INTO taikhoan(username,password,role,trangthai,created_at) VALUES(?,?,?,?,NOW())";

PreparedStatement ps=conn.prepareStatement(sql);

ps.setString(1,username);
ps.setString(2,password);
ps.setString(3,role);
ps.setString(4,trangthai);

ps.executeUpdate();

response.sendRedirect("users.jsp");

}catch(Exception e){
out.println("Lỗi SQL: "+e.getMessage());
}

}

%>