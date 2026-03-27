<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="menu.jsp" %>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, util.DBConnection" %>

<%
    request.setCharacterEncoding("UTF-8");
    Connection conn = DBConnection.getConnection();
    PreparedStatement ps = null;
    ResultSet rs = null;

    // --- 1. XỬ LÝ LỆNH XÓA (BACKEND NHÚNG) ---
    if(request.getParameter("xoa") != null){
        try {
            int idXoa = Integer.parseInt(request.getParameter("xoa"));
            ps = conn.prepareStatement("DELETE FROM Contact WHERE id = ?");
            ps.setInt(1, idXoa);
            ps.executeUpdate();
            ps.close();
            // Xóa xong thì load lại trang để cập nhật danh sách
            response.sendRedirect("admin_contact.jsp"); 
            return;
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // --- 2. LẤY DANH SÁCH HIỂN THỊ ---
    List<Map<String, String>> dsTinNhan = new ArrayList<>();
    SimpleDateFormat sdf = new SimpleDateFormat("HH:mm dd/MM/yyyy");

    try {
        String sql = "SELECT * FROM Contact ORDER BY sent_date DESC"; 
        ps = conn.prepareStatement(sql);
        rs = ps.executeQuery();
        while(rs.next()){
            Map<String, String> row = new LinkedHashMap<>();
            row.put("id", String.valueOf(rs.getInt("id")));
            row.put("name", rs.getString("name"));
            row.put("email", rs.getString("email"));
            row.put("message", rs.getString("message"));
            Timestamp ts = rs.getTimestamp("sent_date");
            row.put("date", ts != null ? sdf.format(ts) : "—");
            dsTinNhan.add(row);
        }
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        if(rs != null) rs.close();
        if(ps != null) ps.close();
        if(conn != null) conn.close();
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Quản lý Phản hồi — VennShop</title>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
/* --- GIỮ NGUYÊN STYLE PRISM CỦA NÍ --- */
*, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
body {
    font-family: 'Outfit', sans-serif;
    min-height: 100vh;
    background:
        radial-gradient(ellipse 80% 60% at 15% 10%,  rgba(0,120,255,0.38) 0%, transparent 60%),
        radial-gradient(ellipse 55% 70% at 85% 85%,  rgba(0,60,200,0.32) 0%, transparent 60%),
        linear-gradient(135deg, #000d1f 0%, #001433 45%, #000e24 100%);
    color: #e8f0fe;
}
.prism-accent { position: fixed; top: 0; left: 260px; right: 0; height: 1px; background: linear-gradient(90deg, transparent, rgba(0,140,255,0.5), transparent); z-index: 2; }
.content { margin-left: 260px; padding: 40px; }
.page-header { margin-bottom: 30px; }
.page-title { font-size: 26px; font-weight: 600; color: #fff; }
.page-sub { font-size: 13px; color: rgba(255,255,255,0.3); }

.glass-card {
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(30px);
    border: 1px solid rgba(255,255,255,0.1);
    border-radius: 20px;
    overflow: hidden;
    box-shadow: 0 20px 50px rgba(0,0,0,0.3);
}

table { width: 100%; border-collapse: collapse; }
thead { background: rgba(255,255,255,0.05); }
th { padding: 15px 20px; font-size: 11px; text-transform: uppercase; letter-spacing: 1px; color: rgba(255,255,255,0.4); text-align: left; }
td { padding: 18px 20px; border-bottom: 1px solid rgba(255,255,255,0.05); font-size: 13.5px; }
tbody tr:hover { background: rgba(255,255,255,0.04); }

.id-cell { color: rgba(255,255,255,0.25); font-weight: bold; }
.name-cell { font-weight: 600; color: #fff; }
.email-cell { color: #60b0ff; }
.date-cell { font-size: 12px; color: rgba(255,255,255,0.4); }
.msg-cell { color: rgba(255,255,255,0.7); line-height: 1.5; }

/* --- STYLE NÚT XÓA --- */
.btn-del {
    padding: 8px 16px; 
    border-radius: 10px;
    background: rgba(255,60,60,0.12); 
    border: 1px solid rgba(255,80,80,0.25);
    color: #ff7070; 
    text-decoration: none; 
    font-size: 12px;
    font-weight: 600;
    transition: all 0.3s;
    display: inline-flex;
    align-items: center;
    gap: 6px;
}
.btn-del:hover {
    background: rgba(255,60,60,0.25);
    border-color: #ff7070;
    transform: translateY(-2px);
    box-shadow: 0 5px 15px rgba(255,60,60,0.2);
}
</style>
</head>

<body>
<div class="prism-accent"></div>

<div class="content">
    <div class="page-header">
        <div class="page-title">Hệ thống Phản hồi</div>
        <div class="page-sub">Quản lý và xóa các tin nhắn không cần thiết</div>
    </div>

    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th style="width: 70px;">ID</th>
                    <th style="width: 150px;">Khách hàng</th>
                    <th style="width: 200px;">Email</th>
                    <th>Nội dung</th>
                    <th style="width: 160px;">Ngày gửi</th>
                    <th style="width: 100px; text-align:center;">Thao tác</th>
                </tr>
            </thead>
            <tbody>
                <% if(dsTinNhan.isEmpty()){ %>
                    <tr><td colspan="6" style="text-align:center; padding:60px; color:rgba(255,255,255,0.2);">Hòm thư trống</td></tr>
                <% } else {
                    for(Map<String, String> m : dsTinNhan){
                %>
                <tr>
                    <td class="id-cell">#<%= m.get("id") %></td>
                    <td class="name-cell"><%= m.get("name") %></td>
                    <td class="email-cell"><%= m.get("email") %></td>
                    <td class="msg-cell"><%= m.get("message") %></td>
                    <td class="date-cell">
                        <i class="far fa-clock" style="margin-right:5px;"></i>
                        <%= m.get("date") %>
                    </td>
                    <td style="text-align:center;">
                        <a class="btn-del" href="admin_contact.jsp?xoa=<%= m.get("id") %>" 
                           onclick="return confirm('Má có chắc muốn xóa tin nhắn của <%= m.get("name") %> không?')">
                            <i class="fas fa-trash-alt"></i> Xóa
                        </a>
                    </td>
                </tr>
                <% } } %>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>