<%@ page contentType="text/html;charset=UTF-8" %>
<jsp:include page="header.jsp"/>

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link rel="stylesheet" href="css/style.css">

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
    background: url("images/banner-quan.jpg") center/cover no-repeat, 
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

.banner::after {
    content: "";
    position: absolute;
    inset: 0;
    background: rgba(0, 0, 0, 0.4);
    backdrop-filter: blur(5px);
    z-index: 1;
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
    gap: 15px;
    margin-bottom: 30px; /* Khoảng cách đã được thu hẹp */
}
/* Khôi phục lại khung cho từng nút bấm */
.cat-item {
    padding: 12px 30px;
    border-radius: 30px;
    background: rgba(255, 255, 255, 0.05); /* Nền kính mờ */
    backdrop-filter: blur(15px);
    border: 1px solid rgba(255, 255, 255, 0.15); /* Viền khung ban đầu */
    color: rgba(255,255,255,0.8);
    font-size: 16px;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.4s ease;
    box-shadow: 0 5px 15px rgba(0,0,0,0.2);
    display: flex;
    align-items: center;
    gap: 8px;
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
    grid-template-columns: repeat(3, 1fr);
    gap: 35px;
    margin-bottom: 80px;
}

/* CARD SẢN PHẨM */
.card {
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px);
    -webkit-backdrop-filter: blur(25px);
    border-radius: 30px;
    padding: 20px;
    border: 1px solid rgba(255, 255, 255, 0.15);
    border-top: 1px solid rgba(255, 255, 255, 0.3);
    border-left: 1px solid rgba(255, 255, 255, 0.3);
    transition: all 0.4s ease;
    display: flex;
    flex-direction: column;
    align-items: center;
    box-shadow: 0 15px 35px rgba(0,0,0,0.2);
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
    height: 280px;
    border-radius: 20px;
    overflow: hidden;
    margin-bottom: 15px;
    position: relative;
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
    margin: 10px 0 5px 0;
    font-size: 20px;
}

.card p {
    font-size: 14px;
    color: rgba(255,255,255,0.6);
    margin: 0;
}

.price {
    font-size: 22px;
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
.collection {
    text-align: center;
    margin-bottom: 40px;
}

.collection h2 {
    font-size: 32px;
    letter-spacing: 2px;
    margin-bottom: 40px;
    text-shadow: 0 2px 10px rgba(0,0,0,0.5);
}

/* THẺ SẢN PHẨM LỚN (BIG PRODUCT) */
.big-product {
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px);
    -webkit-backdrop-filter: blur(25px);
    border-radius: 35px;
    padding: 30px;
    border: 1px solid rgba(255, 255, 255, 0.15);
    border-top: 1px solid rgba(255, 255, 255, 0.3);
    border-left: 1px solid rgba(255, 255, 255, 0.3);
    display: flex;
    gap: 50px;
    align-items: center;
    box-shadow: 0 20px 45px rgba(0,0,0,0.3);
    transition: 0.4s ease;
    text-align: left;
}

.big-product:hover {
    transform: translateY(-8px);
    border-color: rgba(255, 255, 255, 0.4);
    box-shadow: 0 25px 50px rgba(0,0,0,0.4), inset 0 0 20px rgba(255, 255, 255, 0.05);
}

.big-product img {
    width: 350px;
    height: 350px;
    object-fit: cover;
    border-radius: 25px;
    transition: 0.5s ease;
}

.big-product:hover img {
    transform: scale(1.03);
}

.big-product-info h3 {
    font-size: 36px;
    margin: 0 0 15px 0;
    text-shadow: 0 0 10px rgba(255,255,255,0.2);
}

.big-product-info p {
    font-size: 18px;
    color: rgba(255,255,255,0.7);
    margin-bottom: 25px;
}

.big-product-info .price {
    font-size: 32px;
    margin-bottom: 30px;
}

.big-product-info .buttons {
    width: auto;
}

