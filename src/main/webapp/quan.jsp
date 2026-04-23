<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, util.DBConnection, java.util.*" %>
<jsp:include page="header.jsp"/>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link rel="stylesheet" href="css/style.css">

<%
    // --- KẾT NỐI VÀ TRUY VẤN DATABASE ---
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    List<Map<String, Object>> listQuan = new ArrayList<>();

    try {
        conn = DBConnection.getConnection();
        
        // Truy vấn các sản phẩm thuộc danh mục Quần hoặc tên có chữ "Quần"
        String sql = "SELECT sp.*, dm.tendanhmuc FROM sanpham sp " +
                     "JOIN danhmuc dm ON sp.danhmuc_id = dm.id " +
                     "WHERE dm.tendanhmuc LIKE ? OR sp.tensp LIKE ?";
        
        ps = conn.prepareStatement(sql);
        ps.setString(1, "%Quần%");
        ps.setString(2, "%Quần%");
        
        rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> p = new HashMap<>();
            p.put("id", rs.getInt("id"));
            p.put("tensp", rs.getString("tensp"));
            p.put("gia", rs.getDouble("gia"));
            p.put("hinhanh", rs.getString("hinhanh"));
            p.put("mota", rs.getString("mota"));

            // PHÂN LOẠI data-cat ĐỂ JAVASCRIPT LỌC
            String dm = rs.getString("tendanhmuc").toLowerCase();
            String ten = rs.getString("tensp").toLowerCase();
            String dataCat = "khac"; 

            if (dm.contains("jean") || ten.contains("jean")) {
                dataCat = "jeans";
            } else if (dm.contains("kaki") || ten.contains("kaki")) {
                dataCat = "kaki";
            } else if (dm.contains("short") || ten.contains("short") || ten.contains("đùi")) {
                dataCat = "short";
            } else if (dm.contains("jogger") || ten.contains("jogger") || ten.contains("nỉ")) {
                dataCat = "jogger";
            }
            
            p.put("dataCat", dataCat);
            listQuan.add(p);
        }
    } catch (Exception e) { e.printStackTrace(); } 
    finally {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (conn != null) conn.close();
    }
%>
<%
    List<Map<String, Object>> listNewArrivals = new ArrayList<>();
    try {
        if (conn == null || conn.isClosed()) conn = DBConnection.getConnection();
        
        // Lấy 4 sản phẩm mới nhất thuộc danh mục Quần
        String sqlNew = "SELECT sp.* FROM sanpham sp " +
                        "JOIN danhmuc dm ON sp.danhmuc_id = dm.id " +
                        "WHERE dm.tendanhmuc LIKE ? " +
                        "ORDER BY sp.id DESC LIMIT 4";
        
        ps = conn.prepareStatement(sqlNew);
        ps.setString(1, "%Quần%");
        rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> p = new HashMap<>();
            p.put("id", rs.getInt("id"));
            p.put("tensp", rs.getString("tensp"));
            p.put("gia", rs.getDouble("gia"));
            p.put("hinhanh", rs.getString("hinhanh"));
            listNewArrivals.add(p);
        }
    } catch (Exception e) { e.printStackTrace(); }
%>
<style>
html, body{
    overflow-y: scroll; 
    scrollbar-width: none;
}

html::-webkit-scrollbar{
    width: 0px;
}
/* NỀN TRANG ĐỒNG BỘ */
body {
    background: #061f25;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    color: white;
    margin: 0;
}

/* KHUNG TRANG CHÍNH */
.quan-page {
    width: 1200px;
    max-width: 95%;
    margin: 0 auto;
    padding: 40px 0 80px 0; /* Đệm dưới để không bị dính Footer */
}

/* HERO BANNER LIQUID GLASS */
.banner {
    height: 380px;
    margin-bottom: 60px;
    border-radius: 35px;
    /* Bạn có thể đổi đường dẫn ảnh nền tại đây */
    background: url("images/bannerquan.jpg") center/cover no-repeat, 
                linear-gradient(135deg, rgba(255,255,255,0.05), rgba(255,255,255,0.01));
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    text-align: center;
    position: relative;
    overflow: hidden;
    box-shadow: 0 20px 40px rgba(0,0,0,0.4);
    border: 1px solid rgba(255,255,255,0.1);
}



