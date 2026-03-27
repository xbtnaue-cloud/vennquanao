<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<jsp:include page="header.jsp"/>

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link rel="stylesheet" href="css/style.css">

<style>
/* Đảm bảo nền trang đồng bộ với header/footer tối màu */
body {
    background: #061f25;
    color: #fff;
    margin: 0;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
}

/* PAGE CONTAINER */
.ao-page {
    width: 1200px;
    max-width: 95%;
    margin: 0 auto;
    padding: 40px 0 80px 0; /* Đệm dưới để không dính footer fixed */
}

/* HERO LOOKBOOK - Glass Overlay */
.ao-hero {
    height: 380px;
    border-radius: 35px;
    background: url("img/lookbook.jpg") center/cover no-repeat;
    display: flex;
    align-items: center;
    padding-left: 60px;
    margin-bottom: 60px;
    position: relative;
    overflow: hidden;
    box-shadow: 0 20px 40px rgba(0,0,0,0.4);
}

/* Phủ một lớp kính mờ tối lên ảnh nền banner */
.ao-hero::after {
    content: "";
    position: absolute;
    inset: 0;
    background: rgba(0, 0, 0, 0.4);
    backdrop-filter: blur(5px);
}

/* Khối chữ trên Banner cũng là Liquid Glass */
.ao-hero-text {
    position: relative;
    z-index: 2;
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    padding: 40px 50px;
    border-radius: 25px;
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-top: 1px solid rgba(255, 255, 255, 0.4);
    border-left: 1px solid rgba(255, 255, 255, 0.4);
    box-shadow: 0 15px 35px rgba(0,0,0,0.2);
    transform: translateY(0);
    transition: 0.4s ease;
}

.ao-hero-text:hover {
    transform: scale(1.02);
    border-color: #00f0ff;
    box-shadow: 0 15px 35px rgba(0, 240, 255, 0.15), inset 0 0 20px rgba(0, 240, 255, 0.1);
}

.ao-hero-text h1 {
    font-size: 46px;
    margin-bottom: 10px;
    margin-top: 0;
    text-shadow: 0 0 15px rgba(255,255,255,0.4);
}

.ao-hero-text p {
    font-size: 18px;
    opacity: 0.9;
    color: #00f0ff;
    margin: 0;
    letter-spacing: 1px;
}

/* CATEGORY GLASS PILLS */
.ao-category {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 25px;
    margin-bottom: 60px;
}

.cat-card {
    height: 100px;
    border-radius: 25px;
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    border: 1px solid rgba(255, 255, 255, 0.15);
    border-top: 1px solid rgba(255, 255, 255, 0.3);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 20px;
    font-weight: bold;
    color: rgba(255,255,255,0.8);
    cursor: pointer;
    transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275); /* Nảy nhẹ */
    box-shadow: 0 10px 25px rgba(0,0,0,0.2);
}

.cat-card:hover {
    transform: translateY(-8px);
    background: rgba(255, 255, 255, 0.1);
    color: #00f0ff;
    border-color: #00f0ff;
    box-shadow: 0 15px 35px rgba(0, 240, 255, 0.2), inset 0 0 15px rgba(0, 240, 255, 0.1);
    text-shadow: 0 0 10px rgba(0, 240, 255, 0.5);
}

/* TITLE SECTION */
.section-title {
    margin-bottom: 30px;
    border-bottom: 1px solid rgba(255,255,255,0.1);
    padding-bottom: 15px;
}

.section-title h2 {
    font-size: 28px;
    margin: 0;
    text-transform: uppercase;
    letter-spacing: 2px;
    text-shadow: 0 2px 10px rgba(0,0,0,0.5);
}

/* PRODUCT GRID & CARDS */
.product-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 30px;
    margin-bottom: 60px;
}

.product-card {
    padding: 20px;
    border-radius: 30px;
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px);
    -webkit-backdrop-filter: blur(25px);
    border: 1px solid rgba(255, 255, 255, 0.15);
    border-top: 1px solid rgba(255, 255, 255, 0.3);
    border-left: 1px solid rgba(255, 255, 255, 0.3);
    text-align: center;
    transition: all 0.4s ease;
    box-shadow: 0 15px 35px rgba(0,0,0,0.2);
    display: flex;
    flex-direction: column;
}

