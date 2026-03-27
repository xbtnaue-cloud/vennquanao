<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Sản phẩm | VennShop</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">

<style>
/* =======================================================
   NỀN TRANG ĐỒNG BỘ TỐI SÂU
======================================================= */
body {
    background-color: #061f25; /* Nền xanh đen đồng bộ với trang Quần/Áo */
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    color: #ffffff;
    margin: 0;
    overflow-x: hidden;
    padding-bottom: 120px; /* Đệm dưới cho Footer */
}

/* =======================================================
   BỐ CỤC CHUNG
======================================================= */
.product-page {
    width: 1250px;
    max-width: 95%;
    margin: 40px auto 0 auto;
}

/* =======================================================
   BANNER KHUYẾN MÃI (LIQUID GLASS GLOW)
======================================================= */
.sale-banner {
    margin-bottom: 30px;
    padding: 25px 30px;
    border-radius: 30px;
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px);
    -webkit-backdrop-filter: blur(25px);
    border: 1px solid rgba(255, 255, 255, 0.15);
    border-top: 1px solid rgba(255, 255, 255, 0.4);
    box-shadow: 0 15px 35px rgba(0,0,0,0.2), inset 0 0 15px rgba(255,0,127,0.1);
    text-align: center;
    position: relative;
    overflow: hidden;
}

