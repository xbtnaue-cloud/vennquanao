<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, util.DBConnection" %>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<%
    // 1. Khởi tạo các biến mặc định
    int cartCount = 0;
    int notifyCount = 0;
    
    // Lấy thông tin từ Session
    Integer curId = (Integer) session.getAttribute("customerID");
    String customerName = (String) session.getAttribute("customerName");
    String role = (String) session.getAttribute("role");
    
    // Lấy ảnh đại diện từ session (đã được Servlet cập nhật khi đổi ảnh)
    String customerAvatar = (String) session.getAttribute("customerAvatar");

    // 2. Chỉ truy vấn Database nếu người dùng đã đăng nhập
    if (curId != null) {
        try (Connection conn = util.DBConnection.getConnection()) {
            // Lấy số lượng sản phẩm trong giỏ hàng
            String sqlCart = "SELECT COUNT(*) FROM giohang WHERE khachhang_id = ?";
            try (PreparedStatement psCart = conn.prepareStatement(sqlCart)) {
                psCart.setInt(1, curId);
                try (ResultSet rsCart = psCart.executeQuery()) {
                    if (rsCart.next()) cartCount = rsCart.getInt(1);
                }
            }

            // Lấy số lượng thông báo chưa đọc
            String sqlNotify = "SELECT COUNT(*) FROM thongbao WHERE khachhang_id = ? AND is_read = 0";
            try (PreparedStatement psNotify = conn.prepareStatement(sqlNotify)) {
                psNotify.setInt(1, curId);
                try (ResultSet rsNotify = psNotify.executeQuery()) {
                    if (rsNotify.next()) notifyCount = rsNotify.getInt(1);
                }
            }
            
            // Nếu session chưa có avatar (ví dụ mới đăng nhập), lấy từ DB luôn cho chắc
            if (customerAvatar == null) {
                String sqlAvatar = "SELECT avatar FROM taikhoan_khach WHERE id = ?";
                try (PreparedStatement psAvt = conn.prepareStatement(sqlAvatar)) {
                    psAvt.setInt(1, curId);
                    try (ResultSet rsAvt = psAvt.executeQuery()) {
                        if (rsAvt.next()) {
                            customerAvatar = rsAvt.getString("avatar");
                            // Lưu vào session để dùng cho các trang sau
                            session.setAttribute("customerAvatar", customerAvatar);
                        }
                    }
                }
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        }
    }
%>
<style>
/* ── RESET CƠ BẢN ── */
* { box-sizing: border-box; }

body { padding-top: 100px; }

/* ── HEADER ── */
.glass-header-wrapper {
    position: fixed;
    top: 20px;
    left: 50%;
    transform: translateX(-50%);
    width: 95%;
    max-width: 1400px;
    z-index: 1000;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
}

.glass-navbar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 12px 30px;
    border-radius: 40px;
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    border: 1px solid rgba(255,255,255,0.2);
    border-top: 1px solid rgba(255,255,255,0.4);
    border-left: 1px solid rgba(255,255,255,0.4);
    box-shadow: 0 15px 35px rgba(0,0,0,0.2), inset 0 0 15px rgba(255,255,255,0.05);
}

/* ── LOGO ── */
.glass-navbar .logo a {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 45px;
    height: 45px;
    border-radius: 50%;
    overflow: hidden;
    border: 2px solid rgba(255,255,255,0.2);
    transition: transform 0.3s, box-shadow 0.3s;
    background: #fff;
}
.glass-navbar .logo img {
    width: 100%; height: 100%; object-fit: cover;
}
.glass-navbar .logo a:hover {
    transform: scale(1.1) rotate(5deg);
    box-shadow: 0 0 15px rgba(0,240,255,0.5);
    border-color: #00f0ff;
}

/* ── MENU ── */
.glass-navbar .menu { display: flex; gap: 10px; }
.glass-navbar .menu a {
    text-decoration: none;
    color: rgba(255,255,255,0.8);
    font-size: 15px;
    font-weight: 500;
    padding: 8px 20px;
    border-radius: 25px;
    border: 1px solid transparent;
    background: transparent;
    transition: all 0.3s ease;
}
.glass-navbar .menu a:hover,
.glass-navbar .menu a.active {
    color: #00f0ff;
    background: rgba(255,255,255,0.1);
    border: 1px solid #00f0ff;
    box-shadow: 0 0 12px rgba(0,240,255,0.4), inset 0 0 8px rgba(0,240,255,0.2);
    text-shadow: 0 0 8px rgba(0,240,255,0.5);
}