.product-card:hover {
    transform: translateY(-10px);
    background: rgba(255, 255, 255, 0.08);
    border-color: rgba(255, 255, 255, 0.5);
    box-shadow: 0 20px 40px rgba(0,0,0,0.4), inset 0 0 20px rgba(255, 255, 255, 0.05);
}

.product-card img {
    width: 100%;
    height: 250px;
    object-fit: cover;
    border-radius: 20px;
    margin-bottom: 15px;
    transition: 0.4s ease;
}

.product-card:hover img {
    transform: scale(1.03); /* Ảnh hơi zoom nhẹ khi hover thẻ */
}

.product-card h3 {
    margin: 10px 0 5px 0;
    font-size: 18px;
    color: #fff;
}

.product-card p {
    font-size: 14px;
    color: rgba(255,255,255,0.6);
    margin: 0 0 15px 0;
}

.price {
    color: #00f0ff; /* Chuyển màu giá sang neon cho hợp tông */
    font-size: 22px;
    font-weight: bold;
    margin: auto 0 20px 0;
    text-shadow: 0 0 8px rgba(0, 240, 255, 0.3);
}

/* BUTTONS LIQUID GLASS */
.btn-group {
    display: flex;
    justify-content: space-between;
    gap: 12px;
}

.btn-glass {
    flex: 1;
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.2);
    padding: 12px 0;
    border-radius: 15px;
    color: #fff;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.3s ease;
    backdrop-filter: blur(10px);
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
}

/* Hover Nút Thêm Giỏ (Neon Xanh) */
.btn-cart:hover {
    background: rgba(0, 240, 255, 0.1);
    border-color: #00f0ff;
    color: #00f0ff;
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.3);
    transform: translateY(-2px);
}

/* Hover Nút Mua Ngay (Neon Hồng/Cam) */
.btn-buy:hover {
    background: rgba(255, 0, 127, 0.1);
    border-color: #ff007f;
    color: #ff007f;
    box-shadow: 0 0 15px rgba(255, 0, 127, 0.3);
    transform: translateY(-2px);
}

/* STYLE BANNER GLASS */
.style-banner {
    height: 280px;
    border-radius: 35px;
    background: url("img/style.jpg") center/cover;
    display: flex;
    align-items: center;
    justify-content: center;
    margin-bottom: 60px;
    position: relative;
    overflow: hidden;
    box-shadow: 0 20px 40px rgba(0,0,0,0.4);
}

.style-banner::after {
    content: "";
    position: absolute;
    inset: 0;
    background: rgba(0, 0, 0, 0.5);
    backdrop-filter: blur(8px);
}

.style-banner h2 {
    position: relative;
    z-index: 2;
    font-size: 42px;
    letter-spacing: 3px;
    color: #fff;
    text-shadow: 0 0 20px #00f0ff, 0 0 40px #00f0ff; /* Glow siêu sáng */
    padding: 20px 50px;
    border: 1px solid rgba(255,255,255,0.3);
    border-radius: 20px;
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(10px);
    transition: 0.4s ease;
}

.style-banner h2:hover {
    transform: scale(1.05);
    background: rgba(255,255,255,0.1);
}
html, body{
    overflow-y: scroll; 
    scrollbar-width: none;
}

