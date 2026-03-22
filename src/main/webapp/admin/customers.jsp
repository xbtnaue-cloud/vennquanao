<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="menu.jsp" %>
<%@ page import="java.sql.*,util.DBConnection" %>
<%
String errorMessage = null;
request.setCharacterEncoding("UTF-8");

Connection conn = null;
PreparedStatement ps = null;

try {
    conn = DBConnection.getConnection();

    /* XÓA KHÁCH */
    if(request.getParameter("delete") != null) {
        try {
            String sql = "DELETE FROM taikhoan_khach WHERE id=?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, Integer.parseInt(request.getParameter("delete")));
            ps.executeUpdate();
            response.sendRedirect("customers.jsp");
        } catch(SQLException ex) {
            errorMessage = "Không thể xóa tài khoản này.";
        }
    }

    /* KHÓA / MỞ KHÓA */
    if(request.getParameter("lock") != null) {
        int id = Integer.parseInt(request.getParameter("lock"));
        String check = "SELECT status FROM taikhoan_khach WHERE id=?";
        ps = conn.prepareStatement(check);
        ps.setInt(1, id);
        ResultSet rsCheck = ps.executeQuery();

        if(rsCheck.next()) {
            String tt = rsCheck.getString("status");
            String newStatus = "active".equals(tt) ? "locked" : "active";

            String update = "UPDATE taikhoan_khach SET status=? WHERE id=?";
            ps = conn.prepareStatement(update);
            ps.setString(1, newStatus);
            ps.setInt(2, id);
            ps.executeUpdate();
        }
        response.sendRedirect("customers.jsp");
    }

    /* THÊM KHÁCH */
    if(request.getParameter("username") != null) {
        String sql = "INSERT INTO taikhoan_khach(username, email, password, status) VALUES(?,?,?,?)";
        ps = conn.prepareStatement(sql);
        ps.setString(1, request.getParameter("username"));
        ps.setString(2, request.getParameter("email"));
        ps.setString(3, request.getParameter("password"));
        ps.setString(4, "active");
        ps.executeUpdate();
        response.sendRedirect("customers.jsp");
    }

    /* SỬA KHÁCH */
    if(request.getParameter("edit_id") != null) {
        String sql = "UPDATE taikhoan_khach SET username=?, email=?, password=? WHERE id=?";
        ps = conn.prepareStatement(sql);
        ps.setString(1, request.getParameter("edit_username"));
        ps.setString(2, request.getParameter("edit_email"));
        ps.setString(3, request.getParameter("edit_password"));
        ps.setInt(4, Integer.parseInt(request.getParameter("edit_id")));
        ps.executeUpdate();
        response.sendRedirect("customers.jsp");
    }

} catch(Exception e) {
    out.println(e);
}
%>

