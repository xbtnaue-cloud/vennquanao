<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, util.DBConnection, java.util.*" %>

<%
    // 1. LẤY TỪ KHÓA TÌM KIẾM
    String query = request.getParameter("query");
    
    // 2. KẾT NỐI DATABASE VÀ TRUY VẤN
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    int count = 0;
    
    // Tạo danh sách để chứa dữ liệu tạm thời để đếm và lặp
    List<Map<String, Object>> results = new ArrayList<>();

    try {
        conn = DBConnection.getConnection();
        // Tìm kiếm theo tên sản phẩm (không phân biệt hoa thường trong SQL)
        String sql = "SELECT * FROM sanpham WHERE tensp LIKE ?";
        ps = conn.prepareStatement(sql);
        ps.setString(1, "%" + (query != null ? query.trim() : "") + "%");
        rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> p = new HashMap<>();
            p.put("id", rs.getInt("id"));
            p.put("name", rs.getString("tensp"));
            p.put("price", rs.getDouble("gia"));
            p.put("img", rs.getString("hinhanh"));
            p.put("desc", rs.getString("mota"));
            results.add(p);
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (conn != null) conn.close();
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Kết quả tìm kiếm | VennShop</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    <style>
        /* GIỮ NGUYÊN CSS GỐC CỦA BẠN */
        body { 
            background: #061f25; 
            background-image: 
                radial-gradient(at 0% 0%, rgba(0, 240, 255, 0.15) 0, transparent 50%), 
                radial-gradient(at 100% 100%, rgba(255, 0, 127, 0.1) 0, transparent 50%);
            color: white; font-family: 'Segoe UI', sans-serif; margin: 0;
            min-height: 100vh; padding-top: 140px;
        }
        .container { max-width: 1200px; margin: 0 auto; padding: 0 40px; }
        .search-header { margin-bottom: 50px; border-left: 5px solid #00f0ff; padding-left: 25px; }
        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 40px; }
        .glass-card { 
    background: rgba(255, 255, 255, 0.03); /* Nền kính cực mỏng */
    backdrop-filter: blur(20px) saturate(180%); /* Hiệu ứng mờ đục sang trọng */
    -webkit-backdrop-filter: blur(20px) saturate(180%);
    border-radius: 45px; /* Bo góc tròn trịa kiểu lỏng */
    padding: 30px 20px; 
    border: 1px solid rgba(255, 255, 255, 0.1); /* Viền kính mảnh */
    text-align: center; 
    transition: all 0.5s cubic-bezier(0.23, 1, 0.32, 1); /* Chuyển động mượt */
    position: relative;
    overflow: hidden;
}
       .glass-card:hover { 
    transform: translateY(-15px) scale(1.02); /* Nhấc card lên */
    background: rgba(255, 255, 255, 0.07);
    border-color: #00f0ff; /* Đổi màu viền sang xanh Neon */
    box-shadow: 
        0 25px 50px rgba(0, 0, 0, 0.5), 
        0 0 20px rgba(0, 240, 255, 0.2); /* Đổ bóng kép */
}
       .card-img-wrapper { 
    width: 90%; 
    margin: 0 auto 20px; 
    border-radius: 30px; /* Bo góc ảnh đồng bộ với card */
    overflow: hidden;
    background: rgba(0, 0, 0, 0.2);
    border: 1px solid rgba(255, 255, 255, 0.05);
}
        .card-img-wrapper img { 
    width: 100%; 
    aspect-ratio: 1/1; 
    object-fit: cover; 
    transition: transform 0.8s ease;
}
glass-card:hover .card-img-wrapper img {
    transform: scale(1.1); /* Ảnh zoom nhẹ khi hover */
}

/* CHỮ VÀ GIÁ TIỀN */
.glass-card h3 {
    font-size: 1.1rem;
    font-weight: 600;
    margin: 10px 0;
    color: rgba(255, 255, 255, 0.9);
}
        .neon-text { 
    color: #00f0ff; 
    text-shadow: 0 0 15px rgba(0, 240, 255, 0.6); 
    font-weight: 800; 
    font-size: 1.8rem; 
    display: block; 
    margin-bottom: 20px;
}
       .btn-glass {
    background: transparent; 
    border: 2px solid #00f0ff; 
    color: #00f0ff;
    padding: 12px 0; 
    border-radius: 50px; /* Nút bo tròn hoàn toàn */
    cursor: pointer;
    width: 85%; 
    font-weight: 800; 
    letter-spacing: 1px;
    transition: 0.3s;
}
       .btn-glass:hover { 
    background: #00f0ff; 
    color: #061f25; 
    box-shadow: 0 0 20px #00f0ff; 
}

/* Khung ngoài Liquid Glass cho phần không tìm thấy */
/* Khung Liquid Glass thu nhỏ gọn gàng */
.no-results-box {
    background: rgba(255, 255, 255, 0.03);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 40px; 
    padding: 50px 30px; /* Thu nhỏ padding */
    text-align: center;
    max-width: 500px; /* Thu hẹp chiều ngang */
    margin: 60px auto; 
    box-shadow: 0 20px 40px rgba(0, 0, 0, 0.4);
    position: relative;
    animation: fadeIn 0.8s ease;
}

/* Hiệu ứng nhịp thở cho icon con ma */
@keyframes ghostPulse {
    0% { transform: scale(1); opacity: 0.2; }
    50% { transform: scale(1.1); opacity: 0.4; filter: blur(0px); }
    100% { transform: scale(1); opacity: 0.2; }
}

.pulse-ghost {
    animation: ghostPulse 3s infinite ease-in-out;
}

@keyframes fadeIn {
    from { opacity: 0; transform: translateY(20px); }
    to { opacity: 1; transform: translateY(0); }
}
    </style>
</head>
<body>
    <jsp:include page="header.jsp"/>

    <div class="container">
        <header class="search-header">
            <h2 style="font-size: 2rem; margin: 0;">Kết quả cho: <span style="color:#00f0ff">"<%= (query != null) ? query : "" %>"</span></h2>
            <p style="opacity: 0.6;">Đã tìm thấy <%= results.size() %> sản phẩm</p>
        </header>

        <div class="grid">
        <% if (results.isEmpty()) { %>
    <div style="grid-column: 1/-1;">
        <div class="no-results-box">
            <div style="position: relative; display: inline-block; margin-bottom: 25px;">
                <i class="fas fa-ghost pulse-ghost" style="font-size: 80px; color: #00f0ff;"></i>
                <i class="fas fa-search" style="position: absolute; bottom: -5px; right: -5px; font-size: 30px; color: #ff007f; text-shadow: 0 0 10px #ff007f;"></i>
            </div>
            
            <h2 style="color: #fff; font-size: 1.6rem; margin-bottom: 10px; font-weight: 800;">
                Rất tiếc, không tìm thấy!
            </h2>
            
            <p style="color: rgba(255,255,255,0.4); font-size: 1rem; margin-bottom: 30px; line-height: 1.5;">
                Từ khóa <span style="color: #00f0ff;">"<%= query %>"</span> hiện chưa có.<br>
                Bạn thử tìm tên khác xem sao?
            </p>
            
            <a href="index.jsp" class="btn-glass" style="display: inline-block; width: auto; padding: 12px 30px; text-decoration: none; font-size: 0.9rem;">
                QUAY LẠI TRANG CHỦ
            </a>
        </div>
    </div>
<% } else { 
            for (Map<String, Object> p : results) { %>
                <div class="glass-card">
                    <div class="card-img-wrapper">
                        <img src="img/<%= p.get("img") %>">
                    </div>
                    <h3><%= p.get("name") %></h3>
                    <%-- Định dạng giá tiền Việt Nam --%>
                    <p class="neon-text">
                        <%= String.format("%,.0f", (Double)p.get("price")) %>đ
                    </p>
                    <%-- Gọi openModal với ID thật từ Database --%>
                    <button class="btn-glass" onclick="openModal('detail', <%= p.get("id") %>)">
                        CHI TIẾT
                    </button>
                </div>
            <% } 
        } %>
        </div>
    </div>

    <%-- MODAL POPUP --%>
    <div class="glass-overlay" id="productPopup">
    <div class="glass-popup-container">
        <button class="close-popup" onclick="closePopup()">&times;</button>
        
        <div class="popup-inner-scroll">
            <div class="popup-content-layout">
                <div class="product-visual">
                    <img id="modal-img" src="" alt="Product Image">
                </div>

                <div class="product-details">
                    <h2 id="modal-title">Tên Sản Phẩm</h2>
                    <p class="price-tag" id="modal-price">0 VNĐ</p>
                    
                    <div class="detail-section">
                        <label>Mô tả sản phẩm:</label>
                        <p id="modal-desc">Thông tin chi tiết về sản phẩm sẽ hiển thị tại đây...</p>
                    </div>

                    <div class="selection-grid">
                        <div class="select-box">
    <label>Chọn Màu:</label>
    <select id="modal-color">
        </select>
</div>
<div class="select-box">
    <label>Chọn Size:</label>
    <select id="modal-size">
        </select>
</div>
                        <div class="select-box">
                            <label>Số lượng:</label>
                            <input type="number" id="modal-qty" value="1" min="1">
                        </div>
                    </div>

                    <div id="modal-action-footer"></div>
                </div>
            </div>
        </div>
    </div>
</div>

    <script src="script.js"></script>
    <script>
        // Đồng bộ login
        const IS_LOGGED_IN = <%= (session.getAttribute("customerName") != null) %>;
    </script>
</body>
</html>