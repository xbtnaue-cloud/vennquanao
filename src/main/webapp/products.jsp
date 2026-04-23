<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Sản phẩm</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">

<style>
/* =======================================================
   NỀN TRANG ĐỒNG BỘ TỐI SÂU
======================================================= */
body {
    background-color: #061f25;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    color: #ffffff;
    margin: 0;
    overflow-x: hidden;
    padding-bottom: 120px;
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
   BANNER KHUYẾN MÃI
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
   KEY FIX: product-layout dùng align-items: stretch
   để sidebar không bị kéo dài hơn nội dung thật
======================================================= */
.product-layout {
    display: flex;
    gap: 40px;
    align-items: flex-start !important;
    position: relative;
    background: transparent; /* Đảm bảo cha không có nền màu */
    border: none;            /* Đảm bảo cha không có viền */
}

/* =======================================================
   BỘ LỌC (SIDEBAR) — FIX STICKY + ĐIỂM DỪNG
   - Dùng position: sticky + top: 110px
   - max-height tính theo viewport để không tràn
   - overflow-y: auto nếu nội dung dài
======================================================= */
.filter {
    width: 270px;
    flex-shrink: 0;
    padding: 25px;
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px);
    border-radius: 25px;
    border: 1px solid rgba(255, 255, 255, 0.15);

    /* STICKY FIX */
    position: sticky;
    top: 110px;
    align-self: flex-start; /* Quan trọng: Giữ sidebar ở trên cùng */
    margin-bottom: 20px;
    height: 100%;
    scrollbar-width: none;           /* Ẩn scrollbar */
}
.filter::-webkit-scrollbar { width: 0; }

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
.product-list {
    flex: 1;
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    grid-auto-rows: min-content; /* Ép các hàng chỉ cao bằng nội dung */
    gap: 30px;
    align-content: start;        /* Đẩy tất cả hàng lên trên cùng, không kéo giãn */
    min-height: 100vh;
}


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
.pagination {
    display: flex !important;
    justify-content: center !important;
    align-items: center;
    gap: 10px;
    margin: 60px auto;
    width: 100%;
}

.page-item {
    width: 40px; height: 40px; display: flex; align-items: center; justify-content: center;
    border-radius: 50%; background: rgba(255, 255, 255, 0.08);
    border: 1px solid rgba(255, 255, 255, 0.2);
    cursor: pointer; font-weight: 600; transition: 0.3s; color: rgba(255,255,255,0.8);
    user-select: none;
}
.page-item:hover {
    background: rgba(0, 240, 255, 0.1);
    border-color: #00f0ff;
    color: #00f0ff;
    transform: translateY(-3px);
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.5);
}
.page-item.active {
    background: rgba(0, 240, 255, 0.2);
    border-color: #00f0ff;
    color: #00f0ff;
    box-shadow: 0 0 20px rgba(0, 240, 255, 0.6);
}
.page-item.disabled {
    opacity: 0.3;
    cursor: not-allowed;
    pointer-events: none;
}

