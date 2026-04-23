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
        .search-header {
    margin-bottom: 60px;
    padding: 30px;
    background: rgba(255, 255, 255, 0.02);
    border-radius: 30px;
    border: 1px solid rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(10px);
    position: relative;
    overflow: hidden;
    animation: slideInDown 0.8s cubic-bezier(0.23, 1, 0.32, 1);
}


@keyframes slideInDown {
    from { opacity: 0; transform: translateY(-30px); }
    to { opacity: 1; transform: translateY(0); }
}
/* Chữ "Kết quả cho" kiểu Gradient */
.search-title {
    font-size: 2.5rem !important;
    font-weight: 800 !important;
    background: linear-gradient(90deg, #fff, #00f0ff);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    margin-bottom: 10px !important;
}

.search-count-badge {
    display: inline-block;
    padding: 5px 15px;
    background: rgba(0, 240, 255, 0.1);
    border: 1px solid #00f0ff;
    color: #00f0ff;
    border-radius: 20px;
    font-size: 0.9rem;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 1px;
}
        .grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 25px; }
        .glass-card { 
    background: rgba(255, 255, 255, 0.03); 
    backdrop-filter: blur(20px) saturate(180%);
    -webkit-backdrop-filter: blur(20px) saturate(180%);
    border: 1px solid rgba(255, 255, 255, 0.1); 
    padding: 20px 15px 25px 15px;
    text-align: center; 
    transition: all 0.5s cubic-bezier(0.23, 1, 0.32, 1);
    position: relative;
    overflow: hidden; /* Lưu ý: Nếu muốn khung ảnh phóng to tràn viền thì bỏ dòng này */
    border-radius: 20px;

    /* CẤU HÌNH ĐỂ NÚT LUÔN THẲNG HÀNG */
    display: flex;
    flex-direction: column;
    min-height: 450px; /* Bạn có thể tăng giảm số này để card cao/thấp tùy ý */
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
    width: 100%; /* Đảm bảo container chiếm hết chiều rộng của card */
    max-width: none; /* Loại bỏ giới hạn max-width nếu có */
    margin: 0 auto 20px; 
    border-radius: 30px; /* Bo góc ảnh đồng bộ với card */
    overflow: hidden;
    background: rgba(0, 0, 0, 0.2);
    border: 1px solid rgba(255, 255, 255, 0.05);
    border-radius: 15px;
    transition: transform 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275), box-shadow 0.3s ease;
    z-index: 1;
}
        .card-img-wrapper img { 
    width: 100%; 
    aspect-ratio: 1/1; 
    object-fit: cover; 
    transition: transform 0.8s ease;
    border-radius: 15px;
}
glass-card:hover .card-img-wrapper img {
    transform: scale(1.1); /* Ảnh zoom nhẹ khi hover */
}
.glass-card:hover .card-img-wrapper {
    transform: scale(1.08); /* Phóng to cả khung lên 8% */
    box-shadow: 0 10px 25px rgba(0, 0, 0, 0.4); /* Thêm bóng đổ cho khung nổi hẳn lên */
    z-index: 10; /* Đảm bảo khung nổi lên trên các thành phần khác nếu cần */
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
    background: rgba(0, 240, 255, 0.05); 
    border: 1.5px solid #00f0ff; 
    color: #00f0ff;
    padding: 12px 0; 
    border-radius: 12px; 
    cursor: pointer;
    width: 100%; 
    font-weight: 700; 
    font-size: 0.85rem;
    letter-spacing: 1.5px;
    text-transform: uppercase;
    transition: all 0.3s ease;
    position: relative;
    overflow: hidden;
    box-shadow: 0 4px 15px rgba(0, 0, 0, 0.2);

    /* ĐẨY NÚT XUỐNG DƯỚI CÙNG */
    margin-top: auto; 
}
.glass-card h3 {
    min-height: 3em; /* Giữ chỗ cho tiêu đề tối đa 2 dòng */
    margin: 10px 0;
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
}

/* Hiệu ứng khi di chuột vào nút */
.btn-glass:hover { 
    background: #00f0ff; 
    color: #061f25; 
    box-shadow: 0 0 20px rgba(0, 240, 255, 0.6); 
    transform: translateY(-2px); /* Nút nảy nhẹ lên */
}

