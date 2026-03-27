<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*, util.DBConnection, java.math.BigDecimal" %>
<% 
    request.setCharacterEncoding("UTF-8"); 
    response.setCharacterEncoding("UTF-8"); 
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Theo dõi đơn hàng | VENNSHOP</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #00f0ff;
            --bg-dark: #061115;
            --glass: rgba(20, 30, 35, 0.9);
            --border: rgba(255, 255, 255, 0.08);
            --transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }
        html { scrollbar-width: none; scroll-behavior: smooth; }
        html::-webkit-scrollbar { display: none; }

        body {
            background: var(--bg-dark);
            font-family: 'Segoe UI', Tahoma, sans-serif;
            color: white;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: flex-start;
            padding: 100px 0; 
            background-image: radial-gradient(circle at 50% 50%, #0a1f25 0%, #061115 100%);
        }

        .master-glass {
            position: relative;
            max-width: 900px; width: 95%; padding: 50px;
            background: var(--glass);
            backdrop-filter: blur(40px);
            border-radius: 40px; border: 1px solid var(--border);
            box-shadow: 0 40px 100px rgba(0, 0, 0, 0.8);
            animation: fadeInDown 0.8s ease;
        }

        @keyframes fadeInDown {
            from { opacity: 0; transform: translateY(-30px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .btn-back {
            position: absolute; top: 35px; left: 35px; width: 45px; height: 45px;
            background: rgba(255, 255, 255, 0.05); border: 1px solid var(--border);
            border-radius: 50%; display: flex; align-items: center; justify-content: center;
            color: #fff; text-decoration: none; transition: var(--transition);
        }
        .btn-back:hover { background: var(--primary); color: #000; transform: scale(1.1); }

        .header-center { text-align: center; margin-bottom: 60px; }
        .header-center h1 { font-size: 32px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; }
        .header-center p { color: var(--primary); font-size: 12px; font-weight: 700; letter-spacing: 3px; margin-top: 10px; }

        .order-card {
            background: rgba(255, 255, 255, 0.03); border: 1px solid var(--border);
            border-radius: 30px; padding: 30px; margin-bottom: 40px; transition: var(--transition);
        }
        .order-card:hover { 
            background: rgba(255, 255, 255, 0.06); border-color: var(--primary);
            transform: scale(1.01); box-shadow: 0 20px 40px rgba(0,0,0,0.5);
        }

        .order-header {
            display: flex; justify-content: space-between; align-items: center;
            border-bottom: 1px solid var(--border); padding-bottom: 15px; margin-bottom: 20px;
        }
        .order-time { font-size: 14px; color: #888; display: flex; align-items: center; gap: 8px; }
        
        .status-pill {
            background: rgba(0, 240, 255, 0.1); color: var(--primary);
            padding: 6px 18px; border-radius: 20px; font-size: 11px;
            font-weight: 800; border: 1px solid var(--primary); text-transform: uppercase;
        }

        .product-row {
            display: flex; gap: 20px; align-items: center;
            background: rgba(0,0,0,0.2); padding: 15px;
            border-radius: 20px; margin-bottom: 12px;
        }

        .img-box { width: 80px; height: 80px; border-radius: 12px; overflow: hidden; border: 1px solid var(--border); }
        .img-box img { width: 100%; height: 100%; object-fit: cover; }

        .product-name { font-size: 17px; font-weight: 700; color: #fff; }
        .product-meta { display: flex; gap: 10px; margin-top: 8px; }
        
        .tag {
            padding: 2px 8px; border-radius: 6px; font-size: 10px; font-weight: 700;
            background: rgba(255, 255, 255, 0.05); border: 1px solid rgba(255, 255, 255, 0.1);
            text-transform: uppercase;
        }
        .tag-size { color: var(--primary); border-color: var(--primary); }
        .tag-color { color: #ff79c6; border-color: #ff79c6; }

        .order-footer {
            display: flex; justify-content: space-between; align-items: center;
            margin-top: 25px; padding-top: 20px; border-top: 1px dashed var(--border);
        }

        .btn-cancel {
            background: rgba(255, 59, 48, 0.1); color: #ff3b30; border: 1px solid rgba(255, 59, 48, 0.3);
            padding: 10px 20px; border-radius: 12px; font-size: 11px; font-weight: 800;
            cursor: pointer; transition: var(--transition); text-transform: uppercase;
        }
        .btn-cancel:hover { background: #ff3b30; color: #fff; transform: scale(1.05); }

        .total-price b { font-size: 24px; color: var(--primary); font-weight: 900; }
        .total-price span { font-size: 12px; color: #666; display: block; text-align: right; }

        /* --- POPUP & ALERT GLASS --- */
        .glass-overlay {
            position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(0, 0, 0, 0.85); backdrop-filter: blur(15px);
            display: none; justify-content: center; align-items: center; z-index: 9999;
        }
        .cancel-modal { max-width: 480px; padding: 40px; animation: modalIn 0.4s ease; text-align: center; }
        @keyframes modalIn { from { opacity: 0; transform: scale(0.9); } to { opacity: 1; transform: scale(1); } }

        .reason-item {
            display: flex; align-items: center; gap: 15px; padding: 15px;
            background: rgba(255, 255, 255, 0.02); border: 1px solid var(--border);
            border-radius: 15px; margin-bottom: 12px; cursor: pointer; transition: 0.3s;
        }
        .reason-item:hover { background: rgba(0, 240, 255, 0.05); border-color: var(--primary); transform: translateX(5px); }
        .reason-item input { accent-color: var(--primary); width: 18px; height: 18px; }

        /* Khung nhập lý do khác */
        .other-reason-input {
            width: 100%; background: rgba(0, 0, 0, 0.3); border: 1px solid var(--border);
            border-radius: 12px; padding: 15px; color: white; margin-bottom: 20px;
            display: none; font-family: inherit; resize: none; outline: none;
        }
        .other-reason-input:focus { border-color: var(--primary); }

        .btn-checkout {
            width: 100%; padding: 15px; background: var(--primary); color: #000;
            border: none; border-radius: 12px; font-weight: 800; cursor: pointer; transition: 0.3s;
        }

        /* --- EMPTY STATE STYLE --- */
        .empty-container {
            text-align: center; padding: 80px 20px; display: flex;
            flex-direction: column; align-items: center; gap: 20px;
        }
        .ghost-box { position: relative; font-size: 80px; color: rgba(0, 240, 255, 0.1); margin-bottom: 30px; animation: float 3s ease-in-out infinite; }
        .glow-ring { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); width: 120px; height: 120px; border: 2px solid rgba(0, 240, 255, 0.05); border-radius: 50%; animation: ripple 2s linear infinite; }
        @keyframes float { 0%, 100% { transform: translateY(0); } 50% { transform: translateY(-20px); } }
        @keyframes ripple { 0% { width: 80px; height: 80px; opacity: 1; } 100% { width: 200px; height: 200px; opacity: 0; } }

        @keyframes dropIn {
            0% { opacity: 0; transform: translateY(-100px) scale(0.8); }
            60% { opacity: 1; transform: translateY(10px) scale(1.05); }
            80% { transform: translateY(-5px) scale(0.98); }
            100% { opacity: 1; transform: translateY(0) scale(1); }
        }

        .btn-shop-now {
            display: flex; align-items: center; gap: 12px; padding: 15px 35px;
            background: linear-gradient(45deg, var(--primary), #7000ff);
            color: #000; text-decoration: none; border-radius: 50px;
            font-weight: 900; font-size: 13px; letter-spacing: 2px;
            transition: 0.3s; box-shadow: 0 10px 30px rgba(0, 240, 255, 0.3);
            animation: dropIn 1.2s cubic-bezier(0.175, 0.885, 0.32, 1.275) forwards;
            opacity: 0;
        }
        .btn-shop-now:hover { transform: translateY(-5px) scale(1.05) !important; box-shadow: 0 15px 40px rgba(0, 240, 255, 0.6); filter: brightness(1.2); }
        .btn-shop-now i { animation: arrowRight 1.5s infinite; }
        @keyframes arrowRight { 0%, 100% { transform: translateX(0); } 50% { transform: translateX(5px); } }
    </style>
</head>
<body>

<div class="master-glass">
    <a href="index.jsp" class="btn-back"><i class="fas fa-chevron-left"></i></a>
    <div class="header-center">
        <h1>Đơn hàng của tôi</h1>
        <p>THEO DÕI TRẠNG THÁI KIỆN HÀNG</p>
    </div>

    <div class="orders-list">
    <%
        Integer customerID = (Integer) session.getAttribute("customerID");
        if (customerID == null) { response.sendRedirect("login.jsp"); return; }

        boolean hasOrders = false; 
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT * FROM donhang WHERE khachhang_id = ? AND trangthai IN ('choduyet', 'dangiao') ORDER BY ngaydat DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, customerID);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                hasOrders = true; 
                int orderId = rs.getInt("id");
                String status = rs.getString("trangthai");
    %>
        <div class="order-card">
            <div class="order-header">
                <div class="order-time"><i class="fas fa-shopping-bag"></i> Ngày đặt: <%= new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(rs.getTimestamp("ngaydat")) %></div>
                <span class="status-pill"><%= status.equals("choduyet") ? "Đang chờ duyệt" : "Đang giao hàng" %></span>
            </div>

            <%
                String sqlDetail = "SELECT ct.*, sp.tensp, sp.hinhanh, sz.ten_size, m.ten_mau FROM chitietdonhang ct JOIN sanpham sp ON ct.sanpham_id = sp.id LEFT JOIN size sz ON ct.size_id = sz.id LEFT JOIN mau m ON ct.mau_id = m.id WHERE ct.donhang_id = ?";
                PreparedStatement psDetail = conn.prepareStatement(sqlDetail);
                psDetail.setInt(1, orderId);
                ResultSet rsDetail = psDetail.executeQuery();
                while (rsDetail.next()) {
            %>
                <div class="product-row">
                    <div class="img-box"><img src="images/<%= rsDetail.getString("hinhanh") %>" onerror="this.src='https://placehold.co/100x100?text=VENN'"></div>
                    <div class="product-info">
                        <div class="product-name"><%= rsDetail.getString("tensp") %></div>
                        <div class="product-meta">
                            <span class="tag tag-size"><%= rsDetail.getString("ten_size") != null ? rsDetail.getString("ten_size") : "M" %></span>
                            <span class="tag tag-color"><%= rsDetail.getString("ten_mau") != null ? rsDetail.getString("ten_mau") : "Mặc định" %></span>
                            <span class="tag">SL: x<%= rsDetail.getInt("soluong") %></span>
                        </div>
                    </div>
                    <div style="font-weight: 800; font-size: 18px; color: var(--primary);"><%= String.format("%,.0f", rsDetail.getBigDecimal("gia")) %>₫</div>
                </div>
            <% } %>

            <div class="order-footer">
                <div>
                    <% if(status.equals("choduyet")) { %>
                        <button class="btn-cancel" onclick="openCancelPopup(<%= orderId %>)">Hủy đơn</button>
                    <% } else { %>
                        <span style="color: #444; font-size: 11px; font-weight: 700;"><i class="fas fa-lock"></i> ĐƠN ĐÃ ĐƯỢC GỬI ĐI</span>
                    <% } %>
                </div>
                <div class="total-price"><span>Tổng thanh toán</span><b><%= String.format("%,.0f", rs.getBigDecimal("tongtien")) %>₫</b></div>
            </div>
        </div>
    <% 
            } 
            if (!hasOrders) {
    %>
        <div class="empty-container">
            <div class="ghost-box"><i class="fas fa-box-open"></i><div class="glow-ring"></div></div>
            <h2>Hộp quà đang trống ní ơi!</h2>
            <p>Có vẻ như ní chưa chọn được món đồ "cháy" nào cho mình rồi.</p>
            <a href="index.jsp" class="btn-shop-now"><span>MUA SẮM NGAY</span> <i class="fas fa-arrow-right"></i></a>
        </div>
    <%
            }
        } catch (Exception e) { e.printStackTrace(); } 
    %>
    </div>
</div>

<div id="cancel-popup" class="glass-overlay">
    <div class="master-glass cancel-modal">
        <h2 style="font-size: 20px; color: var(--primary); margin-bottom: 30px;">Lý do hủy đơn?</h2>
        <input type="hidden" id="cancel-order-id">
        <div class="reason-stream" style="text-align: left;">
            <label class="reason-item"><input type="radio" name="reason" value="Đổi ý, không muốn mua nữa" checked onclick="toggleOtherReason(false)"><span>Đổi ý, không muốn mua nữa</span></label>
            <label class="reason-item"><input type="radio" name="reason" value="Tìm thấy chỗ khác rẻ hơn" onclick="toggleOtherReason(false)"><span>Tìm thấy chỗ khác rẻ hơn</span></label>
            <label class="reason-item"><input type="radio" name="reason" value="Đặt nhầm sản phẩm/size" onclick="toggleOtherReason(false)"><span>Đặt nhầm sản phẩm/size</span></label>
            <label class="reason-item"><input type="radio" name="reason" value="Khác" onclick="toggleOtherReason(true)"><span>Lý do khác...</span></label>
            
            <textarea id="other-reason-text" class="other-reason-input" placeholder="Ní nhập lý do cụ thể ở đây nhé..."></textarea>
        </div>
        <div style="display: flex; gap: 15px; margin-top: 20px;">
            <button onclick="closeCancelPopup()" class="btn-cancel" style="background: rgba(255,255,255,0.05); color: #fff; flex: 1;">ĐÓNG</button>
            <button onclick="confirmCancel()" id="btn-confirm-cancel" class="btn-checkout" style="flex: 2;">XÁC NHẬN HỦY</button>
        </div>
    </div>
</div>

<div id="success-alert" class="glass-overlay">
    <div class="master-glass cancel-modal" style="max-width: 400px; border-color: var(--primary);">
        <i class="fas fa-check-circle" style="font-size: 60px; color: var(--primary); margin-bottom: 20px;"></i>
        <h2 style="font-size: 22px;">THÀNH CÔNG!</h2>
        <p style="color: #888; margin: 15px 0;">Đơn hàng của ní đã được hủy thành công.</p>
        <button onclick="location.reload()" class="btn-checkout">XÁC NHẬN</button>
    </div>
</div>

<script>
function toggleOtherReason(show) {
    const input = document.getElementById("other-reason-text");
    input.style.display = show ? "block" : "none";
    if(show) input.focus();
}

function openCancelPopup(id) {
    document.getElementById("cancel-order-id").value = id;
    document.getElementById("cancel-popup").style.display = "flex";
}

function closeCancelPopup() { 
    document.getElementById("cancel-popup").style.display = "none";
    toggleOtherReason(false);
}

function confirmCancel() {
    const id = document.getElementById("cancel-order-id").value;
    let reason = document.querySelector('input[name="reason"]:checked').value;
    
    if(reason === "Khác") {
        const otherDetail = document.getElementById("other-reason-text").value.trim();
        if(!otherDetail) {
            alert("Ní vui lòng nhập lý do cụ thể nhé!");
            return;
        }
        reason = "Khác: " + otherDetail;
    }
    
    const btn = document.getElementById("btn-confirm-cancel");
    btn.innerText = "ĐANG XỬ LÝ..."; btn.disabled = true;
    
    const params = new URLSearchParams();
    params.append('id', id);
    params.append('reason', reason);
    
    fetch('CancelOrderServlet', { 
        method: 'POST', 
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, 
        body: params.toString() 
    })
    .then(res => res.json()).then(data => {
        if(data.status === "success") {
            document.getElementById("cancel-popup").style.display = "none";
            document.getElementById("success-alert").style.display = "flex";
        } else {
            alert("Lỗi: " + data.message);
            btn.innerText = "XÁC NHẬN HỦY"; btn.disabled = false;
        }
    }).catch(err => { 
        console.error(err); 
        btn.innerText = "XÁC NHẬN HỦY"; btn.disabled = false; 
    });
}
</script>
</body>
</html>