/* Viền phát sáng lướt qua Banner */
.sale-banner::before {
    content: '';
    position: absolute;
    top: -50%; left: -50%; width: 200%; height: 200%;
    background: conic-gradient(transparent, transparent, transparent, #ff007f);
    animation: animateBorder 4s linear infinite;
    z-index: 1;
    opacity: 0.15;
}
@keyframes animateBorder { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }

.sale-banner h2 {
    position: relative; z-index: 2; margin: 0;
    font-size: 32px; letter-spacing: 2px;
    text-shadow: 0 0 15px rgba(255, 0, 127, 0.6);
    color: #fff;
}
.sale-banner p {
    position: relative; z-index: 2; margin: 5px 0 0 0;
    font-size: 16px; color: #00f0ff; letter-spacing: 1px;
}

/* =======================================================
   THANH TIÊU ĐỀ & SẮP XẾP
======================================================= */
.product-top {
    display: flex; justify-content: space-between; align-items: center;
    margin-bottom: 30px;
    border-bottom: 1px solid rgba(255,255,255,0.1);
    padding-bottom: 15px;
}

.product-top h2 { margin: 0; font-size: 26px; text-shadow: 0 2px 5px rgba(0,0,0,0.5); }

.sort-box {
    padding: 10px 20px;
    border-radius: 18px;
    background: rgba(255, 255, 255, 0.08);
    backdrop-filter: blur(10px);
    border: 1px solid rgba(255, 255, 255, 0.2);
    color: white; font-size: 14px;
    outline: none; cursor: pointer;
    transition: 0.3s; font-family: inherit;
}
.sort-box:hover { background: rgba(255, 255, 255, 0.15); border-color: #00f0ff; }
.sort-box option { background: #0b3b44; color: white; } 

/* =======================================================
   BỐ CỤC CHIA CỘT (SIDEBAR + GRID)
======================================================= */
.product-layout { display: flex; gap: 40px; align-items: flex-start;  position: relative; }

/* =======================================================
   BỘ LỌC (SIDEBAR - LIQUID GLASS)
======================================================= */
.filter {
    width: 270px;
    flex-shrink: 0;

    padding: 25px;
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px);
    border-radius: 25px;

    border: 1px solid rgba(255, 255, 255, 0.15);

    /* FIX CHÍNH */
    position: sticky;
    top: 110px;
    bottom: 20px; /* thêm dòng này để chặn dưới */
    height: fit-content;
}

.filter h2 { margin: 0 0 20px 0; font-size: 22px; border-bottom: 1px solid rgba(255,255,255,0.1); padding-bottom: 15px; }

.filter-group { margin-bottom: 15px; border-bottom: 1px solid rgba(255,255,255,0.05); padding-bottom: 10px; }
.filter-group:last-child { border-bottom: none; }

.filter-title {
    display: flex; justify-content: space-between; align-items: center;
    font-weight: 600; font-size: 16px; cursor: pointer; padding: 10px 0;
    color: rgba(255,255,255,0.9); transition: 0.3s;
}
.filter-title:hover { color: #00f0ff; }
.filter-title i { font-size: 12px; transition: transform 0.3s; }

.filter-content {
    max-height: 500px; 
    overflow: hidden; transition: max-height 0.4s ease, margin 0.4s ease;
    margin-bottom: 10px;
}
.filter-content.hide { max-height: 0; margin-bottom: 0; }

.filter-content label {
    display: flex; align-items: center; gap: 10px; margin: 10px 0;
    font-size: 14px; cursor: pointer; color: rgba(255,255,255,0.7); transition: 0.3s;
}
.filter-content label:hover { color: #fff; }
.filter-content input[type="checkbox"] { accent-color: #00f0ff; cursor: pointer; width: 16px; height: 16px; }

.price-box { display: flex; flex-direction: column; gap: 10px; margin-top: 5px; }
.price-box input[type="range"] { accent-color: #00f0ff; cursor: pointer; }
.price-labels { display: flex; justify-content: space-between; font-size: 14px; color: #00f0ff; font-weight: bold;}

.color-grid, .size-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; margin-top: 5px; }

.color-item, .size-item {
    text-align: center; padding: 8px 5px; border-radius: 12px;
    background: rgba(255, 255, 255, 0.08); border: 1px solid rgba(255, 255, 255, 0.15);
    cursor: pointer; font-size: 13px; font-weight: 600; color: rgba(255,255,255,0.8);
    transition: all 0.3s ease;
}
.color-item:hover, .size-item:hover { background: rgba(255,255,255,0.15); color: #fff; transform: translateY(-2px); box-shadow: 0 5px 10px rgba(0,0,0,0.2); }
.color-item.active, .size-item.active { background: rgba(0, 240, 255, 0.15); border-color: #00f0ff; color: #00f0ff; box-shadow: 0 0 10px rgba(0, 240, 255, 0.3); }

/* =======================================================
   LƯỚI SẢN PHẨM & CARD
======================================================= */
.product-list { flex: 1; display: grid; grid-template-columns: repeat(3, 1fr); gap: 30px; }

.product-card {
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px); -webkit-backdrop-filter: blur(25px);
    border-radius: 25px; padding: 20px;
    border: 1px solid rgba(255, 255, 255, 0.15);
    border-top: 1px solid rgba(255, 255, 255, 0.3); border-left: 1px solid rgba(255, 255, 255, 0.3);
    text-align: center; transition: all 0.4s ease; box-shadow: 0 15px 35px rgba(0,0,0,0.2);
    display: flex; flex-direction: column;
}

.product-card:hover { transform: translateY(-10px); background: rgba(255, 255, 255, 0.08); border-color: rgba(255, 255, 255, 0.4); box-shadow: 0 20px 40px rgba(0,0,0,0.4); }

/* Khung ảnh fix lỗi hiển thị khi chưa có ảnh */
.product-img { 
    width: 100%;
    height: 220px; 
    border-radius: 18px; 
    overflow: hidden; 
    margin-bottom: 15px; 
    background: rgba(255, 255, 255, 0.05); 
    border: 1px solid rgba(255, 255, 255, 0.15);
    display: flex;
    align-items: center;
    justify-content: center;
}
.product-img img { 
    width: 100%; height: 100%; object-fit: cover; transition: 0.5s ease; 
    color: rgba(255,255,255,0.5); font-size: 14px;
}
.product-card:hover img { transform: scale(1.05); }

.product-title { font-size: 18px; font-weight: bold; margin: 10px 0 5px 0; color: #fff; }
.product-desc { font-size: 14px; color: rgba(255,255,255,0.6); margin-bottom: 15px; }
.product-price { font-size: 22px; color: #00f0ff; font-weight: bold; margin: auto 0 20px 0; text-shadow: 0 0 8px rgba(0,240,255,0.3); }

/* Nút bấm Neon Kính */
.product-buttons { display: flex; justify-content: center; gap: 8px; flex-wrap: wrap; }
.product-buttons button {
    flex: 1; padding: 10px 5px; border-radius: 12px;
    border: 1px solid rgba(255, 255, 255, 0.2); background: rgba(255, 255, 255, 0.05);
    color: white; cursor: pointer; font-size: 13px; font-weight: 600;
    transition: all 0.3s ease; display: flex; align-items: center; justify-content: center; gap: 5px;
}

.btn-detail:hover { background: rgba(0, 240, 255, 0.1); border-color: #00f0ff; color: #00f0ff; box-shadow: 0 0 15px rgba(0, 240, 255, 0.3); }
.btn-cart:hover { background: rgba(255, 59, 48, 0.1); border-color: #ff3b30; color: #ff3b30; box-shadow: 0 0 15px rgba(255, 59, 48, 0.3); }
.btn-buy:hover { background: rgba(255, 159, 28, 0.1); border-color: #ff9f1c; color: #ff9f1c; box-shadow: 0 0 15px rgba(255, 159, 28, 0.3); }

/* =======================================================
   PHÂN TRANG (PAGINATION)
======================================================= */
.pagination { display: flex; justify-content: center; gap: 10px; margin-top: 60px; }

.page-item {
    width: 40px; height: 40px; display: flex; align-items: center; justify-content: center;
    border-radius: 50%; background: rgba(255, 255, 255, 0.08);
    border: 1px solid rgba(255, 255, 255, 0.2);
    cursor: pointer; font-weight: 600; transition: 0.3s; color: rgba(255,255,255,0.8);
}

/* Hiệu ứng khi di chuột vào (Hover) */
.page-item:hover { 
    background: rgba(0, 240, 255, 0.1); /* Thêm chút nền xanh mờ */
    border-color: #00f0ff; /* Viền sáng xanh */
    color: #00f0ff; /* Chữ sáng xanh */
    transform: translateY(-3px); 
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.5); /* Tỏa sáng Neon */
}

/* Hiệu ứng khi đang ở trang đó (Active) */
.page-item.active { 
    background: rgba(0, 240, 255, 0.2); 
    border-color: #00f0ff; 
    color: #00f0ff; 
    box-shadow: 0 0 20px rgba(0, 240, 255, 0.6); 
}

/* Responsive */
@media (max-width: 900px) {
    .product-layout { flex-direction: column; }
    .filter { width: 100%; position: static; }
    .product-list { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 600px) {
    .product-list { grid-template-columns: 1fr; }
}
html, body{
    overflow-y: scroll; 
    scrollbar-width: none;
}

html::-webkit-scrollbar{
    width: 0px;
}

#saleListModal {
    display: none;
    position: fixed;
    z-index: 99999 !important;
    left: 0; top: 0;
    width: 100%; height: 100%;
    
    /* SỬA DÒNG NÀY: Dùng màu cực trong suốt */
    background: rgba(0, 0, 0, 0.2) !important; 
    
    /* ÉP HIỆU ỨNG KÍNH MỜ */
    backdrop-filter: blur(20px) saturate(150%) !important;
    -webkit-backdrop-filter: blur(20px) saturate(150%) !important;
    
    justify-content: center;
    align-items: flex-start;
    overflow-y: auto;
    padding: 60px 0;
}

</style>
</head>

<body>

<jsp:include page="header.jsp"/>

<div class="product-page">

    <div class="sale-banner" onclick="openSale()" style="cursor: pointer;">
    <h2>🔥 BIG SALE UP TO 50% 🔥</h2>
    <p>Áo – Quần – Phụ kiện streetwear giảm giá sâu nhất năm</p>
</div>

    <div class="product-top">
        <h2>TẤT CẢ SẢN PHẨM</h2>
        <select class="sort-box" id="sortPrice">
            <option value="default">Sắp xếp mặc định</option>
            <option value="lowToHigh">Giá: Thấp → Cao</option>
            <option value="highToLow">Giá: Cao → Thấp</option>
        </select>
    </div>

    <div class="product-layout">

        <div class="filter">
            <h2><i class="fas fa-filter"></i> Bộ lọc</h2>

            <div class="filter-group">
                <div class="filter-title" onclick="toggleFilter(this)">
                    Danh mục sản phẩm <i class="fas fa-chevron-up icon-toggle"></i>
                </div>
                <div class="filter-content">
                    <label><input type="checkbox" class="cat-filter" data-cat="hoodie"> Hoodie</label>
<label><input type="checkbox" class="cat-filter" data-cat="tshirt"> Áo thun</label>
<label><input type="checkbox" class="cat-filter" data-cat="pants"> Quần</label>
<label><input type="checkbox" class="cat-filter" data-cat="accessory"> Phụ kiện</label>
<label><input type="checkbox" class="cat-filter" data-cat="jacket"> Áo khoác</label>
                </div>
            </div>

            <div class="filter-group">
                <div class="filter-title" onclick="toggleFilter(this)">
                    Khoảng giá <i class="fas fa-chevron-up icon-toggle"></i>
                </div>
                <div class="filter-content">
                    <div class="price-box">
                        <div class="price-labels">
                            <span>0đ</span>
                            <span id="currentPrice">1.500.000đ</span>
                        </div>
                        <input type="range" min="0" max="3000000" value="1500000" step="50000" oninput="updatePrice(this.value)">
                        <div class="price-labels" style="justify-content: flex-end;">
                            <span style="color: rgba(255,255,255,0.5); font-size:12px;">Tối đa: 3.000.000đ</span>
                        </div>
                    </div>
                </div>
            </div>

            <div class="filter-group">
                <div class="filter-title" onclick="toggleFilter(this)">
                    Màu sắc <i class="fas fa-chevron-down icon-toggle"></i>
                </div>
                <div class="filter-content color-grid hide">
                    <div class="color-item">Đen</div>
                    <div class="color-item">Trắng</div>
                    <div class="color-item">Xanh</div>
                    <div class="color-item">Xám</div>
                    <div class="color-item">Đỏ</div>
                    <div class="color-item">Kem</div>
                </div>
            </div>

            <div class="filter-group">
                <div class="filter-title" onclick="toggleFilter(this)">
                    Kích thước <i class="fas fa-chevron-down icon-toggle"></i>
                </div>
                <div class="filter-content size-grid hide">
                    <div class="size-item">S</div>
                    <div class="size-item">M</div>
                   <div class="size-item">L</div>
                    <div class="size-item">XL</div>
                    <div class="size-item">XXL</div>
                </div>
            </div>

        </div>

        <div class="product-list" id="productGrid">

           <div class="product-card" data-cat="hoodie" data-price="299000" data-color="Xám" data-size="M,L,XL">
    <div class="product-img">
        <img src="/Vennshop/images/aothunbasic.jpg" alt="Áo Hoodie Basic">
    </div>
    
    <div class="product-title">Áo Hoodie Basic</div>
    <div class="product-desc">Áo hoodie form rộng streetwear</div>
    <div class="product-price">299.000đ</div>
    
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 17)">
            <i class="fas fa-eye"></i>
        </button>
        
        <button class="btn-cart" onclick="openModal('cart', 17)">
            <i class="fas fa-cart-plus"></i>
        </button>
        
        <button class="btn-buy" onclick="openModal('buy', 17)">
            Mua ngay
        </button>
    </div>
</div>



<div class="product-card" data-cat="pants" data-price="399000" data-color="Đen" data-size="L,XL,XXL">
    <div class="product-img">
        <img src="/Vennshop/images/quaneanrachgoi.jpg" alt="Quần Jeans Rách Gối">
    </div>
    
    <div class="product-title">Quần Jeans Rách Gối</div>
    <div class="product-desc">Phong cách bụi bặm, trẻ trung</div>
    <div class="product-price">399.000đ</div>
    
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 30)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 30)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 30)">Mua ngay</button>
    </div>
</div>

<div class="product-card" data-cat="tshirt" data-price="199000" data-color="Trắng" data-size="S,M,L">
    <div class="product-img">
        <img src="/Vennshop/images/aothunoversizetee.jpg" alt="Áo Thun Oversize TEE">
    </div>
    
    <div class="product-title">Áo Thun Oversize TEE</div>
    <div class="product-desc">Cotton 100% siêu thoáng mát</div>
    <div class="product-price">199.000đ</div>
    
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 31)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 31)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 31)">Mua ngay</button>
    </div>
</div>


<div class="product-card" data-cat="pants" data-price="350000" data-color="Xanh" data-size="M,L">
    <div class="product-img">
        <img src="/Vennshop/images/quankakituihop.jpg" alt="Quần Kaki Túi Hộp">
    </div>
    
    <div class="product-title">Quần Kaki Túi Hộp</div>
    <div class="product-desc">Form rộng thoải mái vận động</div>
    <div class="product-price">350.000đ</div>
    
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 32)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 32)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 32)">Mua ngay</button>
    </div>
</div>

<div class="product-card" data-cat="jacket" data-price="550000" data-color="Đỏ" data-size="L,XL">
    <div class="product-img">
        <img src="/Vennshop/images/aokhoacbomber.jpg" alt="Áo Khoác Bomber Varsity">
    </div>
    
    <div class="product-title">Áo Khoác Bomber Varsity</div>
    <div class="product-desc">Áo khoác bóng chày thêu logo</div>
    <div class="product-price">550.000đ</div>
    
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 33)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 33)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 33)">Mua ngay</button>
    </div>