/* Hiệu ứng click (nhấn xuống) */
.btn-glass:active {
    transform: translateY(0);
}
/* Container chứa 2 nút */
.product-buttons {
    display: grid;
    grid-template-columns: 1fr 1fr; /* Chia đôi 50/50 */
    gap: 10px;
    margin-top: auto; /* Đẩy xuống đáy card */
    padding-top: 15px;
}

/* Tùy chỉnh chung cho nút trong card */
.btn-action {
    padding: 10px 5px;
    border-radius: 12px;
    font-size: 11px; /* Chữ nhỏ lại xíu để vừa khung 2 nút */
    font-weight: 800;
    text-transform: uppercase;
    cursor: pointer;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 5px;
    border: none;
}

/* Nút Thêm Giỏ - Kiểu viền Cyan */
.btn-cart-search {
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(0, 240, 255, 0.4);
    color: #00f0ff;
}

.btn-cart-search:hover {
    background: rgba(0, 240, 255, 0.15);
    transform: translateY(-3px);
    box-shadow: 0 5px 15px rgba(0, 240, 255, 0.2);
}

/* Nút Mua Ngay - Kiểu Cyan đậm */
.btn-buy-search {
    background: #00f0ff;
    color: #000;
}

.btn-buy-search:hover {
    background: #5effff;
    transform: translateY(-3px) scale(1.03);
    box-shadow: 0 8px 25px rgba(0, 240, 255, 0.5);
}

/* Khung ngoài Liquid Glass cho phần không tìm thấy */
/* KHUNG THÔNG BÁO KHÔNG TÌM THẤY */
.no-results-box {
    text-align: center;
    padding: 60px 20px;
    margin: -80px auto 40px auto; /* Số âm sẽ kéo cái khung lên cao hơn nữa */
    max-width: 600px;
    /* Hiệu ứng kính lỏng nhẹ nhàng, không dùng khung quá dày */
    background: radial-gradient(circle at center, rgba(0, 240, 255, 0.05) 0%, transparent 70%);
    border-radius: 30px;
    animation: fadeIn 1s ease-out;
}

/* Hiệu ứng cho icon con ma */
.no-results-box i.fa-ghost {
    font-size: 100px;
    color: #00f0ff;
    filter: drop-shadow(0 0 20px rgba(0, 240, 255, 0.5));
    margin-bottom: 20px;
    display: block;
}

/* Chữ tiêu đề Gradient */
.no-results-box h2 {
    font-size: 2.2rem;
    font-weight: 800;
    background: linear-gradient(90deg, #fff, #ff007f);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    margin-bottom: 15px;
}

/* Chữ mô tả */
.no-results-box p {
    color: rgba(255, 255, 255, 0.6);
    font-size: 1.1rem;
    line-height: 1.6;
    margin-bottom: 30px;
}


    </style>
</head>
<body>
    <jsp:include page="header.jsp"/>

    <div class="container">
        <header class="search-header">
    <h2 class="search-title">
        Kết quả cho: <span style="color:#00f0ff; text-shadow: 0 0 20px rgba(0,240,255,0.5);">"<%= (query != null) ? query : "" %>"</span>
    </h2>
    <div class="search-count-badge">
        <i class="fas fa-box-open"></i> Tìm thấy <%= results.size() %> sản phẩm
    </div>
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
        <div class="card-img-wrapper" onclick="openModal('detail', <%= p.get("id") %>)" style="cursor: pointer;">
          <img src="/Vennshop/images/<%= p.get("img") %>">
        </div>
        <h3><%= p.get("name") %></h3>
        <p class="neon-text">
            <%= String.format("%,.0f", (Double)p.get("price")) %>đ
        </p>
        
        <div class="product-buttons">
            <button class="btn-action btn-cart-search" onclick="openModal('cart', <%= p.get("id") %>)">
                <i class="fa-solid fa-cart-plus"></i> THÊM GIỎ
            </button>
            <button class="btn-action btn-buy-search" onclick="openModal('buy', <%= p.get("id") %>)">
                <i class="fa-solid fa-bolt"></i> MUA NGAY
            </button>
        </div>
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