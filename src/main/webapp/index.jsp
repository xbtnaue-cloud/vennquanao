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

<div class="product-card glass product-item" data-category="ao-thun">
    <img src="images/aothunoversize.jpg">
    <div class="product-title">Áo Thun Oversize Streetwear</div>
    <div class="price">220.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 37)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 37)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 37)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item" data-category="ao-thun">
    <img src="images/aothunwash.jpg">
    <div class="product-title">Áo Thun Wash Vintage</div>
    <div class="price">250.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 38)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 38)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 38)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item" data-category="hoodie">
    <img src="images/aohoodienibong.jpg">
    <div class="product-title">Áo Hoodie Nỉ Bông Basic</div>
    <div class="price">380.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 39)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 39)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 39)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item" data-category="hoodie">
    <img src="images/aohoodiezip.jpg">
    <div class="product-title">Áo Hoodie Zip Cyber</div>
    <div class="price">450.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 40)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 40)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 40)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item" data-category="jeans">
    <img src="images/quaneanrachgoii.jpg">
    <div class="product-title">Quần Jeans Slim-fit Rách Gối</div>
    <div class="price">420.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 41)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 41)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 41)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item" data-category="jeans">
    <img src="images/quaneansden.jpg">
    <div class="product-title">Quần Jeans Đen Basic</div>
    <div class="price">390.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 42)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 42)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 42)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item" data-category="ong-rong">
    <img src="images/quanbaggyongrong.jpg">
    <div class="product-title">Quần Baggy Ống Rộng</div>
    <div class="price">350.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 43)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 43)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 43)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item" data-category="ong-rong">
    <img src="images/quancargodanang.jpg">
    <div class="product-title">Quần Cargo Pants Đa Năng</div>
    <div class="price">480.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 44)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 44)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 44)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item" data-category="phu-kien">
    <img src="images/mucap.jpg">
    <div class="product-title">Mũ Cap VennShop Edition</div>
    <div class="price">150.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 45)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 45)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 45)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item" data-category="phu-kien">
    <img src="images/thatlungcanvas.jpg">
    <div class="product-title">Thắt Lưng Canvas Streetwear</div>
    <div class="price">120.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 46)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 46)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 46)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>


<div class="product-card glass product-item" data-category="bomber">
    <img src="images/aokhoacbomberkaki.jpg">
    <div class="product-title">Áo Khoác Bomber Kaki</div>
    <div class="price">490.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 47)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 47)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 47)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>
    </div>
</div>

<!-- SẢN PHẨM NỔI BẬT -->

