<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<% 
    request.setCharacterEncoding("UTF-8"); 
    response.setCharacterEncoding("UTF-8"); 
%>
<%@ page import="java.sql.*,util.DBConnection"%>

<jsp:include page="menu.jsp"/>

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&family=Plus+Jakarta+Sans:wght@300;500;700&display=swap" rel="stylesheet">

<style>
    :root {
        --primary: #00f0ff;
        --secondary: #7000ff;
        --bg: #040a0c;
        --glass: rgba(10, 20, 25, 0.85);
        --border: rgba(255, 255, 255, 0.08);
        --glow: 0 0 15px rgba(0, 240, 255, 0.3);
        --transition: all 0.4s cubic-bezier(0.165, 0.84, 0.44, 1);
    }

    body {
        margin: 0;
        font-family: 'Plus Jakarta Sans', sans-serif;
        background: var(--bg);
        background-image: 
            radial-gradient(circle at 20% 30%, rgba(0, 240, 255, 0.03) 0%, transparent 50%),
            radial-gradient(circle at 80% 70%, rgba(112, 0, 255, 0.03) 0%, transparent 50%);
        background-attachment: fixed;
        color: #e0e0e0;
        min-height: 100vh;
        padding: 80px 0;
    }

    .glass-card {
        max-width: 1150px; /* Tăng rộng ra chút vì nhiều cột */
        margin: 0 auto;
        margin-left: 320px;
        padding: 50px;
        background: var(--glass);
        backdrop-filter: blur(30px);
        -webkit-backdrop-filter: blur(30px);
        border-radius: 40px;
        border: 1px solid var(--border);
        border-top: 1px solid rgba(255, 255, 255, 0.15);
        box-shadow: 0 50px 100px rgba(0, 0, 0, 0.9);
        position: relative;
        overflow: hidden;
    }

    h2 {
        font-family: 'Orbitron', sans-serif;
        font-size: 24px;
        letter-spacing: 3px;
        color: #fff;
        margin-bottom: 40px;
        display: flex;
        align-items: center;
        gap: 15px;
        text-shadow: var(--glow);
    }

    h2 i { color: var(--primary); }

    .table-container {
        width: 100%;
        overflow-x: auto;
        border-radius: 25px;
        background: rgba(0, 0, 0, 0.4);
        padding: 10px;
    }

    table {
        width: 100%;
        border-collapse: separate;
        border-spacing: 0 15px;
    }

    th {
        padding: 20px;
        font-size: 10px;
        text-transform: uppercase;
        letter-spacing: 2px;
        color: var(--primary);
        text-align: center;
        border-bottom: 1px solid rgba(0, 240, 255, 0.1);
    }

    td {
        padding: 20px;
        background: rgba(255, 255, 255, 0.02);
        text-align: center;
        border-top: 1px solid var(--border);
        border-bottom: 1px solid var(--border);
        transition: var(--transition);
        font-size: 13px;
    }

    td:first-child { border-left: 1px solid var(--border); border-radius: 20px 0 0 20px; }
    td:last-child { border-right: 1px solid var(--border); border-radius: 0 20px 20px 0; }

    tr:hover td {
        background: rgba(0, 240, 255, 0.05);
        color: #fff;
        transform: translateY(-3px);
        box-shadow: 0 10px 30px rgba(0, 0, 0, 0.5);
    }

    .tag {
        padding: 5px 12px;
        border-radius: 10px;
        font-size: 11px;
        font-weight: 700;
        background: rgba(255, 255, 255, 0.05);
        border: 1px solid rgba(255, 255, 255, 0.1);
    }
    .tag-size { color: var(--primary); border-color: var(--primary); }
    .tag-color { color: #ff79c6; border-color: #ff79c6; }

    .btn-action {
        width: 38px; height: 38px;
        border-radius: 10px;
        border: none;
        color: white;
        cursor: pointer;
        transition: var(--transition);
        display: flex; align-items: center; justify-content: center;
    }
    .btn-action:hover {
        transform: scale(1.2) rotate(5deg);
        box-shadow: 0 0 15px rgba(0, 240, 255, 0.4);
    }

    #notify {
        position: fixed; top: 30px; right: -400px;
        padding: 20px 35px;
        background: var(--glass);
        backdrop-filter: blur(20px);
        border-radius: 20px;
        border-left: 5px solid var(--primary);
        box-shadow: -10px 10px 30px rgba(0,0,0,0.5);
        transition: var(--transition);
        z-index: 9999;
        display: flex; align-items: center; gap: 15px;
    }
    #notify.active { right: 30px; }
</style>

<div id="notify">
    <i class="fas fa-satellite-dish" style="color: var(--primary);"></i>
    <span id="notify-msg"></span>
</div>

