<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="dao.ReviewDAO, model.Review, java.util.List" %>
<%@ page import="java.sql.*, util.DBConnection, java.util.*" %>
<%
    // Nếu chưa có dữ liệu từ Controller đổ vào thì tự gọi DAO lấy luôn
    if (request.getAttribute("top3Reviews") == null) {
        ReviewDAO dao = new ReviewDAO();
        List<Review> top3 = dao.getTop3Reviews();
        request.setAttribute("top3Reviews", top3);
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>VennShop - Shop Quần Áo Nam</title>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
<link rel="stylesheet" href="css/style.css">

<style>


</style>

<script>

/* menu active */

function setActive(el){

let items=document.querySelectorAll(".menu a");

items.forEach(i=>i.classList.remove("active"));

el.classList.add("active");

}

</script>

</head>
<body>

<!-- HEADER -->
<jsp:include page="header.jsp"/>


<!-- BANNER -->

<div class="container glass banner">

<h1>GIẢM GIÁ 30% QUẦN NAM</h1>

<p>Bộ sưu tập Streetwear mới 2025</p>
<button class="banner-btn" onclick="openSale()">MUA NGAY</button>
</div>

<!-- CATEGORY -->

<div class="container glass category products" id="main-product-section">
    <h2>Danh mục mua sắm</h2> 
    
    <div class="category-box">
    <div class="category-item" onclick="filterByCategory('all', 'main-product-section')" style="cursor:pointer">
        <i class="fas fa-th-large"></i> <span class="category-name">Tất cả</span>
    </div>
    
    <div class="category-item" onclick="filterByCategory('ao-thun', 'main-product-section')" style="cursor:pointer">
        <i class="fas fa-tshirt"></i> <span class="category-name">Áo thun</span>
    </div>
    
    <div class="category-item" onclick="filterByCategory('hoodie', 'main-product-section')" style="cursor:pointer">
        <i class="fas fa-ghost"></i> <span class="category-name">Áo hoodie</span>
    </div>
    
    <div class="category-item" onclick="filterByCategory('jeans', 'main-product-section')" style="cursor:pointer">
        <i class="fas fa-grip-lines-vertical"></i> <span class="category-name">Quần jeans</span>
    </div>
    
    <div class="category-item" onclick="filterByCategory('ong-rong', 'main-product-section')" style="cursor:pointer">
        <i class="fas fa-arrows-alt-v"></i> <span class="category-name">Quần ống rộng</span>
    </div>
    
    <div class="category-item" onclick="filterByCategory('phu-kien', 'main-product-section')" style="cursor:pointer">
        <i class="fas fa-hat-cowboy"></i> <span class="category-name">Phụ kiện</span>
    </div>
</div>

    <div class="product-grid">
        <%-- Giả sử bạn đang dùng vòng lặp để lấy sản phẩm từ Database --%>
<div class="product-card glass product-item" data-category="jacket">
    <img src="images/Aokhoacnamnuunisextrang.jpg" alt="Áo khoác nam nữ unisex">
    
    <div class="product-title" style="text-align: center;">Áo khoác nam nữ unisex</div>
    <div class="price" style="text-align: center;">123.000đ</div>
    
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 102)">
            <i class="fa-solid fa-cart-plus"></i>
            <span>Thêm giỏ</span>
        </button>

        <button class="btn-buy" onclick="openModal('buy', 102)">
            <i class="fa-solid fa-bolt"></i>
            <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="ao-thun">
    <img src="images/Aothunboxylocaldendo.jpg" alt="Áo Thun ">
    <div class="product-title" style="text-align: center;">Áo Thun Boxy Local Barnd</div>
    <div class="price" style="text-align: center;">159.000đ</div>
    
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 77)">
            <i class="fa-solid fa-cart-plus"></i>
            <span>Thêm giỏ</span>
        </button>

        <button class="btn-buy" onclick="openModal('buy', 77)">
            <i class="fa-solid fa-bolt"></i>
            <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="kaki">
    <img src="images/Quankakiongrongden.jpg" alt="Quần Kaki Ống Rộng">
    <div class="product-title" style="text-align: center;">Quần Kaki Ống Rộng</div>
    <div class="price" style="text-align: center;">135.000đ</div>
    
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 79)">
            <i class="fa-solid fa-cart-plus"></i>
            <span>Thêm giỏ</span>
        </button>

        <button class="btn-buy" onclick="openModal('buy', 79)">
            <i class="fa-solid fa-bolt"></i>
            <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="ao-thun">
    <img src="images/Aothunngantaycotautrang.jpg" alt="Áo thun ngắn tay cổ tàu">
    <div class="product-title" style="text-align: center;">Áo thun ngắn tay cổ tàu</div>
    <div class="price" style="text-align: center;">139.000đ</div>
    
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 112)">
            <i class="fa-solid fa-cart-plus"></i>
            <span>Thêm giỏ</span>
        </button>

        <button class="btn-buy" onclick="openModal('buy', 112)">
            <i class="fa-solid fa-bolt"></i>
            <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="phu-kien">
    <img src="images/nutkhoabac.jpg" alt="Nút khoá phụ kiện">
    <div class="product-title" style="text-align: center;">Nút khoá phụ kiện</div>
    <div class="price" style="text-align: center;">111.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 111)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 111)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="jacket">
    <img src="images/Aokhoacbomberden.jpg">
    <div class="product-title" style="text-align: center;">Áo khoác bomber phong cách</div>
    <div class="price" style="text-align: center;">105.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 105)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 105)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="t-shirt">
    <img src="images/Aothunspongebobtrang.jpg">
    <div class="product-title" style="text-align: center;">Áo thun spongebob</div>
    <div class="price" style="text-align: center;">78.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 78)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 78)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="jogger">
    <img src="images/Adidasjoggerdo.jpg">
    <div class="product-title" style="text-align: center;">Adidas jogger</div>
    <div class="price" style="text-align: center;">80.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 80)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 80)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="hoodie">
    <img src="images/aohoodiden.jpg">
    <div class="product-title" style="text-align: center;">Áo Hoodie Thu Đông</div>
    <div class="price" style="text-align: center;">95.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 95)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 95)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="jeans">
    <img src="images/Quanjeansongcongden.jpg">
    <div class="product-title" style="text-align: center;">Quần jeans ống cong</div>
    <div class="price" style="text-align: center;">93.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 93)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 93)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="short">
    <img src="images/Quanshortnixam.jpg">
    <div class="product-title" style="text-align: center;">Quần short nỉ ống rộng</div>
    <div class="price" style="text-align: center;">88.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 88)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 88)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass product-item" data-category="phu-kien">
    <img src="images/thatlungvainamnylonxanh.jpg">
    <div class="product-title" style="text-align: center;">Thắt lưng vải nylon phụ kiện</div>
    <div class="price" style="text-align: center;">106.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 106)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 106)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>
    </div>