<div class="container glass products">
    <h2>SẢN PHẨM NỔI BẬT</h2>

    <div class="product-grid">
        <div class="product-card glass featured-card product-item" data-category="so-mi">
            <img src="images/aosomi.jpg">
            <div class="product-title">Áo Sơ Mi Classic</div>
            <div class="product-desc">Áo sơ mi nam lịch lãm dễ phối đồ.</div>
            <div class="price featured-price">300.000đ</div>
            <div class="product-buttons">
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 48)"><i class="fa-solid fa-bag-shopping"></i></button>
                <button class="btn-cart" title="Thêm vào giỏ" onclick="openModal('cart', 48)"><i class="fa-solid fa-cart-plus"></i></button>
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 48)"><i class="fa-solid fa-eye"></i></button>
            </div>
        </div>

        <div class="product-card glass featured-card product-item" data-category="hoodie">
            <img src="images/aohoodiecyber.jpg">
            <div class="product-title">Áo Hoodie Cyber</div>
            <div class="product-desc">Phong cách Streetwear, nỉ bông dày dặn ấm áp.</div>
            <div class="price featured-price">420.000đ</div>
            <div class="product-buttons">
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 35)"><i class="fa-solid fa-bag-shopping"></i></button>
                <button class="btn-cart" title="Thêm vào giỏ" onclick="openModal('cart', 35)"><i class="fa-solid fa-cart-plus"></i></button>
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 35)"><i class="fa-solid fa-eye"></i></button>
            </div>
        </div>

        <div class="product-card glass featured-card product-item" data-category="jeans">
            <img src="images/quaneanrach.jpg">
            <div class="product-title">Quần Jeans Rách</div>
            <div class="product-desc">Chất liệu Denim co giãn, rách gối bụi bặm.</div>
            <div class="price featured-price">380.000đ</div>
            <div class="product-buttons">
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 49)"><i class="fa-solid fa-bag-shopping"></i></button>
                <button class="btn-cart" title="Thêm vào giỏ" onclick="openModal('cart', 49)"><i class="fa-solid fa-cart-plus"></i></button>
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 49)"><i class="fa-solid fa-eye"></i></button>
            </div>
        </div>

        <div class="product-card glass featured-card product-item" data-category="bomber">
            <img src="images/aobemberneon.jpg">
            <div class="product-title">Áo Varsity Classic 2024</div>
            <div class="product-desc">Áo khoác dù 2 lớp chống gió, màu sắc nổi bật.</div>
            <div class="price featured-price">450.000đ</div>
            <div class="product-buttons">
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 36)"><i class="fa-solid fa-bag-shopping"></i></button>
                <button class="btn-cart" title="Thêm vào giỏ" onclick="openModal('cart', 36)"><i class="fa-solid fa-cart-plus"></i></button>
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 36)"><i class="fa-solid fa-eye"></i></button>
            </div>
        </div>

        <div class="product-card glass featured-card product-item" data-category="ao-thun">
            <img src="images/aothunbasic.jpg">
            <div class="product-title">Áo Thun Basic</div>
            <div class="product-desc">100% Cotton mềm mịn, thoáng mát, dễ phối đồ.</div>
            <div class="price featured-price">180.000đ</div>
            <div class="product-buttons">
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 17)"><i class="fa-solid fa-bag-shopping"></i></button>
                <button class="btn-cart" title="Thêm vào giỏ" onclick="openModal('cart', 17)"><i class="fa-solid fa-cart-plus"></i></button>
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 17)"><i class="fa-solid fa-eye"></i></button>
            </div>
        </div>

        <div class="product-card glass featured-card product-item" data-category="ong-rong">
            <img src="images/quanbabysweat.jpg">
            <div class="product-title">Quần Baggy Sweat</div>
            <div class="product-desc">Quần thun ống rộng thoải mái cho ngày năng động.</div>
            <div class="price featured-price">290.000đ</div>
            <div class="product-buttons">
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 18)"><i class="fa-solid fa-bag-shopping"></i></button>
                <button class="btn-cart" title="Thêm vào giỏ" onclick="openModal('cart', 18)"><i class="fa-solid fa-cart-plus"></i></button>
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 18)"><i class="fa-solid fa-eye"></i></button>
            </div>
        </div>
        
        <div class="product-card glass featured-card product-item" data-category="phu-kien">
    <img src="images/balopro.jpg">
    <div class="product-title">Balo Streetwear Pro</div>
    <div class="product-desc">Thiết kế nhiều ngăn tiện lợi, chất liệu vải canvas chống thấm nước.</div>
    <div class="price featured-price">450.000đ</div>
    <div class="product-buttons">
        <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 50)">
            <i class="fa-solid fa-bag-shopping"></i>
        </button>
        <button class="btn-cart" title="Thêm vào giỏ" onclick="openModal('cart', 50)">
            <i class="fa-solid fa-cart-plus"></i>
        </button>
        <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 50)">
            <i class="fa-solid fa-eye"></i>
        </button>
    </div>
</div>

<div class="product-card glass featured-card product-item" data-category="ao-thun">
    <img src="images/aothuntaydai.jpg">
    <div class="product-title">Áo Thun Tay Dài</div>
    <div class="product-desc">Chất cotton dày dặn, form suông năng động cho mùa thu đông.</div>
    <div class="price featured-price">280.000đ</div>
    <div class="product-buttons">
        <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 51)">
            <i class="fa-solid fa-bag-shopping"></i>
        </button>
        <button class="btn-cart" title="Thêm vào giỏ" onclick="openModal('cart', 51)">
            <i class="fa-solid fa-cart-plus"></i>
        </button>
        <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 51)">
            <i class="fa-solid fa-eye"></i>
        </button>
    </div>
</div>
        
    </div>
</div>

<!-- SẢN PHẨM MỚI -->

<div id="new-arrival-section" class="container glass products" style="margin-top:40px;">
    <h2>SẢN PHẨM MỚI</h2>
    
    <div class="product-filter">
        <button class="filter-item active" onclick="filterByCategory('all', 'new-arrival-section')">Tất cả</button>
        <button class="filter-item" onclick="filterByCategory('ao-thun', 'new-arrival-section')">Áo thun basic</button>
        <button class="filter-item" onclick="filterByCategory('jeans', 'new-arrival-section')">Quần jeans rách</button>
        <button class="filter-item" onclick="filterByCategory('bomber', 'new-arrival-section')">Áo khoác bomber</button>
        <button class="filter-item" onclick="filterByCategory('hoodie', 'new-arrival-section')">Hoodie</button>
    </div>