</div>

<div class="product-card" data-cat="accessory" data-price="150000" data-color="Đen" data-size="FREESIZE">
    <div class="product-img">
        <img src="/Vennshop/images/muluoitraicap.jpg" alt="Mũ Lưỡi Trai CAP">
    </div>
    
    <div class="product-title">Mũ Lưỡi Trai CAP</div>
    <div class="product-desc">Phụ kiện không thể thiếu</div>
    <div class="product-price">150.000đ</div>
    
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 34)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 34)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 34)">Mua ngay</button>
    </div>
</div>
<div class="product-card glass product-item" data-category="ao-thun" data-cat="ao-thun" data-price="220000">
    <div class="product-img">
        <img src="images/aothunoversize.jpg" alt="Áo Thun Oversize">
    </div>
    <div class="product-title">Áo Thun Oversize Streetwear</div>
    <div class="product-desc">Cotton 100% định lượng dày dặn</div>
    <div class="product-price">220.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 37)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 37)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 37)">Mua ngay</button>
    </div>
</div>

<div class="product-card glass product-item" data-category="hoodie" data-cat="hoodie" data-price="450000">
    <div class="product-img">
        <img src="images/aohoodiezip.jpg" alt="Áo Hoodie Zip">
    </div>
    <div class="product-title">Áo Hoodie Zip Cyber</div>
    <div class="product-desc">Khóa kéo zip 2 đầu hiện đại</div>
    <div class="product-price">450.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 40)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 40)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 40)">Mua ngay</button>
    </div>
