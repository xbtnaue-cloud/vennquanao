<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, util.DBConnection, java.util.*" %>
<jsp:include page="header.jsp"/>

<%
    // --- PHẦN 1: KẾT NỐI VÀ TRUY VẤN DATABASE CHUẨN ---
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    List<Map<String, Object>> listAo = new ArrayList<>();

    try {
        conn = DBConnection.getConnection();
        
        // Lấy tất cả sản phẩm thuộc các danh mục liên quan đến Áo
        String sql = "SELECT sp.*, dm.tendanhmuc FROM sanpham sp " +
                     "JOIN danhmuc dm ON sp.danhmuc_id = dm.id " +
                     "WHERE dm.tendanhmuc LIKE ? OR dm.tendanhmuc LIKE ? OR dm.tendanhmuc LIKE ? OR sp.tensp LIKE ?";
        
        ps = conn.prepareStatement(sql);
        ps.setString(1, "%Áo%");
        ps.setString(2, "%Hoodie%");
        ps.setString(3, "%Polo%");
        ps.setString(4, "%Áo%"); 
        
        rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, Object> p = new HashMap<>();
            p.put("id", rs.getInt("id"));
            p.put("tensp", rs.getString("tensp"));
            p.put("gia", rs.getDouble("gia"));
            p.put("hinhanh", rs.getString("hinhanh"));
            p.put("mota", rs.getString("mota"));

            // LOGIC PHÂN LOẠI DATA-CAT ĐỂ JS LỌC CHÍNH XÁC
            String dm = (rs.getString("tendanhmuc") != null) ? rs.getString("tendanhmuc").toLowerCase() : "";
String ten = (rs.getString("tensp") != null) ? rs.getString("tensp").toLowerCase() : "";
String dataCat = "";

if (dm.contains("hoodie") || ten.contains("hoodie")) {
    dataCat = "hoodie";
} else if (dm.contains("polo") || ten.contains("polo")) {
    dataCat = "polo";
} else if (dm.contains("khoác") || ten.contains("khoác") || dm.contains("jacket")) {
    dataCat = "jacket";
} else if (dm.contains("thun") || ten.contains("thun") || ten.contains("t-shirt") || dm.contains("t-shirt")) {
    dataCat = "t-shirt";
} else {
    dataCat = "t-shirt"; // Mặc định nếu không khớp cái nào
}
            
            p.put("dataCat", dataCat);
            listAo.add(p);
        }
    } catch (Exception e) { e.printStackTrace(); } 
    finally {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (conn != null) conn.close();
    }
%>

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link rel="stylesheet" href="css/style.css">

<style>
/* --- GIỮ NGUYÊN CSS LIQUID GLASS ĐẶC TRƯNG --- */
body { background: #061f25; color: #fff; margin: 0; font-family: 'Segoe UI', sans-serif; }
.ao-page { width: 1200px; max-width: 95%; margin: 0 auto; padding: 40px 0 80px 0; }

.ao-hero {
    height: 380px; border-radius: 35px;
    background: linear-gradient(rgba(0,0,0,0.4), rgba(0,0,0,0.4)), url("images/bannerstyle.jpg") center/cover;
    display: flex; align-items: center; padding-left: 60px; margin-bottom: 60px; position: relative;
    box-shadow: 0 20px 40px rgba(0,0,0,0.4);
}

.ao-hero-text {
    background: rgba(255, 255, 255, 0.05); 
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    padding: 40px; 
    border-radius: 25px; 
    border: 1px solid rgba(255,255,255,0.2);
    border-top: 1px solid rgba(255,255,255,0.4); 
    border-left: 1px solid rgba(255,255,255,0.4);
    
    /* THÊM DÒNG NÀY ĐỂ KÍCH HOẠT CHUYỂN ĐỘNG MƯỢT */
    transition: all 0.4s cubic-bezier(0.23, 1, 0.32, 1);
    cursor: default;
}

/* HIỆU ỨNG HOVER Y HỆT FILE QUẦN */
.ao-hero-text:hover {
    transform: scale(1.02) translateY(-5px); /* Phóng to nhẹ và nhấc lên */
    border-color: #00f0ff; /* Đổi viền sang màu xanh Neon */
    background: rgba(255, 255, 255, 0.08);
    box-shadow: 0 15px 35px rgba(0, 240, 255, 0.2), 
                inset 0 0 20px rgba(0, 240, 255, 0.1); /* Đổ bóng phát sáng */
}
.ao-category { display: grid; grid-template-columns: repeat(5, 1fr); gap: 20px; margin-bottom: 60px; }
.cat-card {
    height: 80px; border-radius: 20px; background: rgba(255,255,255,0.05);
    backdrop-filter: blur(15px); border: 1px solid rgba(255,255,255,0.1);
    display: flex; align-items: center; justify-content: center;
    font-weight: bold; cursor: pointer; transition: 0.3s; color: rgba(255,255,255,0.7);
}
.cat-card:hover, .cat-card.active-filter {
    background: rgba(0, 240, 255, 0.15); border-color: #00f0ff; color: #00f0ff; transform: translateY(-5px);
    box-shadow: 0 5px 15px rgba(0, 240, 255, 0.2);
}

.section-title { margin-bottom: 30px; border-bottom: 1px solid rgba(255,255,255,0.1); padding-bottom: 15px; }
.product-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 30px; margin-bottom: 60px; min-height: 400px; }