<div class="product-grid">

<!-- sản phẩm 4 -->

<div class="product-card glass product-item new-product-card" data-category="hoodie">
    <div class="new-badge">NEW</div>
    <img src="images/Áo Hoodie Zip.jpg">
    <div class="product-title">Áo Hoodie Zip</div>
    <div class="product-desc">Khoác nỉ ngoại dày dặn, khóa kéo mượt mà, form Boxy.</div>
    <div class="price" style="color: #00ff88 !important;">450.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 52)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 52)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 52)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="jeans">
    <div class="new-badge">NEW</div>
    <img src="images/quanbabyzip.jpg">
    <div class="product-title">Quần Baggy Jean Light</div>
    <div class="product-desc">Màu xanh sáng cực trend, chất denim không giãn đứng form.</div>
    <div class="price" style="color: #00ff88 !important;">390.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 53)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 53)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 53)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="bomber">
    <div class="new-badge">NEW</div>
    <img src="images/aotayda.jpg">
    <div class="product-title">Áo Varsity Tay Da</div>
    <div class="product-desc">Phối tay da cao cấp, họa tiết thêu nổi 3D cực sắc nét.</div>
    <div class="price" style="color: #00ff88 !important;">580.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 54)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 54)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 54)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="ao-thun">
    <div class="new-badge">NEW</div>
    <img src="images/aothunacid.jpg">
    <div class="product-title">Áo Thun Acid Wash</div>
    <div class="product-desc">Hiệu ứng loang màu độc bản, 100% cotton định lượng 250gsm.</div>
    <div class="price" style="color: #00ff88 !important;">280.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 55)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 55)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 55)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="ong-rong">
    <div class="new-badge">NEW</div>
    <img src="images/quancargokhaki.jpg">
    <div class="product-title">Quần Cargo Khaki</div>
    <div class="product-desc">Nhiều túi hộp tiện lợi, phong cách Techwear cực ngầu.</div>
    <div class="price" style="color: #00ff88 !important;">420.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 56)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 56)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 56)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="phu-kien">
    <div class="new-badge">NEW</div>
    <img src="images/mulen.jpg">
    <div class="product-title">Mũ Beanie Len</div>
    <div class="product-desc">Chất len gân mềm mại, giữ ấm tốt và cực kỳ thời trang.</div>
    <div class="price" style="color: #00ff88 !important;">150.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 57)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 57)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 57)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="ao-thun">
    <div class="new-badge">NEW</div>
    <img src="images/aopolotaidai.jpg">
    <div class="product-title">Áo Polo Tay Dài</div>
    <div class="product-desc">Phối cổ sơ mi trẻ trung, phù hợp đi học và đi chơi.</div>
    <div class="price" style="color: #00ff88 !important;">350.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 58)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 58)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 58)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="ong-rong">
    <div class="new-badge">NEW</div>

    <img src="images/quanongrongdemin.jpg">

    <div class="product-title">Quần Ống Rộng Denim</div>
    
    <div class="product-desc">
        Chất liệu Jean giấy nhẹ tênh, ống rộng cực hách dáng cho nam giới.
    </div>

    <div class="price" style="color: #00ff88 !important;">420.000đ</div>

    <div class="product-buttons">
        <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 59)">
            <i class="fa-solid fa-eye"></i>
        </button>
        <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 59)">
            <i class="fa-solid fa-bolt"></i>
        </button>
        <button class="btn-cart" title="Thêm giỏ" onclick="openModal('cart', 59)">
            <i class="fa-solid fa-cart-plus"></i>
        </button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="ao-thun">
    <div class="new-badge">2026</div>
    <img src="images/boxao.jpg">
    <div class="product-title">Boxy Heavy Cotton</div>
    <div class="product-desc">Phom Boxy cực chuẩn, vai trễ hiện đại, chất vải dày 280gsm đứng dáng.</div>
    <div class="price" style="color: #00ff88 !important;">320.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 60)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 60)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 60)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="jeans">
    <div class="new-badge">BEST</div>
    <img src="images/Wide-Leg Dirty Jeans nam.jpg">
    <div class="product-title">Wide-Leg Dirty Jeans</div>
    <div class="product-desc">Dáng suông rộng từ đùi tới gấu, màu wash loang bụi bặm phong cách 2026.</div>
    <div class="price" style="color: #00ff88 !important;">480.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 61)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 61)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 61)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="so-mi">
    <div class="new-badge">2026</div>
    <img src="images/Oversize Silk Shirt.jpg">
    <div class="product-title">Oversize Silk Shirt</div>
    <div class="product-desc">Chất lụa phối nhung, mặc cực rũ và sang, phối cùng quần suông là tuyệt phẩm.</div>
    <div class="price" style="color: #00ff88 !important;">390.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 62)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 62)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 62)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