/* ── TOOLS ── */
.glass-navbar .header-tools { display: flex; align-items: center; gap: 20px; }

/* ── SEARCH ── */
.search-box { position: relative; display: flex; align-items: center; }
.search-box input {
    padding: 10px 40px 10px 20px;
    border-radius: 25px;
    background: rgba(255,255,255,0.08);
    border: 1px solid rgba(255,255,255,0.15);
    color: #fff;
    outline: none;
    width: 200px;
    font-size: 14px;
    transition: all 0.4s ease;
}
.search-box input::placeholder { color: rgba(255,255,255,0.5); }
.search-box input:focus {
    width: 260px;
    background: rgba(255,255,255,0.15);
    border-color: #00f0ff;
    box-shadow: 0 0 15px rgba(0,240,255,0.2);
}
.search-box button {
    position: absolute; right: 15px;
    background: none; border: none;
    color: rgba(255,255,255,0.6); font-size: 16px; cursor: pointer; transition: 0.3s;
}
.search-box button:hover { color: #00f0ff; }

/* ── ACCOUNT ACTIONS ── */
.account-actions { display: flex; gap: 15px; }

.icon-btn {
    color: rgba(255,255,255,0.8);
    font-size: 18px;
    width: 42px; height: 42px;
    display: flex; align-items: center; justify-content: center;
    border-radius: 50%;
    background: rgba(255,255,255,0.05);
    border: 1px solid rgba(255,255,255,0.15);
    text-decoration: none;
    transition: all 0.3s ease;
}
.icon-btn:hover {
    background: rgba(255,255,255,0.2);
    color: #00f0ff;
    transform: translateY(-3px);
    box-shadow: 0 8px 20px rgba(0,0,0,0.2), 0 0 10px rgba(0,240,255,0.4);
    border-color: #00f0ff;
}

/* ── BADGE SỐ ── */
.cart-badge {
    position: absolute;
    top: -5px; right: -8px;
    width: 18px; height: 18px;
    display: flex; align-items: center; justify-content: center;
    background: rgba(0,240,255,0.3);
    backdrop-filter: blur(8px);
    color: #00f0ff;
    border: 1px solid rgba(0,240,255,0.6);
    font-size: 10px; font-weight: bold;
    border-radius: 50%;
    box-shadow: 0 0 10px rgba(0,240,255,0.5);
    transition: all 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
    user-select: none; pointer-events: none;
}

/* ── POPUP GLASS CHUNG ── */
.vnn-popup-glass {
    display: none;
    position: absolute;
    top: 60px; right: -10px;
    width: 240px;
    background: rgba(6,31,37,0.8);
    backdrop-filter: blur(25px) saturate(180%);
    -webkit-backdrop-filter: blur(25px) saturate(180%);
    border: 1px solid rgba(0,240,255,0.2);
    border-radius: 24px;
    padding: 12px;
    box-shadow: 0 20px 50px rgba(0,0,0,0.6), inset 0 0 20px rgba(0,240,255,0.05);
    z-index: 9999;
    transform-origin: top right;
}
.vnn-popup-glass.show {
    display: block;
    animation: vnnScaleIn 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}
@keyframes vnnScaleIn {
    from { opacity: 0; transform: scale(0.8) translateY(-20px); }
    to   { opacity: 1; transform: scale(1) translateY(0); }
}

/* ── USER POPUP ── */
.vnn-username {
    color: #00f0ff; font-size: 16px; font-weight: 700;
    display: block; padding: 10px 0; text-align: center;
    text-transform: capitalize;
    text-shadow: 0 0 10px rgba(0,240,255,0.5);
}
.vnn-sep { border: none; border-top: 1px solid rgba(255,255,255,0.1); margin: 5px 10px; }
.vnn-nav a {
    display: flex !important; align-items: center; gap: 12px;
    color: rgba(255,255,255,0.7) !important;
    text-decoration: none !important;
    padding: 12px 15px !important; font-size: 14px !important;
    border-radius: 16px !important; transition: all 0.3s ease !important; margin: 2px 0;
}
.vnn-nav a:hover {
    background: rgba(0,240,255,0.1) !important;
    color: #00f0ff !important;
    transform: translateX(5px);
    box-shadow: inset 0 0 10px rgba(0,240,255,0.1);
}
.vnn-nav a i { font-size: 16px; width: 24px; text-align: center; transition: transform 0.3s ease; }
.vnn-nav a:hover i { transform: scale(1.2); }
.vnn-logout { color: rgba(255,255,255,0.7) !important; margin-top: 5px !important; transition: all 0.3s ease !important; }
.vnn-nav a.vnn-logout:hover {
    background: rgba(255,77,77,0.15) !important; color: #ff4d4d !important;
    border: 1px solid rgba(255,77,77,0.4) !important;
    box-shadow: 0 0 15px rgba(255,77,77,0.3), inset 0 0 10px rgba(255,77,77,0.1) !important;
    transform: translateX(5px);
}
.vnn-nav a.vnn-logout:hover i { color: #ff4d4d !important; transform: scale(1.2) rotate(-10deg); }

/* ── NOTIFY DROPDOWN ── */
#notify-dropdown {
    width: 340px !important;
    border-radius: 24px;
    background: rgba(6,20,28,0.95);
    border: 1px solid rgba(0,240,255,0.3);
    box-shadow: 0 25px 80px rgba(0,0,0,0.8), inset 0 0 20px rgba(0,240,255,0.05);
    padding: 0;
    overflow: hidden;
}

/* ── HEADER CỦA DROPDOWN ── */
.notify-header {
    padding: 14px 18px;
    border-bottom: 1px solid rgba(255,255,255,0.08);
    font-weight: 700; color: #00f0ff; font-size: 13px;
    display: flex; align-items: center; gap: 10px;
    letter-spacing: 0.05em;
}

/* ── 2 DÒNG CONV ROW — FIX HOÀN TOÀN ── */
.conv-row {
    margin: 8px;
    border-radius: 14px;
    background: rgba(255,255,255,0.04);
    border: 1px solid rgba(255,255,255,0.08);
    cursor: pointer;
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 13px 16px;
    transition: all 0.25s ease;
    text-decoration: none;
}
.conv-row:hover {
    background: rgba(0,240,255,0.08);
    border-color: rgba(0,240,255,0.4);
    transform: translateX(4px);
}
/* Phần trái: icon + label */
.conv-row-left {
    display: flex;
    align-items: center;
    gap: 10px;
}
.conv-row-left i {
    font-size: 15px;
    color: #00f0ff;
    width: 18px;
    text-align: center;
    flex-shrink: 0;
}
.conv-row-label {
    font-size: 13px;
    font-weight: 500;
    color: #ffffff;
    line-height: 1;
}
/* Badge số — TÁCH RIÊNG KHÔNG DÙNG .conv-row span */
.conv-badge {
    background: #ff4d4d;
    color: #fff;
    font-size: 10px;
    font-weight: 700;
    padding: 2px 7px;
    border-radius: 20px;
    min-width: 20px;
    text-align: center;
    display: none; /* JS sẽ show khi có số */
    flex-shrink: 0;
}

/* ── BACK BTN ── */
.back-btn {
    cursor: pointer; color: #00f0ff; transition: 0.3s; font-size: 13px;
}
.back-btn:hover { transform: scale(1.2); }

/* ── NOTIFY CONTENT LIST ── */
#notify-content-list {
    display: none;
    overflow-y: auto;
}
#notify-content-list::-webkit-scrollbar { width: 4px; }
#notify-content-list::-webkit-scrollbar-thumb {
    background: rgba(0,240,255,0.3); border-radius: 10px;
}