.banner-content {
    position: relative;
    z-index: 2;
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    padding: 40px 60px;
    border-radius: 25px;
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-top: 1px solid rgba(255, 255, 255, 0.4);
    box-shadow: 0 15px 35px rgba(0,0,0,0.2);
    transition: 0.4s ease;
}

.banner-content:hover {
    transform: scale(1.02);
    border-color: #00f0ff;
    box-shadow: 0 15px 35px rgba(0, 240, 255, 0.15), inset 0 0 20px rgba(0, 240, 255, 0.1);
}

.banner-content h1 {
    font-size: 46px;
    margin: 0 0 10px 0;
    text-shadow: 0 0 15px rgba(255,255,255,0.4);
}

.banner-content p {
    font-size: 18px;
    color: #00f0ff;
    margin: 0;
    letter-spacing: 1px;
}

/* DANH MỤC (CATEGORY PILLS) */
.category {
    display: flex;
    justify-content: center;
    align-items: center; /* Căn giữa các nút theo chiều dọc */
    gap: 10px;
    margin: 30px auto;
    padding: 8px 15px; /* Padding vừa đủ để bao quanh các nút */
    width: fit-content;
}

/* Khôi phục lại khung cho từng nút bấm */
.cat-item {
    padding: 10px 22px;  /* Giảm nhẹ padding để nút thanh thoát hơn */
    border-radius: 30px;
    background: rgba(255, 255, 255, 0.05); 
    backdrop-filter: blur(15px);
    border: 1px solid rgba(255, 255, 255, 0.15); 
    color: rgba(255,255,255,0.8);
    font-size: 15px;     /* Giảm 1px để cân đối với khung mới */
    font-weight: 600;
    cursor: pointer;
    transition: all 0.4s ease;
    display: flex;
    align-items: center;
    gap: 8px;
    white-space: nowrap; /* Đảm bảo chữ không bao giờ bị nhảy dòng */
}

/* Hiệu ứng khi Hover và khi được chọn (Active) */
.cat-item:hover, .cat-item.active-filter {
    transform: translateY(-5px);
    background: rgba(255, 255, 255, 0.1);
    color: #00f0ff;
    border-color: #00f0ff;
    box-shadow: 0 10px 25px rgba(0, 240, 255, 0.2), inset 0 0 10px rgba(0, 240, 255, 0.1);
}

.category a {
    padding: 12px 30px;
    border-radius: 30px;
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(15px);
    border: 1px solid rgba(255, 255, 255, 0.15);
    text-decoration: none;
    color: rgba(255,255,255,0.8);
    font-size: 16px;
    font-weight: 600;
    transition: all 0.4s ease;
    box-shadow: 0 5px 15px rgba(0,0,0,0.2);
}

.category a:hover {
    transform: translateY(-5px);
    background: rgba(255, 255, 255, 0.1);
    color: #00f0ff;
    border-color: #00f0ff;
    box-shadow: 0 10px 25px rgba(0, 240, 255, 0.2), inset 0 0 10px rgba(0, 240, 255, 0.1);
}

/* GRID SẢN PHẨM */
.products {
    display: grid;
    grid-template-columns: repeat(4, 1fr); /* Đổi từ 3 sang 4 */
    gap: 20px; /* Giảm gap một chút để cân đối 4 cột */
    margin-bottom: 80px;
}
/* Container chứa 2 nút */
.product-buttons {
    display: flex;
    gap: 10px;
    width: 100%;
    margin-top: auto; /* Đẩy cụm nút xuống đáy card để các card luôn đều nhau */
    align-items: center;
    justify-content: center;
}

/* Base style cho cả 2 nút */
.product-buttons button {
    flex: 1; /* Chia đều không gian 50/50 */
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 5px;
    padding: 10px 4px; /* Giảm padding ngang để chữ không bị xuống dòng */
    font-size: 13px;   /* Chỉnh font size vừa phải */
    font-weight: 600;
    white-space: nowrap; /* QUAN TRỌNG: Không cho chữ xuống dòng gây lệch nút */
    border-radius: 12px;
    cursor: pointer;
    transition: all 0.3s ease;
    min-width: 0; /* Cho phép flexbox co giãn an toàn */
}