<style>
body{ margin:0; font-family:Arial; background: linear-gradient(120deg,#0f2027,#203a43,#2c5364); color:white; }
.content{ margin-left:250px; padding:40px; }
h2{ margin-bottom:20px; }
table{ width:100%; border-collapse:collapse; border-radius:20px; overflow:hidden; backdrop-filter:blur(15px); background:rgba(255,255,255,0.06); border:1px solid rgba(255,255,255,0.2); }
th,td{ padding:14px; text-align:center; }
th{ background:rgba(255,255,255,0.15); }
tr{ border-top:1px solid rgba(255,255,255,0.1); }
tr:hover{ background:rgba(255,255,255,0.08); }
.status{ display:inline-block; padding:4px 12px; font-size:12px; font-weight:500; border-radius:20px; backdrop-filter:blur(10px); box-shadow: 0 3px 10px rgba(0,0,0,0.25), inset 0 1px 0 rgba(255,255,255,0.3); }
.active{ background:linear-gradient(135deg,#4CAF50,#2ecc71); color:white; }
.block{ background:linear-gradient(135deg,#ff5a4a,#e74c3c); color:white; }
.btn-add{ padding:10px 25px; border-radius:25px; border:none; cursor:pointer; color:white; background:linear-gradient(135deg,#2ecc71,#27ae60); }
.popup{ display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.5); justify-content:center; align-items:center; z-index: 1000; }
.popup-box{ width:400px; padding:30px; border-radius:20px; backdrop-filter:blur(25px); background:rgba(255,255,255,0.1); border:1px solid rgba(255,255,255,0.3); }
.popup-box input{ width:100%; padding:10px; margin:8px 0; border-radius:10px; border:none; box-sizing: border-box; }
.error-box{ margin-bottom: 20px; padding:14px; border-radius:18px; background: linear-gradient(135deg,#ff4b3a,#c0392b); border:1px solid rgba(255,255,255,0.25); }
td:last-child{ display:flex; flex-direction:column; gap:8px; align-items:center; }
.btn-edit, .btn-lock, .btn-delete{ width:85px; padding:6px 0; border:none; border-radius:20px; font-size:13px; font-weight:500; cursor:pointer; transition:all 0.25s ease; backdrop-filter:blur(10px); box-shadow: 0 4px 12px rgba(0,0,0,0.25), inset 0 1px 0 rgba(255,255,255,0.3); }
.btn-edit{ background:linear-gradient(135deg,#3ca9ff,#2e86de); color:white; }
.btn-lock{ background:linear-gradient(135deg,#ffd43b,#f1c40f); color:black; }
.btn-delete{ background:linear-gradient(135deg,#ff5a4a,#e74c3c); color:white; }
</style>

<div class="content">
    <h2>Danh sách tài khoản khách hàng</h2>
    <% if(errorMessage!=null){ %>
        <div class="error-box" id="errorBox"><%=errorMessage%></div>
    <% } %>
    
    <button class="btn-add" onclick="openPopup()">+ Thêm khách hàng</button>
    <br><br>

    <table>
        <tr>
            <th>ID</th>
            <th>Tên đăng nhập</th>
            <th>Email</th>
            <th>Mật khẩu</th>
            <th>Trạng thái</th>
            <th>Ngày tạo</th>
            <th>Quản lý</th>
        </tr>
        <%
        try {
            conn = DBConnection.getConnection();
            String sql = "SELECT * FROM taikhoan_khach";
            ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while(rs.next()){
        %>
        <tr>
            <td><%=rs.getInt("id")%></td>
            <td><%=rs.getString("username")%></td>
            <td><%=rs.getString("email")%></td>
            <td><%=rs.getString("password")%></td>
            <td>
                <% if("active".equals(rs.getString("status"))){ %>
                    <span class="status active">Hoạt động</span>
                <% } else { %>
                    <span class="status block">Khóa</span>
                <% } %>
            </td>
            <td><%=rs.getTimestamp("created_at")%></td>
            <td>
                <button class="btn-edit" onclick="openEdit('<%=rs.getInt("id")%>','<%=rs.getString("username")%>','<%=rs.getString("email")%>','<%=rs.getString("password")%>')">Sửa</button>
                
                <a href="customers.jsp?lock=<%=rs.getInt("id")%>">
                    <button class="btn-lock"><%="active".equals(rs.getString("status")) ? "Khóa" : "Mở khóa"%></button>
                </a>

                <a href="customers.jsp?delete=<%=rs.getInt("id")%>" onclick="return confirm('Xóa tài khoản này?')">
                    <button class="btn-delete">Xóa</button>
                </a>
            </td>
        </tr>
        <%
            }
        } catch(Exception e) { out.println(e); }
        %>
    </table>
</div>

<div class="popup" id="popup">
    <div class="popup-box">
        <h3>Thêm khách hàng</h3>
        <form method="post">
            <input type="text" name="username" placeholder="Tên đăng nhập" required>
            <input type="email" name="email" placeholder="Email" required>
            <input type="text" name="password" placeholder="Mật khẩu" required>
            <button class="btn-add" type="submit">Thêm</button>
            <button type="button" class="btn-delete" onclick="closePopup()">Hủy</button>
        </form>
    </div>
</div>

<div class="popup" id="editPopup">
    <div class="popup-box">
        <h3>Sửa khách hàng</h3>
        <form method="post">
            <input type="hidden" name="edit_id" id="edit_id">
            <input type="text" name="edit_username" id="edit_username" placeholder="Tên đăng nhập">
            <input type="email" name="edit_email" id="edit_email" placeholder="Email">
            <input type="text" name="edit_password" id="edit_password" placeholder="Mật khẩu">
            <button class="btn-add" type="submit">Lưu</button> 
            <button type="button" class="btn-delete" onclick="closeEdit()">Hủy</button>
        </form>
    </div>
</div>

<script>
function openPopup(){ document.getElementById("popup").style.display="flex"; }
function closePopup(){ document.getElementById("popup").style.display="none"; }

function openEdit(id, user, email, pass){
    document.getElementById("editPopup").style.display="flex";
    document.getElementById("edit_id").value = id;
    document.getElementById("edit_username").value = user;
    document.getElementById("edit_email").value = email;
    document.getElementById("edit_password").value = pass;
}

function closeEdit(){ document.getElementById("editPopup").style.display="none"; }

setTimeout(function(){
    var box = document.getElementById("errorBox");
    if(box) box.style.display = "none";
}, 5000);
</script>