.trending-card {
    background: rgba(255, 255, 255, 0.03); backdrop-filter: blur(20px);
    border-radius: 25px; padding: 20px; border: 1px solid rgba(255,255,255,0.1);
    transition: 0.4s ease; text-align: center; display: flex; flex-direction: column;
}
.trending-card:hover { transform: translateY(-10px); border-color: #00f0ff; box-shadow: 0 15px 35px rgba(0, 240, 255, 0.2); }
.trending-card img { width: 100%; height: 230px; object-fit: cover; border-radius: 18px; margin-bottom: 15px; cursor: pointer; }
.trending-price { color: #00f0ff; font-size: 1.5rem; font-weight: 800; margin-bottom: 20px; text-shadow: 0 0 10px rgba(0,240,255,0.3); }

@keyframes flyIn { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: translateY(0); } }
html, body { overflow-y: scroll; scrollbar-width: none; }
html::-webkit-scrollbar { width: 0px; }
</style>

<div class="ao-page">
    <div class="ao-hero">
        <div class="ao-hero-text">
            <h1>ÁO NAM STREETWEAR</h1>
            <p>Bộ sưu tập áo cực cháy 2026</p>
        </div>
    </div>

    <div class="ao-category">
        <div class="cat-card active-filter" onclick="filterAo('all', this)"><i class="fas fa-th-large"></i> &nbsp;Tất cả</div>
        <div class="cat-card" onclick="filterAo('hoodie', this)"><i class="fas fa-ghost"></i> &nbsp;Hoodie</div>
        <div class="cat-card" onclick="filterAo('t-shirt', this)"><i class="fas fa-tshirt"></i> &nbsp;Áo Thun</div>
        <div class="cat-card" onclick="filterAo('polo', this)"><i class="fas fa-user-tie"></i> &nbsp;Polo</div>
        <div class="cat-card" onclick="filterAo('jacket', this)"><i class="fas fa-vest"></i> &nbsp;Áo Khoác</div>
    </div>

    <div class="section-title">
        <h2>Danh sách sản phẩm</h2>
    </div>
    
    <div class="product-grid" id="mainAoGrid">
        <% if (listAo.isEmpty()) { %>
            <div style="grid-column: 1/-1; text-align: center; padding: 50px;">
                <i class="fas fa-box-open" style="font-size: 50px; color: #00f0ff; opacity: 0.5;"></i>
                <p style="margin-top: 15px;">Đang cập nhật thêm áo cho ní...</p>
            </div>
        <% } else { 
            for (Map<String, Object> p : listAo) { 
        %>
            <div class="product-card trending-card" data-cat="<%= p.get("dataCat") %>">
                <img src="/Vennshop/images/<%= p.get("hinhanh") %>" 
                     onerror="this.onerror=null; this.src='/Vennshop/images/default.jpg';" 
                     alt="<%= p.get("tensp") %>"
                     onclick="openModal('detail', <%= p.get("id") %>)">
                
                <h3 style="font-size: 18px; margin: 10px 0;"><%= p.get("tensp") %></h3>
                <div class="trending-price"><%= String.format("%,.0f", (Double)p.get("gia")) %>đ</div>

                <div class="product-buttons">
                    <button class="btn-cart" onclick="openModal('cart', <%= p.get("id") %>)">
                        <i class="fas fa-cart-plus"></i> <span>Thêm giỏ</span>
                    </button>
                    
                    <button class="btn-buy" onclick="openModal('buy', <%= p.get("id") %>)">
                        <i class="fas fa-bolt"></i> <span>Mua ngay</span>
                    </button>
                </div>
            </div>
        <% 
            } 
        } %>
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
// --- JAVASCRIPT LỌC SẢN PHẨM CHUẨN XÁC ---
function filterAo(category, el) {
    // 1. Highlight nút đang chọn
    document.querySelectorAll('.cat-card').forEach(btn => btn.classList.remove('active-filter'));
    el.classList.add('active-filter');

    // 2. Lọc sản phẩm dựa trên data-cat
    const cards = document.querySelectorAll('.product-card');
    let count = 0;

    cards.forEach(card => {
        const cardCat = card.getAttribute('data-cat');
        if (category === 'all' || cardCat === category) {
            card.style.display = "flex";
            card.style.animation = "none";
            card.offsetHeight; // trigger reflow
            card.style.animation = "flyIn 0.4s ease-out forwards";
            count++;
        } else {
            card.style.display = "none";
        }
    });

    // Xử lý khi mục đó chưa có hàng
    const grid = document.getElementById('mainAoGrid');
    const oldMsg = document.getElementById('empty-msg');
    if (oldMsg) oldMsg.remove();

    if (count === 0) {
        const msg = document.createElement('p');
        msg.id = 'empty-msg';
        msg.style.cssText = "grid-column: 1/-1; text-align: center; padding: 50px; color: #00f0ff; opacity: 0.6;";
        msg.innerText = "Ní ơi, hiện chưa có mẫu nào cho loại này rồi!";
        grid.appendChild(msg);
    }
}
</script>