<div class="glass-card">
    <h2><i class="fas fa-project-diagram"></i> GIỎ HÀNG HỆ THỐNG</h2>

    <div class="table-container">
        <table>
            <thead>
                <tr>
                    <th>Khách hàng</th>
                    <th>Sản phẩm</th>
                    <th>Ngày thêm</th>
                    <th>Size</th>
                    <th>Màu</th>
                    <th>S.Lượng</th>
                    <th>Hành động</th>
                </tr>
            </thead>
            <tbody>
                <%
                    Connection conn = null;
                    try {
                        conn = DBConnection.getConnection();
                        String sql = "SELECT g.id, g.khachhang_id, t.username, s.tensp, sz.ten_size, m.ten_mau, g.soluong, g.created_at " +
                                     "FROM giohang g " +
                                     "JOIN taikhoan_khach t ON g.khachhang_id = t.id " +
                                     "JOIN sanpham s ON g.sanpham_id = s.id " +
                                     "JOIN size sz ON g.size_id = sz.id " +
                                     "JOIN mau m ON g.mau_id = m.id " +
                                     "ORDER BY g.created_at DESC";
                        
                        PreparedStatement ps = conn.prepareStatement(sql);
                        ResultSet rs = ps.executeQuery();
                        
                        boolean hasData = false;
                        while(rs.next()){
                            hasData = true;
                            Timestamp ts = rs.getTimestamp("created_at");
                            String ngayThem = "Vừa xong";
                            if(ts != null) {
                                java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("dd/MM/yyyy");
                                ngayThem = sdf.format(ts);
                            }
                %>
                <tr>
                    <td><b style="color: var(--primary);"><%= rs.getString("username") %></b></td>
                    <td style="font-weight: 500;"><%= rs.getString("tensp") %></td>
                    <td><span class="tag" style="color: #888;"><%= ngayThem %></span></td>
                    <td><span class="tag tag-size"><%= rs.getString("ten_size") %></span></td>
                    <td><span class="tag tag-color"><%= rs.getString("ten_mau") %></span></td>
                    <td><b style="font-size: 15px;"><%= rs.getInt("soluong") %></b></td>
                    <td style="display: flex; gap: 8px; justify-content: center;">
                        <button class="btn-action" 
                                style="background: linear-gradient(135deg, #00f0ff, #7000ff);"
                                onclick="sendReminder(<%= rs.getInt("khachhang_id") %>, '<%= rs.getString("tensp") %>')">
                            <i class="fas fa-comment-dots"></i>
                        </button>
                        
                        <button class="btn-action" 
                                style="background: linear-gradient(135deg, #ff416c, #ff4b2b);"
                                onclick="deleteCartItem(<%= rs.getInt("id") %>, this)">
                            <i class="fas fa-trash-alt"></i>
                        </button>
                    </td>
                </tr>
                <% 
                        }
                        if(!hasData) {
                            out.print("<tr><td colspan='7' style='padding: 50px; opacity: 0.5; text-align:center;'>Chưa có khách nào thêm hàng vào giỏ ní ơi...</td></tr>");
                        }
                    } catch(Exception e) {
                        out.print("<tr><td colspan='7' style='color: #ff4b2b; padding: 20px;'>Lỗi hệ thống: " + e.getMessage() + "</td></tr>");
                    } finally {
                        if(conn != null) conn.close();
                    }
                %>
            </tbody>
        </table>
    </div>
</div>

<script>
    function sendReminder(customerId, productName) {
        if(!confirm("Gửi nhắc nhở khách chốt đơn món [" + productName + "]?")) return;

        const params = new URLSearchParams();
        params.append('customerId', customerId);
        params.append('content', "Ní ơi! Món [" + productName + "] vẫn đang đợi ní trong giỏ hàng đó. Chốt đơn ngay kẻo hết nhé! 🔥");

        fetch('../NotifyServlet', { 
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        })
        .then(res => res.json())
        .then(data => {
            if(data.status === "success") {
                showNotify("Đã gửi 'tín hiệu' nhắc nhở thành công!");
            } else {
                alert("Lỗi: " + data.message);
            }
        })
        .catch(err => console.error("Lỗi gửi thông báo:", err));
    }

    function deleteCartItem(id, btn) {
        if(!confirm("Xóa món này khỏi hệ thống?")) return;
        
        // Ní nhớ tạo DeleteCartServlet nhận tham số 'id' nhé
        fetch('../DeleteCartServlet?id=' + id, { method: 'POST' })
        .then(res => {
            showNotify("Đã dọn dẹp món hàng!");
            const row = btn.closest('tr');
            row.style.opacity = '0';
            row.style.transform = 'translateX(20px)';
            setTimeout(() => row.remove(), 400);
        })
        .catch(err => console.error("Lỗi xóa:", err));
    }

    function showNotify(msg) {
        const toast = document.getElementById('notify');
        document.getElementById('notify-msg').innerText = msg;
        toast.classList.add('active');
        setTimeout(() => toast.classList.remove('active'), 3500);
    }
</script>