<div class="product-card glass product-item new-product-card" data-category="ong-rong">
    <div class="new-badge">NEW</div>
    <img src="images/Aesthetic Trouser.jpg">
    <div class="product-title">Aesthetic Trouser</div>
    <div class="product-desc">Thiết kế 2 ly trước tạo độ phồng, ống suông dài che khuyết điểm chân cực tốt.</div>
    <div class="price" style="color: #00ff88 !important;">450.000đ</div>
    <div class="product-buttons">
        <button class="btn-detail" onclick="openModal('detail', 63)"><i class="fa-solid fa-eye"></i></button>
        <button class="btn-buy" onclick="openModal('buy', 63)"><i class="fa-solid fa-bolt"></i></button>
        <button class="btn-cart" onclick="openModal('cart', 63)"><i class="fa-solid fa-cart-plus"></i></button>
    </div>
</div>

</div>

</div>

<!-- BÁN CHẠY -->

<div class="container glass list-section products">
    <h2>SẢN PHẨM BÁN CHẠY 🔥</h2>

    <div class="product-grid">
        <div class="product-card glass hot-card product-item" data-category="ong-rong">
            <div class="hot-badge">🔥 HOT</div>
            <img src="images/quanongrongnam.jpg" style="border-radius: 20px;">
            <div class="product-title" style="margin-top: 15px;">Quần Ống Rộng</div>
            <div class="product-desc">Quần ống rộng phong cách streetwear độc quyền.</div>
            <div class="price hot-price">280.000đ</div>
            <div class="product-buttons">
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 64)"><i class="fa-solid fa-eye"></i></button>
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 64)" style="background: #ff0055; border: none; color: #fff;"><i class="fa-solid fa-bolt"></i></button>
                <button class="btn-cart" title="Thêm giỏ" onclick="openModal('cart', 64)"><i class="fa-solid fa-cart-plus"></i></button>
            </div>
        </div>

        <div class="product-card glass hot-card product-item" data-category="ao-thun">
            <div class="hot-badge">🔥 HOT</div>
            <img src="images/babyteee.jpg" style="border-radius: 20px;">
            <div class="product-title" style="margin-top: 15px;">Baby Tee Modern</div>
            <div class="product-desc">Form ôm vừa vặn, tôn dáng, phong cách Y2K cực cháy.</div>
            <div class="price hot-price">220.000đ</div>
            <div class="product-buttons">
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 65)"><i class="fa-solid fa-eye"></i></button>
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 65)" style="background: #ff0055; border: none; color: #fff;"><i class="fa-solid fa-bolt"></i></button>
                <button class="btn-cart" title="Thêm giỏ" onclick="openModal('cart', 65)"><i class="fa-solid fa-cart-plus"></i></button>
            </div>
        </div>

        <div class="product-card glass hot-card product-item" data-category="bomber">
            <div class="hot-badge">🔥 HOT</div>
            <img src="images/jeckvenn.jpg" style="border-radius: 20px;">
            <div class="product-title" style="margin-top: 15px;">Varsity Jacket Venn</div>
            <div class="product-desc">Phối tay da, thêu logo nổi, đậm chất Streetwear Mỹ.</div>
            <div class="price hot-price">590.000đ</div>
            <div class="product-buttons">
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 66)"><i class="fa-solid fa-eye"></i></button>
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 66)" style="background: #ff0055; border: none; color: #fff;"><i class="fa-solid fa-bolt"></i></button>
                <button class="btn-cart" title="Thêm giỏ" onclick="openModal('cart', 66)"><i class="fa-solid fa-cart-plus"></i></button>
            </div>
        </div>

        <div class="product-card glass hot-card product-item" data-category="phu-kien">
            <div class="hot-badge">🔥 HOT</div>
            <img src="images/Short Cargo Multi.jpg" style="border-radius: 20px;">
            <div class="product-title" style="margin-top: 15px;">Short Cargo Multi</div>
            <div class="product-desc">Quần túi hộp tiện lợi, vải kaki dày dặn, năng động.</div>
            <div class="price hot-price">280.000đ</div>
            <div class="product-buttons">
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 67)"><i class="fa-solid fa-eye"></i></button>
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 67)" style="background: #ff0055; border: none; color: #fff;"><i class="fa-solid fa-bolt"></i></button>
                <button class="btn-cart" title="Thêm giỏ" onclick="openModal('cart', 67)"><i class="fa-solid fa-cart-plus"></i></button>
            </div>
        </div>

        <div class="product-card glass hot-card product-item" data-category="hoodie">
            <div class="hot-badge">🔥 HOT</div>
            <img src="images/Hoodie Acid Wash.jpg" style="border-radius: 20px;">
            <div class="product-title" style="margin-top: 15px;">Hoodie Acid Wash</div>
            <div class="product-desc">Hiệu ứng loang màu thủ công, vải nỉ chân cua cao cấp.</div>
            <div class="price hot-price">450.000đ</div>
            <div class="product-buttons">
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 68)"><i class="fa-solid fa-eye"></i></button>
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 68)" style="background: #ff0055; border: none; color: #fff;"><i class="fa-solid fa-bolt"></i></button>
                <button class="btn-cart" title="Thêm giỏ" onclick="openModal('cart', 68)"><i class="fa-solid fa-cart-plus"></i></button>
            </div>
        </div>

        <div class="product-card glass hot-card product-item" data-category="ong-rong">
            <div class="hot-badge">🔥 HOT</div>
            <img src="images/Parachute Pants.jpg" style="border-radius: 20px;">
            <div class="product-title" style="margin-top: 15px;">Parachute Pants</div>
            <div class="product-desc">Quần gió ống rộng dây rút gấu, nhẹ và cực thoải mái.</div>
            <div class="price hot-price">320.000đ</div>
            <div class="product-buttons">
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 69)"><i class="fa-solid fa-eye"></i></button>
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 69)" style="background: #ff0055; border: none; color: #fff;"><i class="fa-solid fa-bolt"></i></button>
                <button class="btn-cart" title="Thêm giỏ" onclick="openModal('cart', 69)"><i class="fa-solid fa-cart-plus"></i></button>
            </div>
        </div>

        <div class="product-card glass hot-card product-item" data-category="ao-thun">
            <div class="hot-badge">🔥 HOT</div>
            <img src="images/Minimalist Sweater.jpg" style="border-radius: 20px;">
            <div class="product-title" style="margin-top: 15px;">Minimalist Sweater</div>
            <div class="product-desc">Thiết kế tối giản, tông màu trung tính dễ phối đồ.</div>
            <div class="price hot-price">350.000đ</div>
            <div class="product-buttons">
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 70)"><i class="fa-solid fa-eye"></i></button>
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 70)" style="background: #ff0055; border: none; color: #fff;"><i class="fa-solid fa-bolt"></i></button>
                <button class="btn-cart" title="Thêm giỏ" onclick="openModal('cart', 70)"><i class="fa-solid fa-cart-plus"></i></button>
            </div>
        </div>

        <div class="product-card glass hot-card product-item" data-category="jeans">
            <div class="hot-badge">🔥 HOT</div>
            <img src="images/90s Baggy Jeans.jpg" style="border-radius: 20px;">
            <div class="product-title" style="margin-top: 15px;">90s Baggy Jeans</div>
            <div class="product-desc">Form quần rộng thùng thình đặc trưng thập niên 90.</div>
            <div class="price hot-price">480.000đ</div>
            <div class="product-buttons">
                <button class="btn-detail" title="Xem chi tiết" onclick="openModal('detail', 71)"><i class="fa-solid fa-eye"></i></button>
                <button class="btn-buy" title="Mua ngay" onclick="openModal('buy', 71)" style="background: #ff0055; border: none; color: #fff;"><i class="fa-solid fa-bolt"></i></button>
                <button class="btn-cart" title="Thêm giỏ" onclick="openModal('cart', 71)"><i class="fa-solid fa-cart-plus"></i></button>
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
