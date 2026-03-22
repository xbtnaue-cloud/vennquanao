<%@ page contentType="text/html;charset=UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>

<%
String username=request.getParameter("username");
%>

<style>

body{
margin:0;
font-family:Segoe UI,Arial;
height:100vh;

display:flex;
justify-content:center;
align-items:center;

background:linear-gradient(135deg,#0f2027,#203a43,#2c5364);

color:white;
}


/* GLASS POPUP */

.popup{

width:420px;

padding:40px;

border-radius:30px;

background:rgba(255,255,255,0.06);

border:1px solid rgba(255,255,255,0.25);

backdrop-filter:blur(25px);

box-shadow:
0 30px 80px rgba(0,0,0,0.6),
inset 0 1px 2px rgba(255,255,255,0.4);

text-align:center;

position:relative;

}


/* glow border */

.popup::before{

content:"";

position:absolute;

inset:0;

border-radius:30px;

border:1px solid rgba(255,255,255,0.35);

box-shadow:

0 0 25px rgba(255,255,255,0.15),

inset 0 0 12px rgba(255,255,255,0.15);

pointer-events:none;

}


/* icon */

.icon{

font-size:45px;

margin-bottom:10px;

}


/* title */

h2{

margin:10px 0;

font-weight:600;

letter-spacing:1px;

}


/* text */

p{

color:#ddd;

margin-bottom:25px;

}


/* button group */

.btn-group{

display:flex;

justify-content:center;

gap:15px;

}


/* delete button */

.delete{

padding:12px 28px;

border:none;

border-radius:25px;

background:linear-gradient(135deg,#ff4b4b,#d32f2f);

color:white;

font-size:15px;

cursor:pointer;

transition:0.25s;

box-shadow:0 8px 25px rgba(255,0,0,0.4);

}

.delete:hover{

transform:scale(1.08);

}


/* cancel button */

.cancel{

padding:12px 28px;

border:none;

border-radius:25px;

background:rgba(255,255,255,0.15);

color:white;

font-size:15px;

cursor:pointer;

transition:0.25s;

backdrop-filter:blur(10px);

box-shadow:

inset 0 1px 2px rgba(255,255,255,0.5),

0 8px 25px rgba(0,0,0,0.4);

}

.cancel:hover{

transform:scale(1.08);

background:rgba(255,255,255,0.25);

}

</style>

<div class="popup">

<div class="icon">⚠️</div>

<h2>Xóa tài khoản</h2>

<p>Bạn chắc chắn muốn xóa <b><%=username%></b> ?</p>

<form method="post">

<div class="btn-group">

<button class="delete">Xóa</button>

<a href="users.jsp">
<button type="button" class="cancel">Hủy</button>
</a>

</div>

</form>

</div>

<%

if(request.getMethod().equalsIgnoreCase("POST")){

Connection conn=DBConnection.getConnection();

PreparedStatement ps=conn.prepareStatement("DELETE FROM taikhoan WHERE username=?");

ps.setString(1,username);

ps.executeUpdate();

response.sendRedirect("users.jsp");

}

%>