</div>

<div class="product-card glass product-item" data-cat="pants" data-price="420000" data-color="Xanh" data-size="S,M,L">
    <div class="product-img">
        <img src="images/quaneanrachgoii.jpg" alt="Quần Jeans Slim-fit">
    </div>
    <div class="product-title">Quần Jeans Slim-fit Rách Gối</div>
    <div class="product-desc">Denim co giãn cao cấp</div>
    <div class="product-price">420.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 41)"><i class="fas fa-eye"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 41)"><i class="fas fa-cart-plus"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 41)">Mua ngay</button>
    </div>
</div>

<div class="product-card glass product-item" data-cat="pants" data-price="390000" data-color="Đen" data-size="M,L,XL">
    <div class="product-img">
        <img src="images/quaneansden.jpg" alt="Quần Jeans Đen">
    </div>
    <div class="product-title">Quần Jeans Đen Basic</div>
    <div class="product-desc">Màu đen bền bỉ, không phai</div>
    <div class="product-price">390.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 42)"><i class="fas fa-eye"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 42)"><i class="fas fa-cart-plus"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 42)">Mua ngay</button>
    </div>
</div>

<div class="product-card glass product-item" data-cat="pants" data-price="350000" data-color="Kem" data-size="S,M,L">
    <div class="product-img">
        <img src="images/quanbaggyongrong.jpg" alt="Quần Baggy">
    </div>
    <div class="product-title">Quần Baggy Ống Rộng</div>
    <div class="product-desc">Phom suông thoải mái</div>
    <div class="product-price">350.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 43)"><i class="fas fa-eye"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 43)"><i class="fas fa-cart-plus"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 43)">Mua ngay</button>
    </div>