</div>

<!-- SẢN PHẨM NỔI BẬT -->

<div class="container glass products">
    <h2>SẢN PHẨM NỔI BẬT</h2>

    <div class="product-grid">
    <div class="product-card glass featured-card product-item" data-category="phu-kien">
    <img src="images/Khoadaychuyentutinhvang.jpg">
    <div class="product-title" style="text-align: center;">Khóa dây chuyền từ tính phụ kiện</div>
    <div class="price featured-price" style="text-align: center;">110.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 110)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 110)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

    <div class="product-card glass featured-card product-item" data-category="jacket">
    <img src="images/Aokhoacbombergioden.jpg">
    <div class="product-title" style="text-align: center;">Áo khoác bomber gió</div>
    <div class="price featured-price" style="text-align: center;">101.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 101)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 101)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

    <div class="product-card glass featured-card product-item" data-category="jacket">
    <img src="images/Aokhoacdatrangg.jpg">
    <div class="product-title" style="text-align: center;">Áo khoắc da</div>
    <div class="price featured-price" style="text-align: center;">100.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 100)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 100)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

    <div class="product-card glass featured-card product-item" data-category="jacket">
    <img src="images/Aokhoacnangden.jpg">
    <div class="product-title" style="text-align: center;">Áo Khoắc Chống Nắng</div>
    <div class="price featured-price" style="text-align: center;">104.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 104)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 104)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

    <div class="product-card glass featured-card product-item" data-category="short">
    <img src="images/Quanshortdudo.jpg">
    <div class="product-title" style="text-align: center;">Quần đùi short dù</div>
    <div class="price featured-price" style="text-align: center;">91.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 91)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 91)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass featured-card product-item" data-category="t-shirt">
    <img src="images/Aothunso7den.jpg">
    <div class="product-title" style="text-align: center;">Áo thun số 7</div>
    <div class="price featured-price" style="text-align: center;">84.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 84)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 84)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass featured-card product-item" data-category="jeans">
    <img src="images/Quanjeansbaggyxanhd.jpg">
    <div class="product-title" style="text-align: center;">Quần jeans baggy</div>
    <div class="price featured-price" style="text-align: center;">92.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 92)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 92)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>

