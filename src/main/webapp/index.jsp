<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>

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

<div class="container glass category products">
    <h2>Danh mục mua sắm</h2> 
    
    <div class="category-box">
    <div class="category-item" onclick="filterByCategory('all')" style="cursor:pointer">
        <i class="fas fa-th-large"></i> <span class="category-name">Tất cả</span>
    </div>
    
    <div class="category-item" onclick="filterByCategory('ao-thun')" style="cursor:pointer">
        <i class="fas fa-tshirt"></i> <span class="category-name">Áo thun</span>
    </div>
    
    <div class="category-item" onclick="filterByCategory('hoodie')" style="cursor:pointer">
        <i class="fas fa-ghost"></i> <span class="category-name">Áo hoodie</span>
    </div>
    
    <div class="category-item" onclick="filterByCategory('jeans')" style="cursor:pointer">
        <i class="fas fa-grip-lines-vertical"></i> <span class="category-name">Quần jeans</span>
    </div>
    
    <div class="category-item" onclick="filterByCategory('ong-rong')" style="cursor:pointer">
        <i class="fas fa-arrows-alt-v"></i> <span class="category-name">Quần ống rộng</span>
    </div>
    
    <div class="category-item" onclick="filterByCategory('phu-kien')" style="cursor:pointer">
        <i class="fas fa-hat-cowboy"></i> <span class="category-name">Phụ kiện</span>
    </div>
</div>

    <div class="product-grid">
        <%-- Giả sử bạn đang dùng vòng lặp để lấy sản phẩm từ Database --%>
<div class="product-card glass product-item" data-category="ao-thun">
    <img src="images/aothunbasic.jpg">
    <div class="product-title">Áo Thun Basic</div>
    <div class="price">180.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 17)">
            <i class="fa-solid fa-eye"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 17)">
            <i class="fa-solid fa-bolt"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 17)">
            <i class="fa-solid fa-cart-plus"></i>
        </button>
    </div>
</div>
    </div>
</div>

<!-- SẢN PHẨM NỔI BẬT -->

<div class="container glass products">
    <h2>SẢN PHẨM NỔI BẬT</h2>

    <div class="product-grid">
        <div class="product-card glass featured-card">
            
            <img src="img/somi.jpg">

            <div class="product-title">Áo Sơ Mi</div>

            <div class="product-desc">
                Áo sơ mi nam lịch lãm dễ phối đồ.
            </div>

            <div class="price featured-price">300.000đ</div>

            <div class="product-buttons">
                <button class="btn-buy" title="Mua ngay"><i class="fa-solid fa-bag-shopping"></i></button>
                <button class="btn-cart" title="Thêm vào giỏ"><i class="fa-solid fa-cart-plus"></i></button>
                <button class="btn-detail" title="Xem chi tiết"><i class="fa-solid fa-eye"></i></button>
            </div>
        </div>
    </div>
</div>

<!-- SẢN PHẨM MỚI -->

<div class="container glass products" style="margin-top:40px;">

<h2>SẢN PHẨM MỚI</h2>
<div class="product-filter">
    <button class="filter-item active" onclick="filterByCategory('all')">Tất cả</button>
    <button class="filter-item" onclick="filterByCategory('ao-thun')">Áo thun basic</button>
    <button class="filter-item" onclick="filterByCategory('jeans')">Quần jeans rách</button>
    <button class="filter-item" onclick="filterByCategory('bomber')">Áo khoác bomber</button>
</div>
<div class="product-grid">

<!-- sản phẩm 4 -->

<div class="product-card glass product-item new-product-card" data-category="ao-thun">
    <div class="new-badge">NEW</div>

    <img src="img/sweater.jpg">

    <div class="product-title">Áo Sweater</div>
    
    <div class="product-desc">
        Sản phẩm mới nhất trong bộ sưu tập 2026.
    </div>

    <div class="price" style="color: #00ff88 !important;">320.000đ</div>

    <div class="product-buttons">
        <button class="btn-detail" title="Xem chi tiết"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" title="Mua ngay"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" title="Thêm giỏ"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

</div>

</div>

<!-- BÁN CHẠY -->

<div class="container glass list-section products">
    <h2>SẢN PHẨM BÁN CHẠY 🔥</h2>

    <div class="product-grid">
        <div class="product-card glass hot-card" data-category="ong-rong">
            
            <div class="hot-badge">🔥 HOT</div>

            <img src="img/quanongrong.jpg" style="border-radius: 20px;">

            <div class="product-title" style="margin-top: 15px;">Quần Ống Rộng</div>

            <div class="product-desc">
                Quần ống rộng phong cách streetwear độc quyền.
            </div>

            <div class="price hot-price">280.000đ</div>

            <div class="product-buttons">
                <button class="btn-detail" title="Xem chi tiết"><i class="fa-solid fa-eye"></i></button>
                <button class="btn-buy" title="Mua ngay" style="background: #ff0055; border: none; color: #fff;">
                    <i class="fa-solid fa-bolt"></i>
                </button>
                <button class="btn-cart" title="Thêm giỏ"><i class="fa-solid fa-cart-plus"></i></button>
            </div>
        </div>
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

<h2>ĐÁNH GIÁ KHÁCH HÀNG</h2>

<div class="review-grid">

<!-- review 1 -->

<div class="review-card glass">

<div class="review-top">

<img src="img/user1.jpg" class="review-avatar">

<div>

<h4>Nguyễn Minh</h4>

<div class="stars">⭐⭐⭐⭐⭐</div>

</div>

</div>

<p>
Áo rất đẹp, vải mát và form chuẩn. 
Giao hàng nhanh và đóng gói cẩn thận.
</p>

</div>


<!-- review 2 -->

<div class="review-card glass">

<div class="review-top">

<img src="img/user2.jpg" class="review-avatar">

<div>

<h4>Trần Hoàng</h4>

<div class="stars">⭐⭐⭐⭐⭐</div>

</div>

</div>

<p>
Quần chất lượng tốt, mặc rất thoải mái. 
Shop tư vấn rất nhiệt tình.
</p>

</div>


<!-- review 3 -->

<div class="review-card glass">

<div class="review-top">

<img src="img/user3.jpg" class="review-avatar">

<div>

<h4>Lê Tuấn</h4>

<div class="stars">⭐⭐⭐⭐⭐</div>

</div>

</div>

<p>
Sản phẩm giống hình, chất vải tốt. 
Sẽ tiếp tục ủng hộ shop.
</p>

</div>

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
<!-- FOOTER -->
<jsp:include page="footer.jsp"/>

<script src="script.js"></script>
</body>
</html>