/* Fix icon không bị đè vào chữ */
.product-buttons button i {
    font-size: 14px;
    flex-shrink: 0; /* Icon không bao giờ bị bóp méo */
}

/* Responsive: Nếu màn hình nhỏ quá chữ vẫn dài, ta ẩn bớt chữ chỉ để icon */
@media (max-width: 480px) {
    .product-buttons button span {
        display: none; /* Ẩn chữ "Thêm giỏ", "Mua ngay" trên mobile để tránh nát layout */
    }
    .product-buttons button i {
        font-size: 18px;
    }
}
/* CARD SẢN PHẨM */
.card {
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px);
    border-radius: 25px; /* Giảm nhẹ bo góc cho thanh thoát */
    padding: 15px; /* Giảm padding từ 20px xuống 15px */
    border: 1px solid rgba(255, 255, 255, 0.15);
    transition: all 0.4s ease;
    display: flex;
    flex-direction: column;
    align-items: center;
}

.card:hover {
    transform: translateY(-10px);
    background: rgba(255, 255, 255, 0.08);
    border-color: rgba(255, 255, 255, 0.5);
    box-shadow: 0 20px 40px rgba(0,0,0,0.4), inset 0 0 20px rgba(255, 255, 255, 0.05);
}

/* KHUNG ẢNH BÊN TRONG CARD */
.image-box {
    width: 100%;
    height: 220px; /* Giảm từ 280px xuống 220px để cân bằng với chiều rộng cột mới */
    border-radius: 18px;
    overflow: hidden;
    margin-bottom: 12px;
}

.image-box img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: 0.5s ease;
}

.card:hover .image-box img {
    transform: scale(1.05);
}
.cat-item.active-filter {
    border-color: #00f0ff;
    color: #00f0ff;
    background: rgba(0, 240, 255, 0.1);
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.3);
}

.card h3 {
    margin: 5px 0;
    font-size: 16px; /* Giảm từ 20px xuống 16px để không bị nhảy dòng */
    text-align: center;
    display: -webkit-box;
    -webkit-line-clamp: 2; /* Giới hạn tối đa 2 dòng tên SP */
    -webkit-box-orient: vertical;
    overflow: hidden;
    height: 40px; /* Giữ chiều cao cố định để các card bằng nhau */
}

.card p {
    font-size: 14px;
    color: rgba(255,255,255,0.6);
    margin: 0;
}

.price {
    font-size: 18px;
    font-weight: bold;
    color: #00f0ff;
    margin: 15px 0;
    text-shadow: 0 0 8px rgba(0, 240, 255, 0.3);
}

/* NÚT BẤM */
.buttons {
    display: flex;
    gap: 15px;
    width: 100%;
}

.btn {
    flex: 1;
    padding: 10px 0;
    border-radius: 15px;
    border: 1px solid rgba(255, 255, 255, 0.2);
    background: rgba(255, 255, 255, 0.05);
    color: white;
    text-decoration: none;
    font-weight: 600;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    transition: all 0.3s ease;
}

.btn-detail:hover {
    background: rgba(0, 240, 255, 0.1);
    border-color: #00f0ff;
    color: #00f0ff;
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.3);
}

.btn-cart:hover {
    background: rgba(255, 0, 127, 0.1);
    border-color: #ff007f;
    color: #ff007f;
    box-shadow: 0 0 15px rgba(255, 0, 127, 0.3);
}

/* NEW COLLECTION */


.collection h2 {
    text-align: center; /* Đưa tiêu đề ra giữa */
    font-size: 36px;    /* Tăng kích thước chữ cho to hẳn lên */
    font-weight: 800;   /* Làm chữ dày và đậm hơn */
    margin-bottom: 50px;/* Tăng khoảng cách dưới để thoáng hơn */
    color: #fff;
    text-transform: uppercase;
    letter-spacing: 4px; /* Giãn cách các chữ cái cho sang trọng */
    position: relative;
    text-shadow: 0 0 20px rgba(0, 240, 255, 0.4); /* Thêm hiệu ứng phát sáng nhẹ */
}