<div class="product-card glass featured-card product-item" data-category="ong-rong">
    <img src="images/Quannidongxanhnhat.jpg">
    <div class="product-title" style="text-align: center;">Quần nỉ ống rộng</div>
    <div class="price featured-price" style="text-align: center;">81.000đ</div>
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', 81)">
            <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 81)">
            <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
        </button>
    </div>
</div>
        
    </div>
</div>

<!-- SẢN PHẨM MỚI -->

<div id="new-arrival-section" class="container glass products" style="margin-top:40px;">
    <h2>SẢN PHẨM MỚI</h2>
<div class="product-grid">
        <%
            Connection connIndex = null;
            PreparedStatement psIndex = null;
            ResultSet rsIndex = null;

            try {
                connIndex = util.DBConnection.getConnection();
                // Lấy 12 sản phẩm mới nhất dựa trên ID giảm dần
                String sqlIndex = "SELECT sp.*, dm.tendanhmuc FROM sanpham sp " +
                                  "JOIN danhmuc dm ON sp.danhmuc_id = dm.id " +
                                  "ORDER BY sp.id DESC LIMIT 12";
                
                psIndex = connIndex.prepareStatement(sqlIndex);
                rsIndex = psIndex.executeQuery();

                while (rsIndex.next()) {
                    int id = rsIndex.getInt("id");
                    String ten = rsIndex.getString("tensp");
                    double gia = rsIndex.getDouble("gia");
                    String anh = rsIndex.getString("hinhanh");
                    
                    // Xác định data-category dựa trên tên danh mục để JS lọc
                    String dm = (rsIndex.getString("tendanhmuc") != null) ? rsIndex.getString("tendanhmuc").toLowerCase() : "";
                    String dataCat = "khac";
                    if (dm.contains("thun")) dataCat = "ao-thun";
                    else if (dm.contains("jean")) dataCat = "jeans";
                    else if (dm.contains("bomber") || dm.contains("khoác")) dataCat = "bomber";
                    else if (dm.contains("hoodie")) dataCat = "hoodie";
        %>
            <div class="product-card glass product-item new-product-card" data-category="<%= dataCat %>">
                <div class="new-badge">NEW</div>
                <img src="images/<%= anh %>" onerror="this.src='images/default.jpg'" 
                     onclick="openModal('detail', <%= id %>)" style="cursor: pointer;">
                
                <div class="product-title" style="text-align: center; width: 100%;"><%= ten %></div>
                <div class="price" style="color: #00ff88 !important; text-align: center; width: 100%; font-weight: 800;">
                    <%= String.format("%,.0f", gia) %>đ
                </div>
                
                <div class="product-buttons">
                    <button class="btn-cart" onclick="openModal('cart', <%= id %>)">
                        <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
                    </button>
                    <button class="btn-buy" onclick="openModal('buy', <%= id %>)">
                        <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
                    </button>
                </div>
            </div>
        <% 
                }
            } catch (Exception e) {
                e.printStackTrace();
            } finally {
                if (rsIndex != null) rsIndex.close();
                if (psIndex != null) psIndex.close();
                if (connIndex != null) connIndex.close();
            }
        %>
    </div>