</div>

<div class="product-card glass product-item" data-cat="pants" data-price="480000" data-color="Xanh" data-size="M,L,XL">
    <div class="product-img">
        <img src="images/quancargodanang.jpg" alt="Quần Cargo Pants">
    </div>
    <div class="product-title">Quần Cargo Pants Đa Năng</div>
    <div class="product-desc">Thiết kế túi hộp cực ngầu, vải kaki bền bỉ</div>
    <div class="product-price">480.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 44)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 44)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 44)">Mua ngay</button>
    </div>
</div>

<div class="product-card glass product-item" data-cat="accessory" data-price="150000" data-color="Đen" data-size="FREESIZE">
    <div class="product-img">
        <img src="images/mucap.jpg" alt="Mũ Cap">
    </div>
    <div class="product-title">Mũ Cap VennShop Edition</div>
    <div class="product-desc">Logo thêu nổi, phụ kiện Streetwear cực chất</div>
    <div class="product-price">150.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 45)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 45)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 45)">Mua ngay</button>
    </div>
</div>

<div class="product-card glass product-item" data-cat="accessory" data-price="120000" data-color="Đen" data-size="FREESIZE">
    <div class="product-img">
        <img src="images/thatlungcanvas.jpg" alt="Thắt Lưng">
    </div>
    <div class="product-title">Thắt Lưng Canvas Streetwear</div>
    <div class="product-desc">Khóa kim loại chống gỉ, dây bền chắc</div>
    <div class="product-price">120.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 46)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 46)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 46)">Mua ngay</button>
    </div>