/* Thêm một đường gạch trang trí dưới tiêu đề cho chuyên nghiệp */
.collection h2::after {
    content: "";
    position: absolute;
    bottom: -15px;
    left: 50%;
    transform: translateX(-50%);
    width: 80px;
    height: 4px;
    background: #00f0ff; /* Màu xanh Cyan đặc trưng của ní */
    border-radius: 2px;
    box-shadow: 0 0 10px rgba(0, 240, 255, 0.8);
}
.new-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 20px;
}

/* THẺ SẢN PHẨM LỚN (BIG PRODUCT) */
.big-product {
    background: rgba(255, 255, 255, 0.03); /* Giảm độ sáng nền */
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    border-radius: 25px; /* Bo góc nhẹ hơn cho tinh tế */
    padding: 25px;
    border: 1px solid rgba(255, 255, 255, 0.1);
    display: flex;
    gap: 40px;
    align-items: center;
    max-width: 1000px; /* Giới hạn chiều rộng để không tràn màn hình */
    margin: 0 auto; /* Căn giữa */
    box-shadow: 0 15px 35px rgba(0,0,0,0.3);
    transition: 0.4s ease;
    text-align: left;
}

.big-product img {
    width: 280px; /* Thu nhỏ ảnh lại từ 350px xuống 280px */
    height: 320px; /* Tỉ lệ đứng sẽ đẹp hơn với quần */
    object-fit: cover;
    border-radius: 20px;
    box-shadow: 0 10px 20px rgba(0,0,0,0.2);
}

.big-product-info h3 {
    font-size: 28px; /* Giảm font chữ tiêu đề */
    margin: 5px 0 10px 0;
    font-weight: 700;
}

.big-product-info p {
    font-size: 15px; /* Giảm font chữ mô tả */
    color: rgba(255,255,255,0.6);
    margin-bottom: 20px;
    line-height: 1.5;
}

.big-product-info .price {
    font-size: 26px; /* Giảm font chữ giá */
    margin: 0 0 25px 0;
    color: #00f0ff;
}

/* Badge "MỚI NHẤT" nhỏ lại */
.new-badge {
    background: #00f0ff;
    color: #000;
    display: inline-block;
    padding: 4px 12px;
    border-radius: 20px;
    font-weight: 800;
    font-size: 11px;
    letter-spacing: 1px;
    margin-bottom: 10px;
}
.trending-card {
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(15px);
    -webkit-backdrop-filter: blur(15px);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 25px;
    padding: 20px;
    transition: all 0.3s ease;
    text-align: center;
}

.trending-card:hover {
    background: rgba(255, 255, 255, 0.08);
    border-color: #00f0ff;
    box-shadow: 0 15px 35px rgba(0, 240, 255, 0.2); /* Đổ bóng xanh Cyan */
    transform: translateY(-10px); /* Nhấc nhẹ lên */
}

/* Chỉnh lại giá tiền cho rực rỡ */
.trending-price {
    color: #00f0ff;
    font-size: 1.5rem;
    font-weight: 800;
    text-shadow: 0 0 10px rgba(0, 240, 255, 0.5);
    margin: 15px 0;
}

/* Trạng thái khi nút được chọn */
.cat-card.active-filter {
    border-color: #00f0ff !important;
    background: rgba(0, 240, 255, 0.15) !important;
    box-shadow: 0 0 20px rgba(0, 240, 255, 0.4);
    color: #00f0ff;
}

/* Hiệu ứng mượt khi sản phẩm hiện lên */
@keyframes flyIn {
    from { opacity: 0; transform: translateY(20px); }
    to { opacity: 1; transform: translateY(0); }
}
</style>