.big-product-info .btn {
    padding: 12px 25px;
    font-size: 16px;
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

    <div class="products">
    <div class="card trending-card" data-cat="jeans">
    <div class="image-box"><img src="images/quan1.jpg" alt="Quần Jeans Basic"></div>
    <h3>Quần Jeans Basic</h3>
    <p>Phong cách trẻ trung</p>
    <div class="price">450.000đ</div>
    <div class="buttons">
        <button class="btn btn-detail" 
            onclick="openModal('buy', 'Quần Jeans Basic', '450.000đ', 'images/quan1.jpg', 'Phong cách trẻ trung')">
            <i class="fa-solid fa-bolt"></i> Mua ngay
        </button>
        <button class="btn btn-cart" 
            onclick="openModal('cart', 'Quần Jeans Basic', '450.000đ', 'images/quan1.jpg', 'Phong cách trẻ trung')">
            <i class="fas fa-cart-plus"></i> Thêm giỏ
        </button>
    </div>
</div>

<div class="card trending-card" data-cat="kaki">
    <div class="image-box"><img src="images/quan2.jpg" alt="Quần Kaki"></div>
    <h3>Quần Kaki Túi Hộp</h3>
    <p>Streetwear phá cách</p>
    <div class="price">480.000đ</div>
    <div class="buttons">
        <button class="btn btn-detail" 
            onclick="openModal('buy', 'Quần Kaki Túi Hộp', '480.000đ', 'images/quan2.jpg', 'Streetwear phá cách')">
            <i class="fa-solid fa-bolt"></i> Mua ngay
        </button>
        <button class="btn btn-cart" 
            onclick="openModal('cart', 'Quần Kaki Túi Hộp', '480.000đ', 'images/quan2.jpg', 'Streetwear phá cách')">
            <i class="fas fa-cart-plus"></i> Thêm giỏ
        </button>
    </div>
</div>

<div class="card trending-card" data-cat="short">
    <div class="image-box"><img src="images/quan3.jpg" alt="Quần Short"></div>
    <h3>Quần Short Nỉ</h3>
    <p>Mùa hè năng động</p>
    <div class="price">250.000đ</div>
    <div class="buttons">
        <button class="btn btn-detail" 
            onclick="openModal('buy', 'Quần Short Nỉ', '250.000đ', 'images/quan3.jpg', 'Mùa hè năng động')">
            <i class="fa-solid fa-bolt"></i> Mua ngay
        </button>
        <button class="btn btn-cart" 
            onclick="openModal('cart', 'Quần Short Nỉ', '250.000đ', 'images/quan3.jpg', 'Mùa hè năng động')">
            <i class="fas fa-cart-plus"></i> Thêm giỏ
        </button>
    </div>
</div>
    </div>

    <div class="collection">
        <h2>NEW COLLECTION</h2>
        <div class="big-product trending-card">
    <img src="images/quan4.jpg" alt="Quần ống rộng">
    <div class="big-product-info">
        <h3>Quần Ống Rộng Streetwear</h3>
        <p>Thiết kế mới 2025 form rộng cực hot. Chất liệu cao cấp mang lại sự thoải mái tuyệt đối cho mọi hoạt động trong ngày.</p>
        <div class="price">520.000đ</div>
        <div class="buttons">
            <button class="btn btn-detail" 
                onclick="openModal('buy', 'Quần Ống Rộng Streetwear', '520.000đ', 'images/quan4.jpg', 'Thiết kế mới 2025 form rộng cực hot. Chất liệu cao cấp mang lại sự thoải mái tuyệt đối.')">
                <i class="fa-solid fa-bolt"></i> Mua ngay
            </button>
            
            <button class="btn btn-cart" 
                onclick="openModal('cart', 'Quần Ống Rộng Streetwear', '520.000đ', 'images/quan4.jpg', 'Thiết kế mới 2025 form rộng cực hot. Chất liệu cao cấp mang lại sự thoải mái tuyệt đối.')">
                <i class="fas fa-cart-plus"></i> Thêm vào giỏ
            </button>
        </div>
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