</div>

<div class="product-card glass product-item" data-cat="jacket" data-price="490000" data-color="Đen" data-size="L,XL">
    <div class="product-img">
        <img src="images/aokhoacbomberkaki.jpg" alt="Bomber Kaki">
    </div>
    <div class="product-title">Áo Khoác Bomber Kaki</div>
    <div class="product-desc">Phom dáng chuẩn, lót dù thoáng khí</div>
    <div class="product-price">490.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 47)">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn-cart" onclick="openModal('cart', 47)">
            <i class="fas fa-cart-plus"></i>
        </button>
        <button class="btn-buy" onclick="openModal('buy', 47)">Mua ngay</button>
    </div>
</div>

        </div>

    </div>

    <div class="pagination">
        <div class="page-item"><i class="fas fa-angle-double-left"></i></div>
        <div class="page-item active">1</div>
        <div class="page-item">2</div> <div class="page-item">3</div> <div class="page-item">4</div>
        <div class="page-item"><i class="fas fa-angle-double-right"></i></div>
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

<div id="saleListModal" style="display: none; position: fixed; z-index: 9999; left: 0; top: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.9); justify-content: center; align-items: center;">
    <div class="sale-modal-content glass" style="width: 600px; padding: 30px; border-radius: 25px; position: relative;">
        <div class="close-sale" onclick="closeSale()" style="position: absolute; top: 15px; right: 20px; font-size: 30px; cursor: pointer;">&times;</div>
        <h3 style="color: #00f0ff; text-align: center;">🔥 FLASH SALE 30%</h3>
        
        <div id="sale-items-list" style="margin-top: 20px; max-height: 400px; overflow-y: auto;"></div>
    </div>
</div>
<script>
    document.querySelector('.sale-banner').onclick = openSale;
</script>
<jsp:include page="footer.jsp"/>