</div>


<!-- BÁN CHẠY -->

<div class="container glass list-section products">
    <h2>SẢN PHẨM BÁN CHẠY 🔥</h2>

    <div class="product-grid">
    <%
        Connection connHot = null;
        PreparedStatement psHot = null;
        ResultSet rsHot = null;

        try {
            connHot = util.DBConnection.getConnection();
            
            // SQL lấy các sản phẩm có ID từ 105 đến 112
            String sqlHot = "SELECT sp.*, dm.tendanhmuc FROM sanpham sp " +
                            "JOIN danhmuc dm ON sp.danhmuc_id = dm.id " +
                            "WHERE sp.id BETWEEN 105 AND 112 " +
                            "ORDER BY sp.id ASC";
            
            psHot = connHot.prepareStatement(sqlHot);
            rsHot = psHot.executeQuery();

            while (rsHot.next()) {
                int id = rsHot.getInt("id");
                String ten = rsHot.getString("tensp");
                double gia = rsHot.getDouble("gia");
                String anh = rsHot.getString("hinhanh");
                
                // Xác định data-category dựa trên danh mục để bộ lọc hoạt động
                String dm = (rsHot.getString("tendanhmuc") != null) ? rsHot.getString("tendanhmuc").toLowerCase() : "";
                String dataCat = "khac";
                if (dm.contains("thun")) dataCat = "ao-thun";
                else if (dm.contains("jean")) dataCat = "jeans";
                else if (dm.contains("rộng") || dm.contains("kaki")) dataCat = "ong-rong";
                else if (dm.contains("phụ")) dataCat = "phu-kien";
                else if (dm.contains("khoác") || dm.contains("bomber")) dataCat = "bomber";
    %>
        <div class="product-card glass hot-card product-item" data-category="<%= dataCat %>">
            <div class="hot-badge">🔥 HOT</div>
            
            <img src="images/<%= anh %>" 
                 onerror="this.src='images/default.jpg'" 
                 onclick="openModal('detail', <%= id %>)" 
                 style="cursor:pointer; border-radius: 20px;">
            
            <div class="product-title" style="margin-top: 15px; text-align: center; height: 45px; overflow: hidden; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical;"><%= ten %></div>
            
            <div class="price hot-price" style="text-align: center;">
                <%= String.format("%,.0f", gia) %>đ
            </div>
            
            <div class="product-buttons">
                <button class="btn-cart" onclick="openModal('cart', <%= id %>)">
                    <i class="fa-solid fa-cart-plus"></i> <span>Thêm giỏ</span>
                </button>
                <button class="btn-buy" onclick="openModal('buy', <%= id %>)">
                    <i class="fa-solid fa-bolt"></i> <span>Mua ngay</span>
                </button>
            </div>
        </div>
    <% 
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (rsHot != null) rsHot.close();
            if (psHot != null) psHot.close();
            if (connHot != null) connHot.close();
        }
    %>
</div>
</div>

<!-- ABOUT -->

<div class="container about glass">

<div class="about-grid">

<div class="about-text">

<h2>VỀ CHÚNG TÔI</h2>

<p>
VennShop là cửa hàng chuyên cung cấp quần áo nam phong cách 
<strong>Streetwear hiện đại</strong>. 
Chúng tôi mang đến những sản phẩm chất lượng, giá tốt 
và xu hướng thời trang mới nhất.
</p>

<p>
✔ Chất liệu cao cấp<br>
✔ Giá thành hợp lý<br>
✔ Giao hàng toàn quốc
</p>

<button class="about-btn" onclick="window.location.href='products.jsp'">
    Khám phá sản phẩm
</button>

</div>


<div class="about-stats">

<div class="stat glass">

<h3>5+</h3>
<p>Năm kinh nghiệm</p>

</div>

<div class="stat glass">

<h3>10K+</h3>
<p>Khách hàng</p>

</div>

<div class="stat glass">

<h3>500+</h3>
<p>Sản phẩm</p>

</div>

</div>

</div>

</div>

<!-- BLOG -->

<div class="container glass blog-section">

<h2>TIN THỜI TRANG</h2>

<div class="blog-grid">

<!-- bài 1 -->

<div class="blog-card glass">
    <div style="position: relative;">
        <img src="images/5cachphoidodep.jpg">
        <span style="position: absolute; bottom: 10px; left: 10px; background: #00f0ff; color: #000; padding: 2px 10px; border-radius: 5px; font-size: 12px; font-weight: bold;">
            XU HƯỚNG
        </span>
    </div>
    <div class="blog-content">
        <small style="color: rgba(255,255,255,0.5);">17 Tháng 3, 2026</small>
        <h3 style="margin-top: 5px;">5 cách phối đồ nam đẹp</h3>
        <p>Gợi ý những cách phối đồ nam đơn giản nhưng cực kỳ phong cách.</p>
       <button class="blog-btn" style="margin-top: 25px;" 
                onclick="openBlog('5 cách phối đồ nam đẹp 2026', 
                '<p>Phối đồ không chỉ là mặc quần áo, mà là cách bạn thể hiện cá tính riêng. Dưới đây là 5 công thức giúp bạn nâng tầm phong cách ngay lập tức:</p><br>' + 
                '<b>1. Áo Thun Basic & Quần Baggy Jeans:</b> Combo quốc dân không bao giờ lỗi mốt. Phối cùng Sneaker trắng để tăng phần năng động.<br><br>' + 
                '<b>2. Hoodie & Quần Jeans Rách:</b> Dành cho những chàng trai thích sự bụi bặm, Streetwear đậm chất.<br><br>' + 
                '<b>3. Layering với Sơ mi:</b> Một chiếc sơ mi khoác ngoài áo thun trắng sẽ giúp bạn trông vừa trẻ trung vừa chỉn chu.<br><br>' + 
                '<b>4. Sweater & Quần Tây:</b> Phong cách Soft Boy nhẹ nhàng cho những buổi hẹn hò.<br><br>' + 
                '<b>5. Phụ kiện kim loại:</b> Vòng cổ hoặc xích quần sẽ là điểm nhấn cuối cùng tạo nên sự khác biệt.', 
                'images/5cachphoidodep.jpg')">
                Đọc thêm
            </button>
    </div>
