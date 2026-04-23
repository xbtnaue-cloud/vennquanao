<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*, util.DBConnection" %>

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&family=Plus+Jakarta+Sans:wght@300;500;700&display=swap" rel="stylesheet">

<style>
    :root {
        --primary: #00f0ff;
        --secondary: #7000ff;
        --success: #2ecc71;
        --danger: #ff4757;
        --bg: #061115;
        --glass: rgba(255, 255, 255, 0.03);
        --glass-heavy: rgba(10, 20, 25, 0.85);
        --border: rgba(255, 255, 255, 0.1);
        --transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
    }

    body {
        background: var(--bg);
        font-family: 'Plus Jakarta Sans', sans-serif;
        color: white;
        min-height: 100vh;
        background-image: radial-gradient(circle at 50% 50%, #0a1f25 0%, #061115 100%);
        padding: 40px 0;
    }

    .master-glass {
        position: relative;
        max-width: 800px; margin: 0 auto; padding: 35px;
        background: var(--glass-heavy); backdrop-filter: blur(40px);
        border-radius: 35px; border: 1px solid var(--border);
        box-shadow: 0 40px 100px rgba(0, 0, 0, 0.8);
        animation: fadeInDown 0.8s ease;
    }

    @keyframes fadeInDown { from { opacity: 0; transform: translateY(-30px); } to { opacity: 1; transform: translateY(0); } }

    /* NÚT BACK LIQUID */
    .btn-back {
        position: absolute; top: 30px; left: 30px;
        width: 40px; height: 40px;
        background: var(--glass); backdrop-filter: blur(10px);
        border: 1px solid var(--border); border-radius: 50%;
        display: flex; align-items: center; justify-content: center;
        color: #fff; text-decoration: none; transition: var(--transition);
    }
    .btn-back:hover { background: var(--primary); color: #000; box-shadow: 0 0 20px var(--primary); transform: scale(1.1); }

    .header-center h1 { 
        font-family: 'Orbitron'; font-size: 22px; letter-spacing: 4px; 
        text-shadow: 0 0 15px var(--primary); text-align: center;
    }

    /* TABS */
    .filter-tabs { display: flex; justify-content: center; gap: 12px; margin: 30px 0; }
    .tab-item {
        padding: 8px 22px; border-radius: 30px; background: var(--glass);
        border: 1px solid var(--border); color: #555; cursor: pointer;
        font-weight: 800; font-size: 10px; transition: 0.3s; backdrop-filter: blur(10px);
    }
    .tab-item.active { background: var(--primary); color: #000; border-color: var(--primary); box-shadow: 0 0 20px var(--primary); }

    /* ORDER CARD */
    .order-group {
        background: var(--glass); backdrop-filter: blur(10px);
        border-radius: 25px; border: 1px solid var(--border);
        padding: 20px; margin-bottom: 25px; transition: var(--transition);
    }
    .order-group:hover { border-color: var(--primary); transform: translateY(-3px); }

    /* PRODUCT ITEM */
    .product-item {
        display: flex; gap: 15px; align-items: center;
        padding: 12px; background: rgba(0,0,0,0.2);
        border-radius: 20px; border: 1px solid var(--border); margin-bottom: 10px;
    }
    .product-img { width: 60px; height: 60px; border-radius: 12px; border: 1px solid var(--border); object-fit: cover; }

    /* TAGS LIQUID (SIZE, COLOR, QUANTITY) - ĐÃ CHO XUỐNG DƯỚI */
    .liquid-tag {
        padding: 3px 10px; border-radius: 8px; font-size: 8px; font-weight: 800;
        backdrop-filter: blur(5px); border: 1px solid var(--border); display: inline-flex;
    }
    .tag-size { color: var(--primary); background: rgba(0, 240, 255, 0.1); border-color: var(--primary); }
    .tag-color { color: #ff79c6; background: rgba(255, 121, 198, 0.1); border-color: #ff79c6; }
    .tag-qty { color: #fff; background: rgba(255, 255, 255, 0.05); box-shadow: 0 0 10px rgba(0,240,255,0.1); }

    /* STATUS BADGE */
    .status-tag { font-size: 8px; font-weight: 900; padding: 4px 12px; border-radius: 12px; border: 1px solid currentColor; }

    /* NÚT MUA LẠI */
    .btn-reorder {
        padding: 10px 25px; border-radius: 12px; 
        background: linear-gradient(45deg, var(--primary), var(--secondary));
        color: #000; font-weight: 900; font-size: 10px; text-decoration: none; 
        transition: 0.3s; box-shadow: 0 8px 15px rgba(0, 240, 255, 0.3);
    }

    /* EMPTY STATE VỚI EMOJI LỎNG */
    .empty-ghost {
        text-align: center; padding: 60px 0; animation: float 3s ease-in-out infinite;
    }
    .empty-ghost span { font-size: 80px; display: block; filter: drop-shadow(0 0 20px var(--primary)); opacity: 0.2; }
    @keyframes float { 0%, 100% { transform: translateY(0); } 50% { transform: translateY(-15px); } }

    .reason-box {
        margin-top: 15px; padding: 12px; background: rgba(255, 71, 87, 0.05);
        border-radius: 15px; font-size: 11px; color: #ffbcbc; border-left: 3px solid var(--danger);
    }
    /* HIỆU ỨNG HOVER LIQUID BLOOM CHO NÚT MUA LẠI */
.btn-reorder {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    padding: 10px 25px;
    border-radius: 12px;
    background: linear-gradient(45deg, var(--primary), var(--secondary));
    color: #000;
    font-weight: 900;
    font-size: 10px;
    text-decoration: none;
    text-transform: uppercase;
    letter-spacing: 1px;
    transition: all 0.5s cubic-bezier(0.23, 1, 0.32, 1);
    position: relative;
    overflow: hidden;
    z-index: 1;
    box-shadow: 0 4px 15px rgba(0, 240, 255, 0.2);
}

.btn-reorder:hover {
    transform: translateY(-3px) scale(1.05);
    color: #fff; /* Chữ chuyển trắng cho nổi trên nền tím sáng */
    box-shadow: 0 15px 30px rgba(112, 0, 255, 0.4), 
                0 0 20px rgba(0, 240, 255, 0.6);
    filter: brightness(1.2);
}

/* Hiệu ứng luồng sáng chạy ngầm bên trong nút */
.btn-reorder::before {
    content: '';
    position: absolute;
    top: 0;
    left: -100%;
    width: 100%;
    height: 100%;
    background: linear-gradient(
        90deg,
        transparent,
        rgba(255, 255, 255, 0.4),
        transparent
    );
    transition: 0.5s;
    z-index: -1;
}

.btn-reorder:hover::before {
    left: 100%;
}

/* Hiệu ứng nhịp đập Neon nhẹ */
@keyframes pulse-neon {
    0% { box-shadow: 0 0 10px rgba(0, 240, 255, 0.2); }
    50% { box-shadow: 0 0 20px rgba(0, 240, 255, 0.5); }
    100% { box-shadow: 0 0 10px rgba(0, 240, 255, 0.2); }
}

.btn-reorder {
    animation: pulse-neon 2s infinite;
}

/* CSS cho bộ chọn sao kiểu TikTok */
.star-rating-wrapper {
    display: flex;
    justify-content: center;
    gap: 15px;
    margin-bottom: 25px;
    font-size: 30px;
}

.star-rating-wrapper i {
    color: rgba(255, 255, 255, 0.2); /* Mặc định sao xám */
    cursor: pointer;
    transition: all 0.3s ease;
    filter: drop-shadow(0 0 0px transparent);
}

/* Khi sao được chọn hoặc đang hover */
.star-rating-wrapper i.active,
.star-rating-wrapper i:hover,
.star-rating-wrapper i:hover ~ i {
    color: #ffd700; /* Màu vàng Gold */
    filter: drop-shadow(0 0 8px #ffd700); /* Hiệu ứng tỏa sáng Neon */
    transform: scale(1.2);
}

/* Custom nút Upload ảnh cho sang */
.upload-btn-wrapper {
    position: relative;
    overflow: hidden;
    display: inline-block;
    width: 100%;
}

.btn-upload {
    border: 1px dashed var(--primary);
    color: var(--primary);
    background-color: transparent;
    padding: 10px;
    border-radius: 10px;
    width: 100%;
    font-size: 12px;
    font-weight: bold;
}

.upload-btn-wrapper input[type=file] {
    font-size: 100px;
    position: absolute;
    left: 0;
    top: 0;
    opacity: 0;
    cursor: pointer;
}
</style>

<div class="master-glass">
    <a href="index.jsp" class="btn-back"><i class="fas fa-arrow-left"></i></a>
    
    <div class="header-center">
        <h1>LỊCH SỬ MUA SẮM</h1>
        <p style="color: var(--primary); font-size: 9px; letter-spacing: 3px; font-weight: 700; text-align:center;">VENNSHOP ARCHIVE</p>
    </div>

    <div class="filter-tabs">
    <div class="tab-item active" onclick="filterOrder('all', this)">TẤT CẢ</div>
    <div class="tab-item" onclick="filterOrder('dagiao', this)">ĐÃ NHẬN</div>
    <div class="tab-item" onclick="filterOrder('huy', this)">ĐÃ HỦY</div>
    <div class="tab-item" onclick="filterOrder('reviewed', this)" style="border-color: #ffd700; color: #ffd700;">ĐÃ ĐÁNH GIÁ ⭐</div>
</div>

    <div class="history-list" id="history-container">
   <%
    // Lấy ID khách hàng từ session
    Integer cusID = (Integer) session.getAttribute("customerID");
    if(cusID == null) { response.sendRedirect("login.jsp"); return; }
    String mainPName = "";
    String mainSize = "";
    String mainColor = "";
    boolean isFirst = true;
    boolean hasData = false;
    try (Connection conn = DBConnection.getConnection()) {
        // SQL mới: Kết nối bảng đơn hàng với bảng Reviews qua cột orderId
        String sqlOrder = "SELECT d.*, r.id as review_id FROM donhang d " +
                         "LEFT JOIN Reviews r ON d.id = r.orderId " +
                         "WHERE d.khachhang_id = ? AND d.trangthai IN ('dagiao', 'huy') " +
                         "ORDER BY d.ngaydat DESC";
                         
        PreparedStatement psOrder = conn.prepareStatement(sqlOrder);
        psOrder.setInt(1, cusID);
        ResultSet rsOrder = psOrder.executeQuery();

        while(rsOrder.next()){
            hasData = true;
            // ĐƯA DÒNG NÀY VÀO ĐÂY ĐỂ MỖI ĐƠN HÀNG ĐỀU LẤY ĐƯỢC TÊN SP
            isFirst = true; 
            
            int orderId = rsOrder.getInt("id");
            int reviewId = rsOrder.getInt("review_id");
            String st = rsOrder.getString("trangthai");
            String filterStatus = (reviewId > 0) ? "reviewed" : st;
%>
    <div class="order-group order-item" data-status="<%=st%> <%=filterStatus%>">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
                <span style="font-size: 11px; opacity: 0.5;"><i class="far fa-calendar-alt"></i> <%= new java.text.SimpleDateFormat("dd/MM/yyyy").format(rsOrder.getTimestamp("ngaydat")) %></span>
                <span class="status-tag" style="color: <%= st.equals("dagiao") ? "var(--success)" : "var(--danger)" %>">
                    <%= st.equals("dagiao") ? "Đã nhận" : "Đã hủy" %>
                </span>
            </div>

            <%
                String sqlDetail = "SELECT ct.*, sp.tensp, sp.hinhanh, sz.ten_size, m.ten_mau " +
                                 "FROM chitietdonhang ct JOIN sanpham sp ON ct.sanpham_id = sp.id " +
                                 "LEFT JOIN size sz ON ct.size_id = sz.id LEFT JOIN mau m ON ct.mau_id = m.id " +
                                 "WHERE ct.donhang_id = ?";
                PreparedStatement psDetail = conn.prepareStatement(sqlDetail);
                psDetail.setInt(1, orderId);
                ResultSet rsDetail = psDetail.executeQuery();
                while(rsDetail.next()){
                    // "Cất" dữ liệu của sản phẩm đầu tiên vào biến để dùng cho nút ở dưới
                    if(isFirst) {
                        mainPName = rsDetail.getString("tensp");
                        mainSize = rsDetail.getString("ten_size") != null ? rsDetail.getString("ten_size") : "M";
                        mainColor = rsDetail.getString("ten_mau") != null ? rsDetail.getString("ten_mau") : "Basic";
                        isFirst = false;
                    }
            %>
                <div class="product-item">
                    <img src="images/<%= rsDetail.getString("hinhanh") %>" class="product-img" onerror="this.src='https://placehold.co/100x100?text=VENN'">
                    <div class="product-info" style="flex:1;">
                        <b style="margin-bottom: 10px;"><%= rsDetail.getString("tensp") %></b>
                        <div style="display: flex; gap: 6px; align-items: center;">
                            <span class="liquid-tag tag-size"><%= rsDetail.getString("ten_size") != null ? rsDetail.getString("ten_size") : "M" %></span>
                            <span class="liquid-tag tag-color"><%= rsDetail.getString("ten_mau") != null ? rsDetail.getString("ten_mau") : "Basic" %></span>
                            <span class="liquid-tag tag-qty">x<%= rsDetail.getInt("soluong") %></span>
                        </div>
                    </div>
                    <div style="font-weight: 900; color: var(--primary); font-size: 14px;">
                        <%= String.format("%,.0f", rsDetail.getDouble("gia")) %>₫
                    </div>
                </div>
            <% } // Kết thúc vòng lặp sản phẩm %>

            <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-top: 20px; padding-top: 15px; border-top: 1px dashed var(--border);">
                <div>
                    <span style="font-size: 9px; opacity: 0.5; display: block; margin-bottom: 3px;">TỔNG THANH TOÁN</span>
                    <b style="color: var(--primary); font-size: 18px; font-weight: 900;"><%= String.format("%,.0f", rsOrder.getDouble("tongtien")) %>₫</b>
                </div>

                <div style="display: flex; gap: 10px;">
                    <% if(st.equals("dagiao")) { %>
                        <% if(reviewId > 0) { %>
                            <a href="ReviewController?action=viewAll" class="btn-reorder" 
                               style="background: var(--glass); color: #ffd700; border: 1px solid #ffd700; box-shadow: 0 0 15px rgba(255,215,0,0.2);">
                               XEM ĐÁNH GIÁ
                            </a>
                        <% } else { %>
                            <%-- SỬ DỤNG BIẾN mainPName ĐÃ LƯU Ở TRÊN - ĐẢM BẢO BẤM ĐƯỢC --%>
                            <button class="btn-reorder" 
                                    style="background: var(--glass); color: var(--primary); border: 1px solid var(--primary); box-shadow: none;" 
                                    onclick="openReviewModal('<%= orderId %>', '<%= mainPName %>', '<%= mainSize %>', '<%= mainColor %>')">
                                ĐÁNH GIÁ
                            </button>
                        <% } %>
                    <% } %>
                    
                    <a href="index.jsp" class="btn-reorder">MUA LẠI</a>
                </div>
            </div>
            
            <% if(st.equals("huy")) { %>
                <div class="reason-box">
                    <i class="fas fa-info-circle"></i> <b>Lý do hủy:</b> <%= rsOrder.getString("ly_do_huy") != null ? rsOrder.getString("ly_do_huy") : "Hệ thống ghi nhận" %>
                </div>
            <% } %>
        </div>
    <% 
            }
            if(!hasData) {
    %>
        <div class="empty-ghost">
            <span>👻</span>
            <p style="margin-top: 20px; opacity: 0.5; font-size: 12px;">Ní chưa có đơn hàng nào ở đây hết...</p>
            <a href="index.jsp" style="color: var(--primary); text-decoration: none; font-size: 11px; font-weight: 800; margin-top: 20px; display: inline-block;">ĐI SĂN ĐỒ NGAY ➔</a>
        </div>
    <%
            }
        } catch(Exception e) { e.printStackTrace(); } 
    %>
    </div>
</div>

<div id="reviewModal" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.85); z-index:9999; align-items:center; justify-content:center; backdrop-filter: blur(15px);">
    <div class="master-glass" style="width: 90%; max-width: 450px; position: relative; border: 1px solid var(--primary);">
        <button onclick="closeReviewModal()" style="position:absolute; right:20px; top:20px; background:none; border:none; color:#fff; cursor:pointer; font-size: 18px;">
            <i class="fas fa-times"></i>
        </button>
        
        <h2 style="font-family:'Orbitron'; color:var(--primary); font-size:18px; text-align:center; letter-spacing: 2px;">ĐÁNH GIÁ TRẢI NGHIỆM</h2>
        <p style="color: var(--primary); font-size: 8px; letter-spacing: 3px; text-align:center; opacity: 0.6; margin-top: 5px;">VENNSHOP FEEDBACK</p>
        
        <form action="ReviewController" method="POST" enctype="multipart/form-data" style="margin-top:25px;">
            <input type="hidden" name="action" value="addReview">
            
            <input type="hidden" name="orderId" id="modalOrderId">
            <input type="hidden" name="productName" id="modalProductName">
            <input type="hidden" name="productSize" id="modalProductSize">
            <input type="hidden" name="productColor" id="modalProductColor">
            
            <input type="hidden" name="stars" id="selectedStars" value="5">

            <p style="font-size:11px; opacity:0.6; margin-bottom:12px; text-align:center;">Chạm vào sao để đánh giá:</p>
            
            <div class="star-rating-wrapper">
                <i class="fas fa-star active" data-value="1"></i>
                <i class="fas fa-star active" data-value="2"></i>
                <i class="fas fa-star active" data-value="3"></i>
                <i class="fas fa-star active" data-value="4"></i>
                <i class="fas fa-star active" data-value="5"></i>
            </div>

            <textarea name="content" placeholder="Sản phẩm mặc lên có cháy không ní? Chia sẻ ở đây nhé..." required 
                      style="width:100%; height:110px; background:rgba(255,255,255,0.05); border:1px solid var(--border); border-radius:18px; color:#fff; padding:15px; font-family:inherit; resize:none; margin-bottom:15px; outline: none; transition: 0.3s;"></textarea>
            
            <div class="upload-btn-wrapper">
                <button type="button" class="btn-upload">
                    <i class="fas fa-camera"></i> <span id="fileNameLabel">THÊM ẢNH THỰC TẾ</span>
                </button>
                <input type="file" name="image" accept="image/*" onchange="document.getElementById('fileNameLabel').innerText = this.files[0].name" />
            </div>

            <button type="submit" class="btn-reorder" style="width:100%; padding:15px; margin-top:20px; cursor: pointer;">
                GỬI ĐÁNH GIÁ NGAY
            </button>
        </form>
    </div>
</div>

<script>
    function filterOrder(status, btn) {
    	document.querySelectorAll('.tab-item').forEach(tab => tab.classList.remove('active'));
        btn.classList.add('active');

        const items = document.querySelectorAll('.order-item');
        let visibleCount = 0;

        items.forEach(item => {
            const itemStatus = item.getAttribute('data-status');
            // Logic: Nếu là 'all' hoặc trong data-status có chứa từ khóa (vd: 'reviewed' hoặc 'dagiao')
            if(status === 'all' || itemStatus.includes(status)) {
                item.style.display = 'block';
                visibleCount++;
            } else {
                item.style.display = 'none';
            }
        });

        // Xử lý hiện emoji nếu sau khi lọc không có đơn nào
        const ghost = document.querySelector('.empty-ghost');
        if(visibleCount === 0) {
            if(!ghost) {
                const newGhost = document.createElement('div');
                newGhost.className = 'empty-ghost';
                newGhost.innerHTML = '<span>👻</span><p style="margin-top:20px; opacity:0.5; font-size:12px;">Trống trơn luôn ní ơi...</p>';
                document.getElementById('history-container').appendChild(newGhost);
            }
        } else if (ghost) {
            ghost.remove();
        }
    }
    
    function openReviewModal(orderId, name, size, color) {
        document.getElementById('modalOrderId').value = orderId;
        document.getElementById('modalProductName').value = name;
        
        // Sửa ID ở đây cho khớp với ID trong Form Modal (modalProductSize / modalProductColor)
        document.getElementById('modalProductSize').value = size; 
        document.getElementById('modalProductColor').value = color; 
        
        document.getElementById('reviewModal').style.display = 'flex';
    }

    function closeReviewModal() {
        document.getElementById('reviewModal').style.display = 'none';
    }

    // Đóng modal khi click ra ngoài vùng chứa
    window.onclick = function(event) {
        const modal = document.getElementById('reviewModal');
        if (event.target == modal) {
            closeReviewModal();
        }
    }
    
    document.querySelectorAll('.star-rating-wrapper i').forEach(star => {
        star.addEventListener('click', function() {
            let val = this.getAttribute('data-value');
            document.getElementById('selectedStars').value = val;
            
            // Reset tất cả sao về xám
            document.querySelectorAll('.star-rating-wrapper i').forEach(s => {
                s.classList.remove('active');
            });
            
            // Thêm class active cho các sao từ trái qua đến sao được click
            document.querySelectorAll('.star-rating-wrapper i').forEach(s => {
                if (s.getAttribute('data-value') <= val) {
                    s.classList.add('active');
                }
            });
        });
    });
</script>