<script src="script.js"></script>
<script>
//SCRIP CỦA SẢN PHẨM 
//================== TOGGLE FILTER ==================
function toggleFilter(el){
 let content = el.nextElementSibling;
 let icon = el.querySelector(".icon-toggle");
 
 content.classList.toggle("hide");
 
 if(content.classList.contains("hide")) {
     icon.classList.remove("fa-chevron-up");
     icon.classList.add("fa-chevron-down");
 } else {
     icon.classList.remove("fa-chevron-down");
     icon.classList.add("fa-chevron-up");
 }
}

//================== ACTIVE SIZE ==================
document.querySelectorAll(".size-item").forEach(item=>{
 item.onclick=function(){
     document.querySelectorAll(".size-item").forEach(i=>{
         i.classList.remove("active");
     });
     this.classList.add("active");
     applyFilters();
 }
});

//================== ACTIVE COLOR ==================
document.querySelectorAll(".color-item").forEach(item=>{
 item.onclick=function(){
     document.querySelectorAll(".color-item").forEach(i=>{
         i.classList.remove("active");
     });
     this.classList.add("active");
     applyFilters();
 }
});

//================== UPDATE PRICE ==================
function updatePrice(v){
 document.getElementById("currentPrice").innerText = "Đến: " + Number(v).toLocaleString() + "đ";
 applyFilters();
}

//================== PAGINATION ==================
document.querySelectorAll(".pagination .page-item").forEach(item => {
 item.onclick = function() {
     document.querySelectorAll(".pagination .page-item").forEach(i => {
         i.classList.remove("active");
     });
     this.classList.add("active");
 }
});

//================== FILTER LOGIC ==================
function applyFilters() {
 const cards = document.querySelectorAll('.product-card');

 const maxPrice = parseInt(document.querySelector('input[type="range"]').value);

 const activeColor = document.querySelector('.color-item.active') 
 ? document.querySelector('.color-item.active').innerText.trim()
 : null;

 const selectedCats = Array.from(document.querySelectorAll('.cat-filter:checked'))
                           .map(cb => cb.getAttribute('data-cat'));

 const sortOrder = document.getElementById("sortPrice").value;

 let visibleCards = [];

 cards.forEach(card => {
     const price = parseInt(card.getAttribute('data-price'));
     const color = card.getAttribute('data-color');
     const cat = card.getAttribute('data-cat');

     const matchPrice = price <= maxPrice;

     // Fix lỗi màu (cho phép không chọn vẫn hiện)
    const matchColor = (activeColor === null) || (color === activeColor);

     // Fix lỗi category
     const matchCat = selectedCats.length === 0 || selectedCats.includes(cat);
     const activeSize = document.querySelector('.size-item.active') 
     ? document.querySelector('.size-item.active').innerText.trim()
     : null;
     const size = card.getAttribute('data-size');
     const matchSize = (activeSize === null) || size.includes(activeSize);

     if(matchPrice && matchColor && matchCat && matchSize) {
         card.style.display = "flex";
         visibleCards.push(card);
     } else {
         card.style.display = "none";
     }
 });

 // ================== SORT ==================
 const grid = document.getElementById("productGrid");

 if(sortOrder === "default"){
     window.originalOrder.forEach(c => grid.appendChild(c));
 } else {
     visibleCards.sort((a,b)=>{
         const priceA = parseInt(a.getAttribute("data-price"));
         const priceB = parseInt(b.getAttribute("data-price"));

         return sortOrder === "lowToHigh" ? priceA - priceB : priceB - priceA;
     });

     visibleCards.forEach(c => grid.appendChild(c));
 }
}

//================== EVENTS ==================
document.addEventListener("DOMContentLoaded", () => {

 // Category
 document.querySelectorAll('.cat-filter').forEach(cb => {
     cb.addEventListener('change', applyFilters);
 });

 // Price
 document.querySelector('input[type="range"]').addEventListener('input', applyFilters);

 // Sort
 document.getElementById("sortPrice").addEventListener('change', applyFilters);
 const grid = document.getElementById("productGrid");
 const originalOrder = Array.from(grid.children);

 window.originalOrder = originalOrder;
 // Run first time
 applyFilters();
 console.log("Filters applied");
});
</script>
</body>
</html>