</div>


<!-- bài 2 -->

<div class="blog-card glass">
    <img src="images/suchut.jpg">
    <div class="blog-content">
        <span style="color: #00f0ff; font-size: 11px; font-weight: bold; text-transform: uppercase;">Brands</span>
        <h3>Sức hút từ Local Brand Việt</h3>
        <p>Khám phá lý do tại sao các thương hiệu nội địa đang chiếm lĩnh tủ đồ của Gen Z.</p>
        <button class="blog-btn" style="margin-top: 25px;" 
    onclick="openBlog('Sức hút từ Local Brand Việt', 
    '<p>Local Brand Việt Nam đang vươn mình trở thành biểu tượng của sự sáng tạo và cá nhân.</p>' + 
    '<b>1. Sự độc bản:</b> Mỗi thiết kế mang một thông điệp riêng, khẳng định cá tính.<br>' + 
    '<b>2. Chất lượng vải:</b> Sử dụng vải 100% Cotton định lượng dày dặn, in bền bỉ.<br>' + 
    '<b>3. Form dáng:</b> Cắt may dựa trên chỉ số hình thể người Việt, giúp tôn dáng cực tốt.<br><br>' + 
    '<center><b>Hãy cùng VennShop ủng hộ sự sáng tạo của người trẻ Việt!</b></center>', 
    'images/suchut.jpg')">
    Đọc thêm
