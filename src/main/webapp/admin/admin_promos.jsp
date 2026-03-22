<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*, util.DBConnection" %>
<%
    // Bảo mật: Chỉ Admin mới được vào trang này
    String role = (String)session.getAttribute("role");
    if(role == null || !role.trim().toLowerCase().equals("admin")){
        response.sendRedirect("dashboard.jsp?error=denied");
        return;
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Hệ Thống Voucher - VENNSHOP Admin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #00f0ff; --bg-dark: #061115;
            --glass-card: rgba(255, 255, 255, 0.03); --glass-border: rgba(255, 255, 255, 0.1);
            --red: #ff3b30; --green: #34c759; --amber: #ffca28;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            background: var(--bg-dark); font-family: 'Segoe UI', sans-serif; color: white;
            min-height: 100vh; display: flex; overflow-x: hidden;
            background-image: radial-gradient(circle at 70% 20%, rgba(0, 240, 255, 0.03), transparent);
        }
        .main-content { flex: 1; margin-left: 240px; padding: 60px 40px 0 40px; min-height: 100vh; display: flex; flex-direction: column; }
        .header-section { margin-bottom: 40px; }
        .header-section h2 { font-size: 28px; font-weight: 800; text-transform: uppercase; }
        .header-section p { color: var(--primary); font-size: 11px; font-weight: 700; margin-top: 8px; opacity: 0.8; }
        .layout-grid { display: grid; grid-template-columns: 380px 1fr; gap: 30px; align-items: start; }
        .glass-panel {
            background: var(--glass-card); backdrop-filter: blur(25px); border: 1px solid var(--glass-border);
            border-radius: 30px; padding: 30px; box-shadow: 0 25px 50px rgba(0,0,0,0.4);
        }
        .panel-title { font-size: 16px; font-weight: 800; margin-bottom: 25px; color: var(--primary); text-transform: uppercase; }
        .form-item { margin-bottom: 20px; }
        label { display: block; font-size: 11px; margin-bottom: 8px; opacity: 0.5; text-transform: uppercase; font-weight: 700; }
        input {
            width: 100%; padding: 14px 18px; background: rgba(0,0,0,0.5); border: 1px solid var(--glass-border);
            border-radius: 15px; color: white; outline: none; transition: 0.3s;
        }
        input:focus { border-color: var(--primary); box-shadow: 0 0 15px rgba(0, 240, 255, 0.15); }
        .btn-save {
            width: 100%; padding: 16px; background: var(--primary); color: #000; border: none;
            border-radius: 15px; font-weight: 900; text-transform: uppercase; cursor: pointer; transition: 0.3s; margin-top: 10px;
        }
        .btn-save:hover { background: #fff; transform: translateY(-3px); }
        table { width: 100%; border-collapse: collapse; }
        th { text-align: left; padding: 15px; font-size: 11px; color: var(--primary); border-bottom: 1px solid var(--glass-border); text-transform: uppercase; }
        td { padding: 18px 15px; font-size: 14px; border-bottom: 1px solid rgba(255,255,255,0.03); vertical-align: middle; }
        .badge { display: inline-flex; align-items: center; justify-content: center; padding: 8px 16px; border-radius: 100px; font-size: 10px; font-weight: 800; min-width: 110px; }
        .badge-on { background: rgba(52, 199, 89, 0.1); color: var(--green); border: 1px solid rgba(52, 199, 89, 0.3); }
        .badge-off { background: rgba(255, 59, 48, 0.1); color: var(--red); border: 1px solid rgba(255, 59, 48, 0.3); }
        .action-container { display: flex; gap: 12px; justify-content: center; }
        .glass-btn {
            width: 38px; height: 38px; display: flex; align-items: center; justify-content: center;
            border-radius: 12px; backdrop-filter: blur(10px); text-decoration: none; transition: 0.3s;
        }
        .edit-btn { background: rgba(255, 202, 40, 0.08); border: 1px solid rgba(255, 202, 40, 0.2); color: var(--amber); }
        .del-btn { background: rgba(255, 59, 48, 0.08); border: 1px solid rgba(255, 59, 48, 0.2); color: var(--red); }
        .bottom-spacer { height: 120px; }
        ::-webkit-scrollbar { display: none; }
    </style>
</head>
<body>

    <jsp:include page="menu.jsp" /> 

    <div class="main-content">
        <div class="header-section">
            <h2>Hệ Thống Voucher</h2>
            <p>QUẢN LÝ CHIẾN DỊCH KHUYẾN MÃI MARKETING</p>
        </div>

        <div class="layout-grid">
            <div class="glass-panel">
                <div class="panel-title" id="form-title"><i class="fas fa-plus-circle"></i> Tạo Mã Mới</div>
                <form action="${pageContext.request.contextPath}/AddPromoServlet" method="POST" id="promo-form">
                    <input type="hidden" id="form-id" name="id" value="">
                    <div class="form-item">
                        <label>Mã Code</label>
                        <input type="text" id="form-code" name="ma_code" placeholder="VD: CHAOHE2026" required autocomplete="off">
                    </div>
                    <div class="form-item">
                        <label>Mức Giảm (0.1 = 10%)</label>
                        <input type="number" id="form-pct" step="0.01" min="0" max="1" name="phan_tram" placeholder="0.10" required>
                    </div>
                    <div class="form-item">
                        <label>Ngày Hết Hạn</label>
                        <input type="datetime-local" id="form-expiry" name="ngay_het_han" required>
                    </div>
                    <button type="submit" id="btn-submit" class="btn-save">LƯU VÀO HỆ THỐNG</button>
                    <button type="button" id="btn-cancel" class="btn-save" style="display:none; background: rgba(255,255,255,0.1); margin-top: 10px; color: #ccc;" onclick="resetForm()">HỦY CHẾ ĐỘ SỬA</button>
                </form>
            </div>

            <div class="glass-panel">
                <div class="panel-title"><i class="fas fa-list-ul"></i> Danh Sách Mã Đang Chạy</div>
                <table>
                    <thead>
                        <tr>
                            <th>Mã Voucher</th><th>Mức Giảm</th><th>Hết Hạn</th><th>Trạng Thái</th><th style="text-align: center;">Hành động</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try (Connection conn = DBConnection.getConnection()) {
                                String sql = "SELECT *, IF(ngay_het_han > NOW(), 1, 0) as con_han FROM magiamgia ORDER BY id DESC";
                                Statement st = conn.createStatement();
                                ResultSet rs = st.executeQuery(sql);
                                while(rs.next()){
                                    boolean isActive = (rs.getInt("con_han") == 1 && rs.getInt("trang_thai") == 1);
                                    String rawTimestamp = rs.getTimestamp("ngay_het_han").toString();
                        %>
                        <tr>
                            <td style="font-weight: 800; color: var(--primary);"><%= rs.getString("ma_code") %></td>
                            <td><%= (int)(rs.getDouble("phan_tram_giam") * 100) %>%</td>
                            <td style="opacity: 0.5; font-size: 12px;"><%= rawTimestamp.substring(0, 16) %></td>
                            <td><span class="badge <%= isActive ? "badge-on" : "badge-off" %>"><%= isActive ? "HOẠT ĐỘNG" : "HẾT HẠN" %></span></td>
                            <td>
                                <div class="action-container">
                                    <a href="javascript:void(0)" class="glass-btn edit-btn" title="Sửa mã" 
                                       onclick="editPromo('<%= rs.getInt("id") %>', '<%= rs.getString("ma_code") %>', '<%= rs.getDouble("phan_tram_giam") %>', '<%= rawTimestamp %>')">
                                        <i class="fas fa-pen-nib"></i>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/DeletePromoServlet?id=<%= rs.getInt("id") %>" 
                                       class="glass-btn del-btn" 
                                       onclick="return confirm('Ní có chắc muốn xóa mã này không?')">
                                        <i class="fas fa-trash-alt"></i>
                                    </a>
                                </div>
                            </td>
                        </tr>
                        <% } } catch(Exception e) { e.printStackTrace(); } %>
                    </tbody>
                </table>
            </div>
        </div>
        <div class="bottom-spacer"></div>
    </div>

<script>
function editPromo(id, code, pct, expiry) {
    document.getElementById('form-title').innerHTML = '<i class="fas fa-pen-nib"></i> Đang Sửa Mã: ' + code;
    document.getElementById('btn-submit').innerText = 'CẬP NHẬT THAY ĐỔI';
    document.getElementById('btn-cancel').style.display = 'block';
    document.getElementById('form-id').value = id;
    document.getElementById('form-code').value = code;
    document.getElementById('form-pct').value = pct;
    if(expiry) {
        let formattedDate = expiry.replace(" ", "T").substring(0, 16);
        document.getElementById('form-expiry').value = formattedDate;
    }
    window.scrollTo({ top: 0, behavior: 'smooth' });
}
function resetForm() {
    document.getElementById('form-id').value = '';
    document.getElementById('promo-form').reset();
    document.getElementById('form-title').innerHTML = '<i class="fas fa-plus-circle"></i> Tạo Mã Mới';
    document.getElementById('btn-submit').innerText = 'LƯU VÀO HỆ THỐNG';
    document.getElementById('btn-cancel').style.display = 'none';
}
</script>
</body>
</html>