html::-webkit-scrollbar{
    width: 0px;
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

<div class="ao-page">

    <div class="ao-hero">
        <div class="ao-hero-text">
            <h1>ÁO NAM STREETWEAR</h1>
            <p>Bộ sưu tập áo mới nhất 2026</p>
        </div>
    </div>

    <div class="ao-category">
    <div class="cat-card active-filter" onclick="filterAo('hoodie', this)"><i class="fas fa-tshirt"></i> &nbsp;Hoodie</div>
    <div class="cat-card" onclick="filterAo('t-shirt', this)"><i class="fas fa-tshirt"></i> &nbsp;Áo Thun</div>
    <div class="cat-card" onclick="filterAo('polo', this)"><i class="fas fa-user-tie"></i> &nbsp;Polo</div>
    <div class="cat-card" onclick="filterAo('jacket', this)"><i class="fas fa-vest"></i> &nbsp;Áo Khoác</div>
</div>

    <div class="section-title">
        <h2>Trending</h2>
    </div>
    
    <div class="product-grid">
        <div class="product-card trending-card" data-id="17" data-cat="hoodie">
    <img src="images/aothunbasic.jpg" alt="Áo Hoodie Basic">
    
    <h3>Áo Hoodie Basic</h3>
    <p>Form rộng streetwear</p>
    <div class="price">299.000đ</div>

    <div class="btn-group">
        <button class="btn-glass btn-cart" 
            onclick="openModal('cart', 17, 'Áo Hoodie Basic', '299.000đ', 'images/aothunbasic.jpg')">
            <i class="fas fa-cart-plus"></i> Thêm giỏ
        </button>
        
        <button class="btn-glass btn-buy" 
            onclick="openModal('buy', 17, 'Áo Hoodie Basic', '299.000đ', 'images/aothunbasic.jpg')">
            <i class="fas fa-bolt"></i> Mua ngay
        </button>
    </div>
</div>

<div class="product-card trending-card" data-id="37" data-cat="t-shirt">
    <img src="images/aothunoversize.jpg" alt="Áo Thun Oversize">
    
    <h3>Áo Thun Oversize</h3>
    <p>Cotton thoáng mát</p>
    <div class="price">199.000đ</div>

    <div class="btn-group">
        <button class="btn-glass btn-cart" 
            onclick="openModal('cart', 37, 'Áo Thun Oversize', '199.000đ', 'img/aothunoversize.jpg', 'Cotton thoáng mát')">
            <i class="fas fa-cart-plus"></i> Thêm giỏ
        </button>
        
        <button class="btn-glass btn-buy" 
            onclick="openModal('buy', 37, 'Áo Thun Oversize', '199.000đ', 'img/aothunoversize.jpg', 'Cotton thoáng mát')">
            <i class="fas fa-bolt"></i> Mua ngay
        </button>
    </div>
</div>
        </div>

    <div class="style-banner">
        <h2>STYLE YOUR STREET LOOK</h2>
    </div>

    <div class="section-title">
        <h2>Sản phẩm mới</h2>
    </div>
    
    <div class="product-grid">
       <div class="product-card glass product-item new-product-card" data-id="58" data-category="ao-thun">
    <div class="new-badge">NEW</div>
    
    <img src="images/aopolotaidai.jpg" alt="Áo Polo Basic">
    
    <h3>Áo Polo Basic</h3>
    <p>Phong cách trẻ trung</p>
    <div class="price">259.000đ</div>

    <div class="btn-group">
        <button class="btn-glass btn-cart" 
            onclick="openModal('cart', 58, 'Áo Polo Basic', '259.000đ', 'img/aopolotaidai.jpg', 'Phong cách trẻ trung')">
            <i class="fas fa-cart-plus"></i> Thêm giỏ
        </button>
        
        <button class="btn-glass btn-buy" 
            onclick="openModal('buy', 58, 'Áo Polo Basic', '259.000đ', 'img/aopolotaidai.jpg', 'Phong cách trẻ trung')">
            <i class="fas fa-bolt"></i> Mua ngay
        </button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-id="55" data-category="ao-thun">
    <div class="new-badge">NEW</div>
    
    <img src="images/aothunacid.jpg" alt="Áo Thun Acid Wash">
    
    <h3>Áo Thun Acid Wash</h3>
    <p>Hiệu ứng loang màu độc bản, 100% cotton định lượng 250gsm.</p>
    <div class="price">280.000đ</div>

    <div class="btn-group">
        <button class="btn-glass btn-cart" onclick="openModal('cart', 55)">
            <i class="fas fa-cart-plus"></i> Thêm giỏ
        </button>
        
        <button class="btn-glass btn-buy" onclick="openModal('buy', 55)">
            <i class="fas fa-bolt"></i> Mua ngay
        </button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-id="59" data-category="hoodie">
    <div class="new-badge">NEW</div>
    
    <img src="images/aohoodiezip.jpg" alt="Áo Hoodie Zip Cyber">
    
    <h3>Áo Hoodie Zip Cyber</h3>
    <p>Đẹp quá đi thôi, mua ngay! Thiết kế tương lai, chất liệu cao cấp.</p>
    <div class="price">450.000đ</div>

    <div class="btn-group">
        <button class="btn-glass btn-cart" onclick="openModal('cart', 40)">
            <i class="fas fa-cart-plus"></i> Thêm giỏ
        </button>
        
        <button class="btn-glass btn-buy" onclick="openModal('buy', 40)">
            <i class="fas fa-bolt"></i> Mua ngay
        </button>
    </div>
</div>

    </div>



</div>

<div id="productPopup" class="modal" style="display: none; position: fixed; z-index: 10000; left: 0; top: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.85); backdrop-filter: blur(10px); justify-content: center; align-items: center;">
    <div class="modal-content glass" style="background: rgba(255, 255, 255, 0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 30px; padding: 40px; width: 850px; max-width: 90%; color: white; position: relative; display: flex; gap: 30px; align-items: flex-start;">
        
        <span class="close-modal" onclick="closePopup()" style="position: absolute; top: 20px; right: 25px; font-size: 30px; cursor: pointer; color: #888;">&times;</span>

        <div style="flex: 1;">
            <img id="modal-img" src="" style="width: 100%; border-radius: 20px; object-fit: cover; box-shadow: 0 10px 30px rgba(0,0,0,0.5);">
        </div>

        <div style="flex: 1.2; text-align: left;">
            <h2 id="modal-title" style="font-size: 2.2rem; margin: 0 0 10px 0; font-weight: 800; color: #fff;"></h2>
            <h3 id="modal-price" style="font-size: 1.8rem; color: #00f0ff; margin-bottom: 20px;"></h3>
            
            <p style="font-weight: bold; margin-bottom: 5px;">Mô tả sản phẩm:</p>
            <p id="modal-desc" style="color: rgba(255,255,255,0.6); line-height: 1.6; margin-bottom: 25px; border-bottom: 1px solid rgba(255,255,255,0.1); padding-bottom: 15px;"></p>

            <div style="display: flex; gap: 20px; margin-bottom: 30px; align-items: flex-end;">
                
                <div style="flex: 1;">
                    <label style="display: block; margin-bottom: 8px; font-weight: 600; font-size: 0.9rem;">Chọn Màu:</label>
                    <select id="modal-color" style="width: 100%; padding: 12px; border-radius: 12px; background: rgba(255,255,255,0.1); border: 1px solid rgba(255,255,255,0.2); color: white; outline: none; cursor: pointer;">
                        <option value="Đen Classic" style="background: #111;">Đen Classic</option>
                        <option value="Trắng" style="background: #111;">Trắng</option>
                        <option value="Xám" style="background: #111;">Xám</option>
                    </select>
                </div>

                <div style="flex: 1;">
                    <label style="display: block; margin-bottom: 8px; font-weight: 600; font-size: 0.9rem;">Chọn Size:</label>
                    <select id="modal-size" style="width: 100%; padding: 12px; border-radius: 12px; background: rgba(255,255,255,0.1); border: 1px solid rgba(255,255,255,0.2); color: white; outline: none; cursor: pointer;">
                        <option value="S" style="background: #111;">S</option>
                        <option value="M" style="background: #111;">M</option>
                        <option value="L" style="background: #111;">L</option>
                        <option value="XL" style="background: #111;">XL</option>
                    </select>
                </div>

                <div style="flex: 1;">
                    <label style="display: block; margin-bottom: 8px; font-weight: 600; font-size: 0.9rem;">Số lượng:</label>
                    <input type="number" id="modal-qty" value="1" min="1" style="width: 100%; padding: 12px; border-radius: 12px; background: rgba(255,255,255,0.1); border: 1px solid rgba(255,255,255,0.2); color: white; text-align: center; outline: none;">
                </div>

            </div>
            <div id="modal-action-footer">
                </div>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp"/>
<script src="script.js"></script>
<script>
function filterAo(category, el) {
    // 1. Xử lý sáng nút danh mục (Giữ nguyên)
    const buttons = document.querySelectorAll('.cat-card');
    buttons.forEach(btn => btn.classList.remove('active-filter'));
    if (el) el.classList.add('active-filter');

    // 2. Xử lý lọc
    const cards = document.querySelectorAll('.product-card');
    
    cards.forEach(card => {
        // KIỂM TRA: Nếu card này có chứa class 'new-product-card' thì CHẤP NHẬN cho hiện luôn
        const isNewProduct = card.classList.contains('new-product-card');
        
        const cardCat = card.getAttribute('data-cat'); 
        
        // Sửa điều kiện: Hiện nếu (đúng category) HOẶC (là hàng ALL) HOẶC (là hàng NEW)
        if (category === 'all' || cardCat === category || isNewProduct) {
            card.style.display = "flex";
            card.style.animation = "none";
            card.offsetHeight; 
            card.style.animation = "flyIn 0.4s ease forwards";
        } else {
            card.style.display = "none";
        }
    });
}
</script>