</button>
    </div>
</div>


<!-- bài 3 -->

<div class="blog-card glass">
    <img src="images/ithonlanhieu.jpg">
    <div class="blog-content">
        <span style="color: #ff0055; font-size: 11px; font-weight: bold; text-transform: uppercase;">Minimalism</span>
        <h3>Ít hơn là nhiều hơn</h3>
        <p>Cách xây dựng tủ đồ tối giản cực kỳ sang trọng và không bao giờ lỗi mốt.</p>
        <button class="blog-btn" style="margin-top: 25px;" 
    onclick="openBlog('Minimalism: Ít hơn là nhiều hơn', 
    '<p>Phong cách Minimalism tập trung vào sự tinh tế và chất lượng thay vì số lượng.</p>' + 
    '<b>1. Bảng màu trung tính:</b> Trắng, đen, be là vũ khí tạo sự sạch sẽ, sang trọng.<br>' + 
    '<b>2. Chất liệu lên tiếng:</b> Vải cao cấp giúp những thiết kế đơn giản trở nên đẳng cấp.<br>' + 
    '<b>3. Sự linh hoạt:</b> Một món đồ có thể mặc đi học, đi chơi và đi làm hằng ngày.<br><br>' + 
    '<center><i>Đơn giản chính là đỉnh cao của sự sành điệu nhất</i></center>', 
    'images/ithonlanhieu.jpg')">
    Đọc thêm
</button>
    </div>
</div>

</div>

</div>
<!-- FEEDBACK -->

<div class="container glass review-section">
    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
        <h2>ĐÁNH GIÁ KHÁCH HÀNG</h2>
        <a href="ReviewController?action=viewAll" style="color: #00f0ff; text-decoration: none; font-size: 1.5rem; transition: 0.3s;">
            <i class="fa-solid fa-circle-arrow-right"></i>
        </a>
    </div>

    <div class="review-grid">
    <c:choose>
        <%-- TRƯỜNG HỢP 1: CÓ DỮ LIỆU --%>
        <c:when test="${not empty top3Reviews}">
            <c:forEach var="r" items="${top3Reviews}">
    <div class="review-card glass">
        <div class="review-top">
            <img src="images/${not empty r.userAvatar ? r.userAvatar : 'default-user.jpg'}" 
                 class="review-avatar" 
                 onerror="this.onerror=null; this.src='https://ui-avatars.com/api/?name=${r.userName}&background=random';">
            
            <div>
                <h4>${r.userName}</h4>
                <div class="stars">
                    <c:forEach begin="1" end="${r.stars}">⭐</c:forEach>
                </div>
                <small style="color: #00f0ff; font-size: 0.75rem;">
                    Phân loại: ${r.productName} | Size: ${r.size} | Màu: ${r.color}
                </small>
            </div>
        </div>
        
        <p style="margin-top: 10px;">${r.content}</p>
        
        <c:if test="${not empty r.image}">
            <div class="review-images">
                <img src="uploads/reviews/${r.image}" class="feedback-img" onclick="openLightbox(this.src)" onerror="this.style.display='none'">
            </div>
        </c:if>
    </div>
</c:forEach>
        </c:when>

        <%-- TRƯỜNG HỢP 2: CHƯA CÓ ĐÁNH GIÁ NÀO --%>
        <c:otherwise>
            <div class="glass" style="grid-column: 1 / -1; padding: 40px; text-align: center; border-radius: 20px; opacity: 0.6;">
                <div style="font-size: 3rem; margin-bottom: 15px; filter: drop-shadow(0 0 10px rgba(0,240,255,0.5));">
                    <i class="fa-solid fa-comments-slash"></i>
                </div>
                <h4 style="color: #fff; margin-bottom: 10px;">Chưa có đánh giá nào</h4>
                <p style="font-size: 0.9rem; color: rgba(255,255,255,0.5);">
                    Hãy là người đầu tiên mua hàng và để lại cảm nhận ní ơi!
                </p>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</div>


