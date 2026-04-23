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
    padding-bottom: 120px; /* Tránh dính footer fixed */
}

/* KHUNG BAO QUANH TRANG */
.about-page {
    width: 1200px;
    max-width: 95%;
    margin: 0 auto;
    padding-top: 40px;
}

/* CLASS DÙNG CHUNG CHO CÁC KHỐI KÍNH LỎNG */
.glass-panel {
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px);
    -webkit-backdrop-filter: blur(25px);
    border: 1px solid rgba(255, 255, 255, 0.15);
    border-top: 1px solid rgba(255, 255, 255, 0.3);
    border-left: 1px solid rgba(255, 255, 255, 0.3);
    box-shadow: 0 15px 35px rgba(0,0,0,0.2);
    border-radius: 35px;
    transition: all 0.4s ease;
}

.glass-panel:hover {
    transform: translateY(-5px);
    border-color: rgba(255, 255, 255, 0.3);
    box-shadow: 0 20px 40px rgba(0,0,0,0.3), inset 0 0 20px rgba(255, 255, 255, 0.05);
}

/* BANNER TRÊN CÙNG */
.about-banner {
    padding: 60px 40px;
    text-align: center;
    margin-bottom: 60px;
}

.about-banner h1 {
    font-size: 46px;
    margin: 0 0 15px 0;
    text-shadow: 0 0 15px rgba(255,255,255,0.4);
    letter-spacing: 2px;
}

.about-banner p {
    font-size: 18px;
    color: #00f0ff; /* Chữ neon xanh */
    margin: 0;
    letter-spacing: 1px;
}

/* SECTION: CÂU CHUYỆN THƯƠNG HIỆU */
.about-section {
    display: flex;
    gap: 50px;
    align-items: center;
    margin-bottom: 80px;
}

/* Khung kính chứa ảnh */
.about-img {
    flex: 1;
    padding: 20px;
    border-radius: 35px;
    overflow: hidden;
}

.about-img-inner {
    border-radius: 20px;
    overflow: hidden;
    position: relative;
}

.about-img-inner img {
    width: 100%;
    display: block;
    transition: transform 0.5s ease;
}

.about-img:hover .about-img-inner img {
    transform: scale(1.05); /* Phóng to ảnh nhẹ khi lướt vào khối kính */
}

/* Nội dung câu chuyện */
.about-content {
    flex: 1;
}

.about-content h2 {
    font-size: 36px;
    margin: 0 0 20px 0;
    text-shadow: 0 2px 10px rgba(0,0,0,0.5);
}

.about-content p {
    line-height: 1.8;
    color: rgba(255,255,255,0.8);
    font-size: 16px;
    margin-bottom: 15px;
}

/* SECTION: GIÁ TRỊ CỐT LÕI */
.values {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 30px;
    margin-bottom: 80px;
}

.value-card {
    padding: 40px 30px;
    text-align: center;
    border-radius: 30px;
}

.value-card:hover {
    border-color: #00f0ff;
    box-shadow: 0 20px 40px rgba(0, 240, 255, 0.15), inset 0 0 20px rgba(0, 240, 255, 0.05);
}

.value-card i {
    font-size: 45px;
    color: #00f0ff;
    margin-bottom: 20px;
    text-shadow: 0 0 15px rgba(0, 240, 255, 0.5);
    transition: 0.4s ease;
}

.value-card:hover i {
    transform: scale(1.2) rotate(5deg);
}

.value-card h3 {
    font-size: 22px;
    margin: 0 0 15px 0;
}

.value-card p {
    color: rgba(255,255,255,0.7);
    line-height: 1.6;
    margin: 0;
}

/* SECTION: CALL TO ACTION (CTA) */
.cta {
    padding: 60px 40px;
    text-align: center;
    margin-bottom: 40px;
}

.cta h2 {
    font-size: 32px;
    margin: 0 0 15px 0;
    text-shadow: 0 0 10px rgba(255,255,255,0.3);
}

.cta p {
    font-size: 18px;
    color: rgba(255,255,255,0.7);
    margin: 0 0 30px 0;
}

/* Nút CTA Kính phát sáng */
.btn-neon {
    display: inline-flex;
    align-items: center;
    gap: 10px;
    padding: 15px 40px;
    border-radius: 25px;
    border: 1px solid rgba(255, 255, 255, 0.3);
    background: rgba(255, 255, 255, 0.05);
    color: white;
    font-size: 18px;
    font-weight: bold;
    text-decoration: none;
    cursor: pointer;
    transition: all 0.3s ease;
    backdrop-filter: blur(10px);
}

.btn-neon:hover {
    background: rgba(255, 0, 127, 0.1); /* Sáng nền hồng nhạt */
    border-color: #ff007f;
    color: #ff007f;
    box-shadow: 0 0 20px rgba(255, 0, 127, 0.4), inset 0 0 10px rgba(255, 0, 127, 0.2);
    transform: translateY(-3px);
}

/* Responsive cơ bản */
@media (max-width: 900px) {
    .about-section {
        flex-direction: column;
    }
    .values {
        grid-template-columns: 1fr;
    }
}
</style>

<div class="about-page">

    <div class="glass-panel about-banner">
        <h1>VỀ CHÚNG TÔI</h1>
        <p>Thương hiệu thời trang nam hiện đại dành cho thế hệ mới</p>
    </div>

    <div class="about-section">
        <div class="glass-panel about-img">
            <div class="about-img-inner">
                <img src="images/shop.jpg" alt="VennShop Store">
            </div>
        </div>
        
        <div class="about-content">
            <h2>Câu chuyện thương hiệu</h2>
            <p>
                Chúng tôi xây dựng thương hiệu thời trang nam với mong muốn mang lại những sản phẩm chất lượng, phong cách hiện đại và phù hợp với giới trẻ.
            </p>
            <p>
                Từ những chiếc quần jeans basic đến các thiết kế streetwear mới nhất, mỗi sản phẩm đều được VennShop chăm chút tỉ mỉ từ khâu chọn vải đến đường kim mũi chỉ, nhằm mang lại sự thoải mái và định hình phong cách cá nhân cho người mặc.
            </p>
        </div>
    </div>

    <div class="values">
        <div class="glass-panel value-card">
            <i class="fas fa-gem"></i>
            <h3>Chất lượng</h3>
            <p>Sản phẩm được chọn lọc chất liệu tốt, bền bỉ và thoải mái trong từng cử động.</p>
        </div>

        <div class="glass-panel value-card">
            <i class="fas fa-star"></i>
            <h3>Phong cách</h3>
            <p>Thiết kế luôn được cập nhật liên tục, phù hợp với xu hướng thời trang streetwear mới nhất.</p>
        </div>

        <div class="glass-panel value-card">
            <i class="fas fa-tags"></i>
            <h3>Giá tốt</h3>
            <p>Mang đến cho bạn những sản phẩm chất lượng cao với mức giá vô cùng hợp lý.</p>
        </div>
    </div>

    <div class="glass-panel cta">
        <h2>Khám phá bộ sưu tập mới</h2>
        <p>Những mẫu quần áo thời trang mới nhất đang chờ bạn lên đồ.</p>
        <a href="products.jsp" class="btn-neon">
            <i class="fas fa-shopping-bag"></i> MUA NGAY
        </a>
    </div>

</div>

<jsp:include page="footer.jsp"/>