<div class="quan-page">

    <div class="banner">
        <div class="banner-content">
            <h1>QUẦN NAM 2025</h1>
            <p>Bộ sưu tập Streetwear mới nhất</p>
        </div>
    </div>

    <div class="category">
    <div class="cat-item active-filter" onclick="filterQuan('all', this)"><i class="fas fa-border-all"></i> Tất cả</div>
    <div class="cat-item" onclick="filterQuan('jeans', this)"><i class="fas fa-grip-lines-vertical"></i> Jeans</div>
    <div class="cat-item" onclick="filterQuan('kaki', this)"><i class="fas fa-shoe-prints"></i> Kaki</div>
    <div class="cat-item" onclick="filterQuan('short', this)"><i class="fas fa-running"></i> Short</div>
    <div class="cat-item" onclick="filterQuan('jogger', this)"><i class="fas fa-fire"></i> Jogger</div>
</div>

    <div class="products" id="mainQuanGrid">
    <% if (listQuan.isEmpty()) { %>
        <div style="grid-column: 1/-1; text-align: center; padding: 50px;">
            <p style="color: #00f0ff; opacity: 0.6;">Đang cập nhật thêm mẫu quần mới...</p>
        </div>
    <% } else { 
        for (Map<String, Object> p : listQuan) { 
    %>
        <div class="card trending-card" data-cat="<%= p.get("dataCat") %>">
            <div class="image-box">
                <img src="images/<%= p.get("hinhanh") %>" 
                     onerror="this.onerror=null; this.src='images/default.jpg';" 
                     alt="<%= p.get("tensp") %>"
                     onclick="openModal('detail', <%= p.get("id") %>)">
            </div>
            
            <h3><%= p.get("tensp") %></h3>
            <div class="price"><%= String.format("%,.0f", (Double)p.get("gia")) %>đ</div>
            
            <div class="buttons">
                <button class="btn btn-detail" onclick="openModal('buy', <%= p.get("id") %>)">
                    <i class="fa-solid fa-bolt"></i> Mua ngay
                </button>
                
                <button class="btn btn-cart" onclick="openModal('cart', <%= p.get("id") %>)">
                    <i class="fas fa-cart-plus"></i> Thêm giỏ
                </button>
            </div>
        </div>
    <% 
        } 
    } %>
</div>

    <div class="collection">
    <h2>NEW COLLECTION 2026</h2>
    
    <div class="new-grid">
    <% if (listNewArrivals.isEmpty()) { %>
        <p style="grid-column: 1/-1; text-align: center; opacity: 0.5;">Đang cập nhật...</p>
    <% } else { 
        for (Map<String, Object> p : listNewArrivals) { 
    %>
        <div class="product-card glass product-item new-product-card">
            <div class="new-badge">NEW</div>
            
            <img src="images/<%= p.get("hinhanh") %>" 
                 onerror="this.onerror=null; this.src='images/default.jpg';" 
                 alt="<%= p.get("tensp") %>"
                 onclick="openModal('detail', <%= p.get("id") %>)">
            
            <div class="product-title"><%= p.get("tensp") %></div>
            
            <div class="price" style="color: #00ff88 !important; font-size: 1.2rem; font-weight: 800; margin-top: auto; margin-bottom: 15px; text-align: center; width: 100%;">
    <%= String.format("%,.0f", (Double)p.get("gia")) %>đ
</div>
            
            <div class="product-buttons">
                <button class="btn-cart" onclick="openModal('cart', <%= p.get("id") %>)">
                    <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
                </button>
                <button class="btn-buy" onclick="openModal('buy', <%= p.get("id") %>)">
                    <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
                </button>
            </div>
        </div>
    <% 
        } 
    } %>
</div>
</div>

</div>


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


<jsp:include page="footer.jsp"/>
<script src="script.js"></script>
<script>
function filterQuan(category, el) {
    // 1. Đổi trạng thái sáng nút menu
    const items = document.querySelectorAll('.cat-item');
    items.forEach(item => item.classList.remove('active-filter'));
    el.classList.add('active-filter');

    // 2. Lọc sản phẩm
    const cards = document.querySelectorAll('.card.trending-card');
    cards.forEach(card => {
        const cardCat = card.getAttribute('data-cat');
        
        if (category === 'all' || cardCat === category) {
            card.style.display = "flex";
            // Thêm hiệu ứng bay vào cho mượt
            card.style.animation = "flyIn 0.5s ease forwards";
        } else {
            card.style.display = "none";
        }
    });
}
</script>