<!-- POPU CART SẢN PHẨM -->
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
<!-- POPU sale -->
<div id="saleListModal">
    <div class="sale-modal-content glass">
        <div class="close-sale" onclick="closeSale()">&times;</div>
        
        <div class="sale-modal-header">
            <h3 style="color: #00f0ff; margin: 0; font-size: 2rem; font-weight: 800;">🔥 FLASH SALE 30%</h3>
        </div>

        <div id="sale-items-list"></div>

        <div style="text-align: right; margin-top: 30px;">
            <button class="btn-close-bottom" onclick="closeSale()" style="background: transparent; border: 1px solid #444; color: #888; padding: 10px 20px; border-radius: 10px; cursor: pointer;">Đóng</button>
        </div>
    </div>
</div>

<!--opudocthem -->
<div id="blogModal">
    <div class="blog-modal-content">
       <button class="close-blog" onclick="closeBlog()">
    <span class="close-circle">&times;</span>
</button>
        <img id="modalBlogImg" src="" style="width:100%; height:350px; object-fit:cover; border-radius:20px; margin-bottom:25px;">
        <h2 id="modalBlogTitle" style="color:#00f0ff; font-size:2rem; margin-bottom:15px;"></h2>
        <div id="modalBlogBody" style="line-height:1.8; color:rgba(255,255,255,0.8); font-size:1.1rem;">
            </div>
    </div>
</div>

<!-- chat -->
<!-- Nút mở chat -->
<div id="lm-root">

  <!-- FAB -->
  <button id="lm-fab" onclick="lmToggle()">
  <div id="lm-fab-glow"></div> <span id="lm-fab-icon">✦</span> </button>

  <!-- POPUP -->
  <div id="lm-popup">
    <div id="lm-prism"></div>
    <div id="lm-toplight"></div>

    <!-- Header -->
    <div id="lm-hdr">
      <div id="lm-av">✦</div>
      <div id="lm-hinfo">
        <div id="lm-hinfo-name">Trợ lý của ní</div>
        <div id="lm-hinfo-sub">
          <span id="lm-dot"></span>
          Trợ lý thời trang · Online
        </div>
      </div>
      <button id="lm-close" onclick="lmToggle()">✕</button>
    </div>

    <!-- Category pills -->
    

    <!-- Messages -->
    <div id="lm-msgs">
      <div class="lm-date">Hôm nay</div>
      <div class="lm-msg lm-bot">
        <div class="lm-mav">✦</div>
        <div class="lm-bw">
          <div class="lm-bbl">
            Xin chào! Chào mừng đến với <strong>Lumière Style</strong> 🌸<br/>
            Tôi có thể giúp bạn tìm trang phục, tư vấn mix&amp;match hoặc kiểm tra đơn hàng. Bạn cần gì?
          </div>
          <span class="lm-time">Vừa xong</span>
        </div>
      </div>
    </div>

    <!-- Suggestions -->
    

    <!-- Input -->
    <div id="lm-input-area">
  <div id="lm-input-row">
    <input type="text" id="lm-txt"
      placeholder="Hỏi về trang phục, size, phong cách…"
      autocomplete="off"
      onkeydown="if(event.key==='Enter'){ event.preventDefault(); lmSend(); }"/>
    <button id="lm-send" onclick="lmSend()">➤</button>
  </div>
  <span id="lm-powered">Powered by <b>Lumière AI</b> · Phản hồi tức thì</span>
</div>
  </div><!-- /popup -->

</div><!-- /lm-root -->

<!-- FOOTER -->
<jsp:include page="footer.jsp"/>

<script src="script.js"></script>
</body>
</html>