/* ── CHAT INPUT ── */
.chat-input-area {
    display: flex; gap: 8px; padding: 10px 12px;
    background: rgba(255,255,255,0.03);
    border-top: 1px solid rgba(255,255,255,0.08);
    flex-shrink: 0;
}
.chat-input-area input {
    flex: 1;
    background: rgba(255,255,255,0.08);
    border: 1px solid rgba(0,240,255,0.2);
    border-radius: 20px;
    padding: 8px 14px;
    color: #fff; font-size: 13px; outline: none;
    transition: border-color 0.2s;
}
.chat-input-area input:focus { border-color: rgba(0,240,255,0.6); }
.chat-input-area input::placeholder { color: rgba(255,255,255,0.35); }
.chat-input-area button {
    background: #00f0ff; border: none;
    width: 34px; height: 34px; border-radius: 50%;
    color: #000; cursor: pointer; transition: 0.25s; flex-shrink: 0;
    display: flex; align-items: center; justify-content: center; font-size: 13px;
}
.chat-input-area button:hover { transform: scale(1.1); box-shadow: 0 0 10px #00f0ff; }

/* ── CHUÔNG RUNG ── */
@keyframes vnn-ring {
    0%   { transform: rotate(0); }
    15%  { transform: rotate(25deg); }
    30%  { transform: rotate(-20deg); }
    45%  { transform: rotate(15deg); }
    60%  { transform: rotate(-10deg); }
    75%  { transform: rotate(5deg); }
    100% { transform: rotate(0); }
}
.fa-bell { display: inline-block; transform-origin: top center; }
.product-card-msg img {
    display: block;
    border-bottom: 1px solid rgba(255,255,255,0.1);
}
</style>

<header class="glass-header-wrapper">
    <div class="glass-navbar">

        <div class="logo">
            <a href="index.jsp"><img src="images/logo1.jpg" alt="Logo"></a>
        </div>

        <nav class="menu">
            <a href="index.jsp">Trang chủ</a>
            <a href="products.jsp">Sản phẩm</a>
            <a href="ao.jsp">Áo</a>
            <a href="quan.jsp">Quần</a>
            <a href="lienhe.jsp">Liên hệ</a>
            <a href="gioithieu.jsp">Giới thiệu</a>
        </nav>

        <div class="header-tools">

            <form action="search_results.jsp" method="GET" class="search-box">
                <input type="text" name="query" placeholder="Tìm kiếm sản phẩm..." required>
                <button type="submit"><i class="fas fa-search"></i></button>
            </form>

            <div class="account-actions">

                <%-- ── GIỎ HÀNG ── --%>
                <a href="cart.jsp" class="icon-btn" title="Giỏ hàng" style="position:relative;">
                    <i class="fas fa-shopping-cart"></i>
                    <span id="cart-badge" class="cart-badge"
                          style="<%= cartCount > 0 ? "display:flex" : "display:none" %>">
                        <%= cartCount %>
                    </span>
                </a>

                <%-- ── CHUÔNG THÔNG BÁO ── --%>
                <div class="notification-wrapper" style="position:relative;">
                    <a href="javascript:void(0)" class="icon-btn" title="Thông báo" onclick="toggleNotify()">
                        <i class="fas fa-bell"></i>
                        <span id="notify-count" class="cart-badge"
                              style="background:#ff4d4d;border-color:#ff4d4d;<%= notifyCount > 0 ? "display:flex" : "display:none" %>">
                            <%= notifyCount %>
                        </span>
                    </a>

                    <%-- DROPDOWN THÔNG BÁO --%>
                    <div id="notify-dropdown" class="vnn-popup-glass" style="right:0;">

                        <%-- Tiêu đề dropdown --%>
                        <div class="notify-header">
                            <i id="notify-back" class="fas fa-chevron-left back-btn"
                               style="display:none;" onclick="showMainNotify()"></i>
                            <span id="notify-title">THÔNG BÁO &amp; TIN NHẮN</span>
                        </div>

                        <%-- Menu chọn 2 loại --%>
                        <div id="notify-main-menu" style="padding:6px 0 10px;">

                            <div class="conv-row" onclick="openPanel('thongbao')">
                                <div class="conv-row-left">
                                    <i class="fas fa-bell"></i>
                                    <span class="conv-row-label">Thông báo hệ thống</span>
                                </div>
                                <div class="conv-badge" id="tb-dot"
                                     style="<%= notifyCount > 0 ? "display:block" : "display:none" %>">
                                    <%= notifyCount %>
                                </div>
                            </div>

                            <div class="conv-row" onclick="openPanel('tinnhan')">
                                <div class="conv-row-left">
                                    <i class="fas fa-comments"></i>
                                    <span class="conv-row-label">Nhắn tin với Shop</span>
                                </div>
                                <div class="conv-badge" id="chat-dot" style="display:none;"></div>
                            </div>

                        </div>

                        <%-- Vùng nội dung (thông báo hoặc chat) --%>
                        <div id="notify-content-list"></div>

                    </div>
                </div>

                <%-- ── TÀI KHOẢN ── --%>
                <% if (customerName == null) { %>
    <a href="login.jsp" class="icon-btn" title="Đăng nhập">
        <i class="fas fa-user"></i>
    </a>
<% } else { %>
    <div style="position:relative;display:inline-block;">
        <a href="javascript:void(0)" class="icon-btn" id="user-trigger-btn" 
           title="Tài khoản" 
           style="overflow:hidden; padding:0; border: 2px solid #00f0ff;">
            
            <%-- Logic hiển thị ảnh đại diện --%>
            <% if (customerAvatar != null && !customerAvatar.isEmpty()) { %>
                <img src="images/<%= customerAvatar %>" 
                     style="width:100%; height:100%; object-fit:cover; display:block;">
            <% } else { %>
                <i class="fas fa-user-check" style="color:#00f0ff;"></i>
            <% } %>
            
        </a>

        <%-- Menu Popup Glass --%>
        <div id="vnn-user-popup" class="vnn-popup-glass">
            <span class="vnn-username">Hi, <%= customerName %></span>
            <hr class="vnn-sep">
            <nav class="vnn-nav">
                <a href="profile.jsp"><i class="fas fa-id-card"></i> Hồ sơ cá nhân</a>
                <a href="don_hang.jsp"><i class="fas fa-box"></i> Đơn hàng</a>
                <a href="lich_su_don_hang.jsp"><i class="fas fa-history"></i> Lịch sử</a>
                <a href="${pageContext.request.contextPath}/vouchers.jsp"
                   style="color:#ffca28;font-weight:bold;">
                    <i class="fas fa-ticket-alt"></i> VOUCHER
                </a>
                <hr class="vnn-sep">
                <a href="LogoutServletkhachhang" class="vnn-logout">
                    <i class="fas fa-sign-out-alt"></i> Đăng xuất
                </a>
            </nav>
        </div>
    </div>
                <% } %>

            </div><%-- /.account-actions --%>
        </div><%-- /.header-tools --%>
    </div><%-- /.glass-navbar --%>
</header>

<script>
const contextPath = window.location.origin + '${pageContext.request.contextPath}'; 
const IS_LOGGED_IN = <%= customerName != null ? "true" : "false" %>;

/* ══ KHỞI TẠO ══ */
document.addEventListener("DOMContentLoaded", function () {
    if (IS_LOGGED_IN) {
        fetchUnreadCounts();
        setInterval(fetchUnreadCounts, 10000);
    }
    // Active menu link
    let cur = window.location.pathname.split("/").pop() || "index.jsp";
    document.querySelectorAll(".menu a").forEach(a => {
        if (a.getAttribute("href") === cur) a.classList.add("active");
    });
});

/* ══ POPUP TÀI KHOẢN ══ */
document.addEventListener("click", function (e) {
    const btn   = document.getElementById("user-trigger-btn");
    const popup = document.getElementById("vnn-user-popup");
    if (!btn || !popup) return;
    if (btn.contains(e.target))        popup.classList.toggle("show");
    else if (!popup.contains(e.target)) popup.classList.remove("show");
});

/* ══ CLICK NGOÀI ĐÓNG NOTIFY ══ */
document.addEventListener("click", function (e) {
    const wrap  = document.querySelector(".notification-wrapper");
    const panel = document.getElementById("notify-dropdown");
    if (wrap && !wrap.contains(e.target) && panel && panel.classList.contains("show")) {
        panel.classList.remove("show");
        showMainNotify();
    }
});

/* ══ LẤY SỐ CHƯA ĐỌC (badge) ══ */
function fetchUnreadCounts() {
    if (!IS_LOGGED_IN) return;

    // Sử dụng Promise.all để lấy cả 2 dữ liệu cùng lúc rồi mới tính tổng
    Promise.all([
        fetch('GetNotifyServlet').then(r => r.json()),
        fetch('GetTinNhanServlet').then(r => r.json())
    ])
    .then(([notifies, messages]) => {
        const bellBadge = document.getElementById("notify-count"); // Badge trên icon Chuông
        const tbDot     = document.getElementById("tb-dot");      // Badge dòng Hệ thống
        const chatDot   = document.getElementById("chat-dot");    // Badge dòng Chat
        const bell      = document.querySelector(".fa-bell");

        // 1. Đếm thông báo hệ thống chưa đọc
        let unreadTB = notifies.filter(x => x.isRead == 0).length;
        
        // 2. Đếm tin nhắn từ Shop chưa đọc
        let unreadChat = messages.filter(x => x.nguoi_gui === 'shop' && x.is_read == 0).length;

        // 3. TỔNG CỘNG ĐỂ HIỆN LÊN CHUÔNG
        let totalUnread = unreadTB + unreadChat;

        // HIỂN THỊ LÊN CHUÔNG (Icon ngoài cùng)
        if (totalUnread > 0) {
            bellBadge.innerText = totalUnread;
            bellBadge.style.display = "flex";
            
            // Hiệu ứng rung chuông khi có tin mới
            if (bell) {
                bell.style.animation = "vnn-ring 0.5s ease";
                setTimeout(() => bell.style.animation = "none", 500);
            }
        } else {
            bellBadge.style.display = "none";
        }

        // CẬP NHẬT CHI TIẾT TRONG MENU THẢ XUỐNG
        // Dòng Hệ thống
        if (unreadTB > 0) {
            tbDot.innerText = unreadTB;
            tbDot.style.display = "block";
        } else {
            tbDot.style.display = "none";
        }

        // Dòng Chat
        if (unreadChat > 0) {
            chatDot.innerText = unreadChat;
            chatDot.style.display = "block";
        } else {
            chatDot.style.display = "none";
        }
    })
    .catch(err => console.error("Lỗi cập nhật số thông báo:", err));
}


/* ══ TOGGLE DROPDOWN CHUÔNG ══ */
function toggleNotify() {
    const panel   = document.getElementById("notify-dropdown");
    const usrPop  = document.getElementById("vnn-user-popup");
    if (usrPop) usrPop.classList.remove("show");
    panel.classList.toggle("show");
}

/* ══ MỞ TỪNG PANEL ══ */
function openPanel(type) {
    document.getElementById("notify-main-menu").style.display  = "none";
    document.getElementById("notify-back").style.display       = "inline-block";
    const list = document.getElementById("notify-content-list");
    list.style.display = "block";

    if (type === 'thongbao') {
        document.getElementById("notify-title").innerText = "THÔNG BÁO HỆ THỐNG";
        list.style.maxHeight    = "380px";
        list.style.overflowY   = "auto";
        list.style.flexDirection = "";
        list.innerHTML = '<p style="text-align:center;color:#888;padding:24px;font-size:12px;">Đang tải...</p>';
        loadThongBaoPanel(list);
    } else {
        document.getElementById("notify-title").innerText = "NHẮN TIN VỚI SHOP";
        list.style.maxHeight    = "420px";
        list.style.overflowY   = "hidden";
        list.style.display     = "flex";
        list.style.flexDirection = "column";
        loadChatPanel(list);
    }
}

/* ══ PANEL THÔNG BÁO HỆ THỐNG ══ */
function loadThongBaoPanel(container) {
    // Xóa trắng container trước khi load để tránh lặp
    container.innerHTML = '<p style="text-align:center;color:#888;padding:24px;font-size:12px;">Đang tải...</p>';

    fetch('GetNotifyServlet')
        .then(r => r.json())
        .then(data => {
            console.log("Dữ liệu hệ thống nhận được:", data); // Kiểm tra xem có bị lỗi 404/500 không
            
            // Đánh dấu đã đọc
            fetch('MarkAsReadServlet', { method: 'POST' });
            
            const countBox = document.getElementById("notify-count");
            const dot = document.getElementById("tb-dot");
            if (countBox) countBox.style.display = "none";
            if (dot) dot.style.display = "none";

            if (!data || data.length === 0) {
                container.innerHTML = '<div style="padding:30px;text-align:center;color:#888;font-size:12px;">Chưa có thông báo nào.</div>';
                return;
            }

            let html = '';
            data.forEach(item => {
                let pCard = '';
                // Nếu có dữ liệu sản phẩm
                if (item.sanpham && item.sanpham.id) {
                    pCard = `
                        <div style="display:flex; gap:10px; align-items:center; margin-top:10px; 
                             background:rgba(255,255,255,0.06); border:1px solid rgba(255,255,255,0.1); 
                             border-radius:12px; padding:10px 14px; cursor:pointer; transition: 0.3s;" 
                             onmouseover="this.style.background='rgba(0,240,255,0.05)'; this.style.borderColor='rgba(0,240,255,0.3)';" 
                             onmouseout="this.style.background='rgba(255,255,255,0.06)'; this.style.borderColor='rgba(255,255,255,0.1)';"
                             onclick="window.location.href='cart.jsp'">
                            
                            <img src="images/\${item.sanpham.hinhanh}" 
                                 style="width:45px; height:45px; border-radius:8px; object-fit:cover; border:1px solid rgba(255,255,255,0.1);">
                            
                            <div style="flex:1;">
                                <div style="font-size:12px; color:#fff; font-weight:600; margin-bottom:2px;">\${item.sanpham.tensp}</div>
                                <div style="font-size:11px; color:#00f0ff; font-weight:700;">\${Number(item.sanpham.gia).toLocaleString('vi-VN')} đ</div>
                            </div>
                            
                            </div>`;
                }

                html += `
                    <div style="padding:16px; border-bottom:1px solid rgba(255,255,255,0.06);">
                        <div style="font-size:13px; color:#efefef; line-height:1.5;">\${item.noidung}</div>
                        \${pCard}
                        <div style="font-size:10px; color:rgba(0,240,255,0.6); margin-top:8px;">
                            <i class="far fa-clock"></i> \${item.ngay}
                        </div>
                    </div>`;
            });

            container.innerHTML = html; // Đổ dữ liệu vào
        })
        .catch(err => {
            console.error("Lỗi fetch thông báo:", err);
            container.innerHTML = '<p style="color:#ff4d4d; padding:20px; text-align:center;">Lỗi kết nối hệ thống!</p>';
        });
}

/* ══ PANEL CHAT 2 CHIỀU ══ */
/* ══ PANEL CHAT 2 CHIỀU (ĐÃ FIX CARD SẢN PHẨM) ══ */
function loadChatPanel(container) {
    container.innerHTML = `
        <div id="chat-messages" style="flex:1;overflow-y:auto;padding:12px;min-height:160px;max-height:290px;">
            <p style="text-align:center;color:#888;font-size:12px;margin-top:20px;">Đang tải tin nhắn...</p>
        </div>
        <div class="chat-input-area">
            <input type="text" id="chat-msg-input" placeholder="Nhắn tin cho Shop..." onkeydown="if(event.key==='Enter') sendChatMessage()">
            <button onclick="sendChatMessage()"><i class="fas fa-paper-plane"></i></button>
        </div>`;

    fetch('GetTinNhanServlet')
        .then(r => r.json())
        .then(data => {
            const box = document.getElementById("chat-messages");
            if (!box) return;

            if (!data || data.length === 0) {
                box.innerHTML = '<p style="text-align:center;color:#888;margin-top:40px;font-size:12px;">Hãy gửi tin nhắn đầu tiên cho Shop!</p>';
            } else {
                let html = '';
                data.forEach(msg => {
                    const isMe = msg.nguoi_gui === 'khach';
                    let displayContent = msg.noidung;

                    // --- LOGIC BÓC TÁCH CARD SẢN PHẨM GIỐNG ADMIN ---
                   if (msg.noidung.includes("[PRODUCT_ID:")) {
    const parts = msg.noidung.match(/\[PRODUCT_ID:(\d+)\|(.*?)\|(.*?)\]\s*(.*)/);
    if (parts) {
        const pId = parts[1];
        const pImg = parts[2];
        const pPrice = parts[3];
        const pName = parts[4];
        
        // Thay thẻ <a> bằng sự kiện onclick để xử lý logic kiểm tra
        displayContent = `
            <div class="product-card-msg" 
                 onclick="handleProductClick(\${pId})"
                 style="width: 180px; border-radius: 10px; overflow: hidden; background: rgba(255,255,255,0.08); border: 1px solid rgba(0,240,255,0.2); margin: 5px 0; cursor: pointer; transition: 0.3s;">
                <img src="images/\${pImg}" style="width: 100%; height: 100px; object-fit: cover;">
                <div style="padding: 8px;">
                    <div style="font-size: 12px; font-weight: 600; color: #fff; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">\${pName}</div>
                    <div style="font-size: 11px; color: #00f0ff; margin-top: 2px;">\${new Intl.NumberFormat('vi-VN').format(pPrice)} đ</div>
                    <div style="font-size: 9px; color: rgba(255,255,255,0.4); margin-top: 4px; text-align: right;">Nhấn để xem ></div>
                </div>
            </div>`;
    }
}
                    html += `<div style="margin-bottom:10px; display:flex; justify-content:\${isMe ? 'flex-end' : 'flex-start'};">
                        <div style="max-width:85%;">
                            <div style="display:inline-block; padding:8px 12px; border-radius:14px;
                                \${isMe ? 'border-bottom-right-radius:3px; background:rgba(0,240,255,0.18);' : 'border-bottom-left-radius:3px; background:rgba(255,255,255,0.1);'}
                                color:#fff; font-size:13px; line-height:1.4; word-break:break-word;">
                                \${displayContent}
                            </div>
                            <div style="font-size:10px; color:#555; margin-top:3px; text-align:\${isMe ? 'right' : 'left'};">\${msg.thoigian}</div>
                        </div></div>`;
                });
                box.innerHTML = html;
                box.scrollTop = box.scrollHeight;
            }
            
            fetch('MarkChatAsReadServlet', { method: 'POST' }).then(() => fetchUnreadCounts());
        });
}
/* ══ GỬI TIN NHẮN ══ */
function sendChatMessage() {
    const input = document.getElementById("chat-msg-input");
    const box = document.getElementById("chat-messages");
    
    if (!input || !box) return;
    const noiDung = input.value.trim();
    if (!noiDung) return;

    // 1. Lấy thời gian thực để khớp với định dạng Database (HH:mm)
    const now = new Date();
    const thoigian = (now.getHours() < 10 ? '0' : '') + now.getHours() + ":" + (now.getMinutes() < 10 ? '0' : '') + now.getMinutes();

    // 2. Vẽ UI y hệt như cái vòng lặp trong loadChatPanel
    if (box.innerHTML.includes("Hãy gửi tin nhắn đầu tiên")) {
        box.innerHTML = "";
    }

    const d = document.createElement("div");
    // Style bọc ngoài y hệt loadChatPanel
    d.style.cssText = "margin-bottom:10px; display:flex; justify-content:flex-end;";
    
    // HTML bên trong copy chuẩn từ cái loadChatPanel ní đưa
    d.innerHTML = `
        <div style="max-width:82%;">
            <div style="display:inline-block; padding:8px 12px; border-radius:14px;
                border-bottom-right-radius:3px; background:rgba(0,240,255,0.18);
                color:#fff; font-size:13px; line-height:1.4; word-break:break-word;">
                \${noiDung}
            </div>
            <div style="font-size:10px; color:#555; margin-top:3px; text-align:right;">
                \${thoigian}
            </div>
        </div>`;
    
    box.appendChild(d);
    
    // Cuộn xuống cuối (box là cái chat-messages có overflow-y:auto)
    box.scrollTop = box.scrollHeight;

    // 3. Clear input và gửi Servlet
    input.value = "";

    fetch('${pageContext.request.contextPath}/SendTinNhanServlet', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: 'noidung=' + encodeURIComponent(noiDung)
    })
    .then(r => r.json())
    .then(data => {
        if (data.status !== "success") console.error("Gửi lỗi:", data.message);
    })
    .catch(err => console.error("Lỗi kết nối:", err));
}