/* Responsive */
@media (max-width: 900px) {
    .product-layout { flex-direction: column; }
    .filter { width: 100%; position: static; max-height: none; }
    .product-list { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 600px) {
    .product-list { grid-template-columns: 1fr; }
}
html, body {
    overflow-y: scroll;
    scrollbar-width: none;
}
html::-webkit-scrollbar { width: 0px; }

#saleListModal {
    display: none;
    position: fixed;
    z-index: 99999 !important;
    left: 0; top: 0;
    width: 100%; height: 100%;
    background: rgba(0, 0, 0, 0.2) !important;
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
                <div class="filter-title" onclick="toggleFilter(this)" onchange="applyFilters()">
                    Danh mục sản phẩm <i class="fas fa-chevron-up icon-toggle"></i>
                </div>
                <div class="filter-content">
    <label><input type="checkbox" class="cat-filter" value="Hoodie"> Hoodie</label>
    <label><input type="checkbox" class="cat-filter" value="Áo thun"> Áo thun</label>
     <label><input type="checkbox" class="cat-filter" value="Áo">Áo</label>
    <label><input type="checkbox" class="cat-filter" value="Quần"> Quần</label>
    <label><input type="checkbox" class="cat-filter" value="Phụ kiện"> Phụ kiện</label>
    <label><input type="checkbox" class="cat-filter" value="Áo khoác"> Áo khoác</label>
</div>
            </div>

            <div class="filter-group">
                <div class="filter-title" onclick="toggleFilter(this)" onchange="applyFilters()">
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
                <div class="filter-title" onclick="toggleFilter(this)" onchange="applyFilters()">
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
                <div class="filter-title" onclick="toggleFilter(this)" onchange="applyFilters()">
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

        <!-- PRODUCT GRID: tất cả card đặt ở đây, JS sẽ phân trang -->
        <div class="product-list" id="productGrid">

            <div class="product-card" data-cat="${sp.danhmuc_id}" data-price="${sp.gia}" data-color="${sp.ten_mau}" data-size="${sp.ten_size}">
    <div class="product-img" onclick="openModal('detail', ${sp.id})" style="cursor: zoom-in;">
        <img src="/Vennshop/images/${sp.hinhanh}" alt="${sp.tensp}">
    </div>
    
    <div class="product-title" onclick="openModal('detail', ${sp.id})" style="cursor: pointer;">${sp.tensp}</div>
    <div class="product-desc">${sp.mota}</div>
    <div class="product-price">${sp.formattedGia}đ</div>
    
    <div class="product-buttons">
        <button class="btn-cart" onclick="openModal('cart', ${sp.id})">
            <i class="fas fa-cart-plus"></i> Thêm giỏ
        </button>
        
        <button class="btn-buy" onclick="openModal('buy', ${sp.id})">
            Mua ngay
        </button>
    </div>
</div>
        </div>
        <!-- end #productGrid -->
    </div>
    <!-- end .product-layout -->

    <!-- PAGINATION: được render động bởi JS -->
    <div class="pagination" id="paginationBar"></div>

</div>
<!-- end .product-page -->

<!-- ===== MODAL SẢN PHẨM ===== -->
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

<!-- ===== MODAL SALE ===== -->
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

<jsp:include page="footer.jsp"/>

<script src="script.js"></script>
<script>
// ================================================================
//  PHÂN TRANG + BỘ LỌC + SẮP XẾP — HOÀN CHỈNH
// ================================================================

const ITEMS_PER_PAGE = 9; // Số sản phẩm mỗi trang — chỉnh tuỳ ý
let currentPage = 1;
let allCards = [];          // Toàn bộ card
let filteredCards = [];     // Card sau khi lọc/sort

// ============ TOGGLE FILTER ============
function toggleFilter(el) {
    let content = el.nextElementSibling;
    let icon = el.querySelector(".icon-toggle");
    content.classList.toggle("hide");
    if (content.classList.contains("hide")) {
        icon.classList.replace("fa-chevron-up", "fa-chevron-down");
    } else {
        icon.classList.replace("fa-chevron-down", "fa-chevron-up");
    }
}

// ============ ACTIVE SIZE ============
document.querySelectorAll(".size-item").forEach(item => {
    item.onclick = function () {
        // Click lại item đang active → bỏ chọn
        if (this.classList.contains("active")) {
            this.classList.remove("active");
        } else {
            document.querySelectorAll(".size-item").forEach(i => i.classList.remove("active"));
            this.classList.add("active");
        }
        currentPage = 1;
        applyFilters();
    };
});

// ============ ACTIVE COLOR ============
document.querySelectorAll(".color-item").forEach(item => {
    item.onclick = function () {
        if (this.classList.contains("active")) {
            this.classList.remove("active");
        } else {
            document.querySelectorAll(".color-item").forEach(i => i.classList.remove("active"));
            this.classList.add("active");
        }
        currentPage = 1;
        applyFilters();
    };
});

// ============ UPDATE PRICE ============
function updatePrice(v) {
    document.getElementById("currentPrice").innerText = "Đến: " + Number(v).toLocaleString() + "đ";
    currentPage = 1;
    applyFilters();
}

// ============ FILTER + SORT LOGIC ============
function applyFilters() {
    const grid = document.getElementById("productGrid");
    if (!grid) return;
    
    grid.style.opacity = "0.4"; // Hiệu ứng load nhẹ

    // 1. Lấy danh mục (nhiều checkbox)
    const categories = Array.from(document.querySelectorAll('.cat-filter:checked'))
                            .map(cb => cb.value.trim()); 

    // 2. Lấy giá, màu, size
    const maxPrice = document.querySelector('input[type="range"]').value;
    const color = document.querySelector('.color-item.active')?.innerText.trim() || "";
    const size = document.querySelector('.size-item.active')?.innerText.trim() || "";
    
    // 3. LẤY GIÁ TRỊ SẮP XẾP TỪ SELECT BOX
    const sortPrice = document.getElementById("sortPrice").value;

    // 4. Tạo bộ tham số gửi đi
    const params = new URLSearchParams();
    categories.forEach(cat => params.append("categories", cat));
    params.append("maxPrice", maxPrice);
    params.append("color", color);
    params.append("size", size);
    params.append("sortPrice", sortPrice); // Gửi tham số sắp xếp về Servlet

    // Tự động lấy context path (Vennshop)
    const contextPath = window.location.pathname.substring(0, window.location.pathname.indexOf("/", 2));

    fetch(contextPath + "/ProductFilterServlet?" + params.toString())
        .then(response => {
            if (!response.ok) throw new Error("Lỗi kết nối Server");
            return response.text();
        })
        .then(html => {
            grid.innerHTML = html;
            
            // Cập nhật lại mảng card để phân trang hoạt động dựa trên dữ liệu mới
            allCards = Array.from(grid.querySelectorAll('.product-card'));
            filteredCards = [...allCards];
            
            currentPage = 1; // Reset về trang 1
            renderPage(1);
            renderPagination();

            grid.style.opacity = "1";
        })
        .catch(err => {
            console.error("Lỗi AJAX:", err);
            grid.style.opacity = "1";
            grid.innerHTML = "<p style='color:#00f0ff; text-align:center;'>Có lỗi xảy ra khi tải sản phẩm!</p>";
        });
}
// ============ RENDER TRANG ============
function renderPage(page) {
    const grid = document.getElementById("productGrid");
    if (!filteredCards || filteredCards.length === 0) {
        grid.innerHTML = "<p style='text-align:center; width:100%; color:#00f0ff;'>Không tìm thấy sản phẩm phù hợp!</p>";
        return;
    }

    // Ẩn tất cả card đang có trong grid
    allCards.forEach(c => { c.style.display = "none"; });

    // Tính toán index
    const start = (page - 1) * ITEMS_PER_PAGE;
    const end = start + ITEMS_PER_PAGE;
    const pageCards = filteredCards.slice(start, end);

    // Hiển thị card của trang hiện tại
    pageCards.forEach(c => {
        c.style.display = "flex";
        grid.appendChild(c); 
    });
}

// ============ RENDER PHÂN TRANG ============
function renderPagination() {
    const totalPages = Math.ceil(filteredCards.length / ITEMS_PER_PAGE);
    const bar = document.getElementById("paginationBar");
    bar.innerHTML = "";

    if (totalPages <= 1) return; // Không cần phân trang nếu chỉ 1 trang

    // Nút «
    const prev = document.createElement("div");
    prev.className = "page-item" + (currentPage === 1 ? " disabled" : "");
    prev.innerHTML = '<i class="fas fa-angle-double-left"></i>';
    prev.onclick = () => { if (currentPage > 1) goToPage(currentPage - 1); };
    bar.appendChild(prev);

    // Số trang
    for (let i = 1; i <= totalPages; i++) {
        const item = document.createElement("div");
        item.className = "page-item" + (i === currentPage ? " active" : "");
        item.textContent = i;
        item.onclick = () => goToPage(i);
        bar.appendChild(item);
    }

    // Nút »
    const next = document.createElement("div");
    next.className = "page-item" + (currentPage === totalPages ? " disabled" : "");
    next.innerHTML = '<i class="fas fa-angle-double-right"></i>';
    next.onclick = () => { if (currentPage < totalPages) goToPage(currentPage + 1); };
    bar.appendChild(next);
}

function goToPage(page) {
    currentPage = page;
    renderPage(page);
    renderPagination();
    // Cuộn lên vùng sản phẩm
    document.querySelector(".product-layout").scrollIntoView({ behavior: "smooth", block: "start" });
}

// ============ EVENTS ============
document.addEventListener("DOMContentLoaded", () => {
    // Lưu tham chiếu tất cả card
    allCards = Array.from(document.querySelectorAll('#productGrid .product-card'));

    // Category
    document.querySelectorAll('.cat-filter').forEach(cb => {
        cb.addEventListener('change', () => { currentPage = 1; applyFilters(); });
    });

    // Price
    document.querySelector('input[type="range"]').addEventListener('input', applyFilters);

    // Sort
    document.getElementById("sortPrice").addEventListener('change', () => { currentPage = 1; applyFilters(); });

    // Lần đầu
    applyFilters();
});
</script>
</body>
</html>