/* ══ QUAY VỀ MENU CHÍNH ══ */
function showMainNotify() {
    const menu  = document.getElementById("notify-main-menu");
    const list  = document.getElementById("notify-content-list");
    const back  = document.getElementById("notify-back");
    const title = document.getElementById("notify-title");

    if (menu)  menu.style.display   = "block";
    if (back)  back.style.display   = "none";
    if (title) title.innerText      = "THÔNG BÁO & TIN NHẮN";
    if (list) {
        list.style.display       = "none";
        list.style.flexDirection = "";
        list.innerHTML           = "";
    }
}
function handleProductClick(productId) {
    // 1. Kiểm tra giỏ hàng trước
    fetch(contextPath + '/GetCartItemsServlet')
        .then(res => res.json())
        .then(cartItems => {
            const isExisted = cartItems.some(item => item.id == productId);
            
            if (isExisted) {
                // Nếu có trong giỏ -> Đến thẳng trang giỏ hàng
                window.location.href = 'cart.jsp';
            } else {
                // 2. Nếu chưa có, kiểm tra xem có đang ở trang chủ (index.jsp) không
                const isIndexPage = window.location.pathname.endsWith("index.jsp") || window.location.pathname.endsWith("/");
                
                if (isIndexPage && typeof openModal === "function") {
                    // Nếu ở trang chủ và có hàm openModal -> Mở luôn Modal chi tiết
                    // Đóng cái dropdown thông báo lại cho đỡ vướng
                    const panel = document.getElementById("notify-dropdown");
                    if (panel) panel.classList.remove("show");
                    
                    openModal('detail', productId);
                } else {
                    // Nếu đang ở trang khác (Lienhe, Gioithieu...) -> Chuyển hướng về detail
                    window.location.href = 'product-detail.jsp?id=' + productId;
                }
            }
        })
        .catch(err => {
            // Lỗi thì cứ cho ra trang detail cho an toàn
            window.location.href = 'product-detail.jsp?id=' + productId;
        });
}
</script>
