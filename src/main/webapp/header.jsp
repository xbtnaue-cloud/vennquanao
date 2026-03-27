<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, util.DBConnection" %>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<%
    int cartCount = 0;
    int notifyCount = 0; // Khai báo sẵn ở đây
    Integer curId = (Integer) session.getAttribute("customerID");
    
    if (curId != null) {
        try (Connection conn = DBConnection.getConnection()) {
            // 1. ĐẾM GIỎ HÀNG
            String sqlCart = "SELECT COUNT(*) FROM giohang WHERE khachhang_id = ?";
            PreparedStatement psCart = conn.prepareStatement(sqlCart);
            psCart.setInt(1, curId);
            ResultSet rsCart = psCart.executeQuery();
            if (rsCart.next()) cartCount = rsCart.getInt(1);

            // 2. ĐẾM THÔNG BÁO (Sửa SQL và tên biến để không đụng hàng)
            String sqlNotify = "SELECT COUNT(*) FROM thongbao WHERE khachhang_id = ? AND is_read = 0";
            PreparedStatement psNotify = conn.prepareStatement(sqlNotify);
            psNotify.setInt(1, curId);
            ResultSet rsNotify = psNotify.executeQuery();
            if (rsNotify.next()) notifyCount = rsNotify.getInt(1); // Lấy số lượng CHƯA ĐỌC
            
        } catch (Exception e) { e.printStackTrace(); }
    }
%>
<style>
    /* CSS cho thanh Header Liquid Glass */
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
        background: rgba(255, 255, 255, 0.05);
        backdrop-filter: blur(20px);
        -webkit-backdrop-filter: blur(20px);
        border: 1px solid rgba(255, 255, 255, 0.2);
        border-top: 1px solid rgba(255, 255, 255, 0.4);
        border-left: 1px solid rgba(255, 255, 255, 0.4);
        box-shadow: 0 15px 35px rgba(0, 0, 0, 0.2), 
                    inset 0 0 15px rgba(255, 255, 255, 0.05);
    }

    /* Khung Logo */
    /* Khung Logo - Cập nhật để hình ảnh thành hình tròn */
.glass-navbar .logo a {
    display: flex; /* Căn giữa ảnh bên trong thẻ a */
    align-items: center;
    justify-content: center;
    width: 45px;  /* Khóa cứng chiều rộng bằng chiều cao */
    height: 45px; /* Khóa cứng chiều cao */
    border-radius: 50%; /* Tạo khung tròn tuyệt đối */
    overflow: hidden; /* Cắt bỏ phần ảnh thừa ra ngoài khung tròn */
    border: 2px solid rgba(255, 255, 255, 0.2); /* Thêm viền mờ cho đẹp (tùy chọn) */
    transition: transform 0.3s, box-shadow 0.3s;
    background: #fff; /* Thêm nền trắng nếu logo gốc có nền trong suốt và bạn muốn nó nổi bật */
}

.glass-navbar .logo img {
    width: 100%; /* Ảnh chiếm hết chiều rộng khung */
    height: 100%; /* Ảnh chiếm hết chiều cao khung */
    object-fit: cover; /* Quan trọng: Ảnh sẽ tự trải đều và cắt cúp để vừa khung tròn mà không bị méo */
}

/* Hiệu ứng hover cho cả khung tròn */
.glass-navbar .logo a:hover {
    transform: scale(1.1) rotate(5deg); /* Phóng to và xoay nhẹ cho "chất" */
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.5); /* Đổ bóng neon xanh */
    border-color: #00f0ff; /* Viền sáng lên màu neon */
}

    /* Các link menu */
    .glass-navbar .menu {
        display: flex;
        gap: 10px; /* Thu hẹp gap một chút vì link đã có padding */
    }

    /* TRẠNG THÁI BÌNH THƯỜNG (Giống ảnh 1) */
    .glass-navbar .menu a {
        text-decoration: none;
        color: rgba(255, 255, 255, 0.8);
        font-size: 15px;
        font-weight: 500;
        padding: 8px 20px; /* Tạo không gian cho khung kính */
        border-radius: 25px; /* Bo tròn đều 2 đầu */
        border: 1px solid transparent; /* Giữ sẵn viền trong suốt để không bị giật layout */
        background: transparent;
        transition: all 0.3s ease;
    }

    /* TRẠNG THÁI ACTIVE HOẶC HOVER (Giống ảnh 2) */
    .glass-navbar .menu a:hover, 
    .glass-navbar .menu a.active {
        color: #00f0ff; /* Chữ màu neon */
        background: rgba(255, 255, 255, 0.1); /* Nền kính mờ nhạt bên trong */
        border: 1px solid #00f0ff; /* Viền sáng màu xanh */
        box-shadow: 0 0 12px rgba(0, 240, 255, 0.4), /* Tỏa sáng ra ngoài */
                    inset 0 0 8px rgba(0, 240, 255, 0.2); /* Tỏa sáng nhẹ vào trong */
        text-shadow: 0 0 8px rgba(0, 240, 255, 0.5); /* Chữ hơi phát sáng */
    }

    /* Phần bên phải: Tìm kiếm và Tài khoản */
    .glass-navbar .header-tools {
        display: flex;
        align-items: center;
        gap: 20px;
    }

    /* Ô tìm kiếm */
    .search-box {
        position: relative;
        display: flex;
        align-items: center;
    }

    .search-box input {
        padding: 10px 40px 10px 20px;
        border-radius: 25px;
        background: rgba(255, 255, 255, 0.08);
        border: 1px solid rgba(255, 255, 255, 0.15);
        color: #fff;
        outline: none;
        width: 200px;
        font-size: 14px;
        transition: all 0.4s ease;
    }

    .search-box input::placeholder {
        color: rgba(255, 255, 255, 0.5);
    }

    .search-box input:focus {
        width: 260px; 
        background: rgba(255, 255, 255, 0.15);
        border-color: #00f0ff;
        box-shadow: 0 0 15px rgba(0, 240, 255, 0.2);
    }

    .search-box button {
        position: absolute;
        right: 15px;
        background: none;
        border: none;
        color: rgba(255, 255, 255, 0.6);
        font-size: 16px;
        cursor: pointer;
        transition: 0.3s;
    }

    .search-box button:hover {
        color: #00f0ff;
    }

    /* Icon giỏ hàng và đăng nhập */
    .account-actions {
        display: flex;
        gap: 15px;
    }

    .icon-btn {
        color: rgba(255, 255, 255, 0.8);
        font-size: 18px;
        width: 42px;
        height: 42px;
        display: flex;
        align-items: center;
        justify-content: center;
        border-radius: 50%;
        background: rgba(255, 255, 255, 0.05);
        border: 1px solid rgba(255, 255, 255, 0.15);
        text-decoration: none;
        transition: all 0.3s ease;
    }

    .icon-btn:hover {
        background: rgba(255, 255, 255, 0.2);
        color: #00f0ff;
        transform: translateY(-3px);
        box-shadow: 0 8px 20px rgba(0, 0, 0, 0.2),
                    0 0 10px rgba(0, 240, 255, 0.4);
        border-color: #00f0ff;
    }

    body {
        padding-top: 100px; 
    }
    /*icon số */
    .cart-badge {
    position: absolute;
    top: -5px;      /* Chỉnh lại cho bám sát icon */
    right: -8px;
    
    /* BÍ KÍP ĐỂ HẾT MÉO: Khóa cứng chiều rộng và cao bằng nhau */
    width: 18px;    
    height: 18px;
    
    /* Căn giữa con số tuyệt đối */
    display: flex;
    align-items: center;
    justify-content: center;
    
    /* Giao diện Liquid Glass của ní */
    background: rgba(0, 240, 255, 0.3); 
    backdrop-filter: blur(8px);
    color: #00f0ff;
    border: 1px solid rgba(0, 240, 255, 0.6);
    font-size: 10px;
    font-weight: bold;
    border-radius: 50%; /* Luôn là hình tròn */
    
    /* Đổ bóng neon */
    box-shadow: 0 0 10px rgba(0, 240, 255, 0.5);
    transition: all 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
    
    /* Tránh việc người dùng vô tình bôi đen con số */
    user-select: none;
    pointer-events: none;
}

/* Hiệu ứng khi con số thay đổi (Bounce nhẹ cho xịn) */
.badge-bounce {
    transform: scale(1.3);
}
/* Popup Menu phong cách Glassmorphism riêng */
/* Popup Menu phong cách Liquid Glass Nâng Cấp */
.vnn-popup-glass {
    display: none;
    position: absolute;
    top: 60px; /* Cách xa hơn chút cho thoáng */
    right: -10px;
    width: 240px;
    background: rgba(6, 31, 37, 0.8); /* Màu tối sâu hơn */
    backdrop-filter: blur(25px) saturate(180%);
    -webkit-backdrop-filter: blur(25px) saturate(180%);
    border: 1px solid rgba(0, 240, 255, 0.2);
    border-radius: 24px; /* Bo tròn mềm mại hơn */
    padding: 12px;
    box-shadow: 0 20px 50px rgba(0, 0, 0, 0.6), 
                inset 0 0 20px rgba(0, 240, 255, 0.05);
    z-index: 9999;
    transform-origin: top right;
}

/* Hiệu ứng hiện ra mượt mà */
.vnn-popup-glass.show {
    display: block;
    animation: vnnScaleIn 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}

@keyframes vnnScaleIn {
    from { opacity: 0; transform: scale(0.8) translateY(-20px); }
    to { opacity: 1; transform: scale(1) translateY(0); }
}

.vnn-username {
    color: #00f0ff;
    font-size: 16px;
    font-weight: 700;
    display: block;
    padding: 10px 0;
    text-align: center;
    text-transform: capitalize;
    text-shadow: 0 0 10px rgba(0, 240, 255, 0.5);
}

.vnn-sep {
    border: none;
    border-top: 1px solid rgba(255, 255, 255, 0.1);
    margin: 5px 10px;
}

.vnn-nav a {
    display: flex !important;
    align-items: center;
    gap: 12px;
    color: rgba(255, 255, 255, 0.7) !important;
    text-decoration: none !important;
    padding: 12px 15px !important;
    font-size: 14px !important;
    border-radius: 16px !important;
    transition: all 0.3s ease !important;
    margin: 2px 0;
}

/* Hiệu ứng Hover từng mục menu */
.vnn-nav a:hover {
    background: rgba(0, 240, 255, 0.1) !important;
    color: #00f0ff !important;
    transform: translateX(5px); /* Nhích nhẹ sang phải */
    box-shadow: inset 0 0 10px rgba(0, 240, 255, 0.1);
}

.vnn-nav a i {
    font-size: 16px;
    width: 24px;
    text-align: center;
    transition: transform 0.3s ease;
}

.vnn-nav a:hover i {
    transform: scale(1.2); /* Icon phóng to nhẹ */
}

/* Nút đăng xuất nổi bật */
.vnn-logout {
    color: rgba(255, 255, 255, 0.7) !important; /* Chữ trắng mờ lúc bình thường */
    margin-top: 5px !important;
    transition: all 0.3s ease !important;
}

/* Khi di chuột vào nút Đăng xuất */
.vnn-nav a.vnn-logout:hover {
    background: rgba(255, 77, 77, 0.15) !important; /* Nền đỏ kính mờ nhạt */
    color: #ff4d4d !important; /* Chữ đỏ neon */
    border: 1px solid rgba(255, 77, 77, 0.4) !important; /* Viền đỏ phát sáng */
    box-shadow: 0 0 15px rgba(255, 77, 77, 0.3), 
                inset 0 0 10px rgba(255, 77, 77, 0.1) !important;
    transform: translateX(5px); /* Nhích nhẹ sang phải cho đồng bộ */
}

/* Đổi màu icon đăng xuất khi hover */
.vnn-nav a.vnn-logout:hover i {
    color: #ff4d4d !important;
    transform: scale(1.2) rotate(-10deg); /* Icon to ra và hơi nghiêng một chút cho "wow" */
}
/* Style cho từng dòng thông báo */
.notify-item {
    padding: 15px;
    border-bottom: 1px solid rgba(255,255,255,0.05);
    font-size: 13px;
    transition: all 0.3s ease;
    cursor: default;
}
.notify-item:hover {
    background: rgba(0, 240, 255, 0.05);
}
.notify-msg {
    color: #eee;
    line-height: 1.4;
    margin-bottom: 5px;
}
.notify-time {
    font-size: 10px;
    color: #555;
    display: block;
}
/* Ép màu cho tin nhắn thông báo */
.notify-item .notify-msg {
    color: #ffffff !important; /* Chữ trắng tinh */
    font-size: 13px !important;
    display: block !important;
    margin-bottom: 5px !important;
    text-align: left !important;
}

.notify-item .notify-time {
    color: #00f0ff !important; /* Ngày giờ màu xanh neon */
    font-size: 10px !important;
    display: block !important;
    text-align: left !important;
}
/* Khung Dropdown thông báo */
#notify-dropdown {
    width: 320px !important; /* Tăng chiều rộng lên */
    min-height: 50px;
    padding: 0 !important; /* Xóa padding thừa gây lệch */
    overflow: hidden;
}

/* Khung danh sách bên trong */
#notify-content-list {
    display: block !important;
    max-height: 400px;
    overflow-y: auto;
    width: 100% !important;
}

/* Đảm bảo các mục thông báo không bị dính Flex của Header */
.notify-item {
    all: unset; /* Xóa hết các thuộc tính thừa từ menu cha */
    display: block !important;
}
.notify-item { cursor: pointer; position: relative; transition: 0.3s; }
.notify-item:hover { background: rgba(255,255,255,0.1) !important; }
.unread-dot {
    width: 8px; height: 8px; background: #ff4d4d;
    border-radius: 50%; position: absolute; right: 15px; top: 50%; transform: translateY(-50%);
}
/* Hiệu ứng rung chuông lăng kính Neon */
@keyframes vnn-ring {
    0% { transform: rotate(0); }
    15% { transform: rotate(25deg); }
    30% { transform: rotate(-20deg); }
    45% { transform: rotate(15deg); }
    60% { transform: rotate(-10deg); }
    75% { transform: rotate(5deg); }
    100% { transform: rotate(0); }
}

/* Ép icon chuông có tâm xoay ở đỉnh để rung cho giống thật */
.fa-bell {
    display: inline-block;
    transform-origin: top center;
}
</style>

<header class="glass-header-wrapper">
    <div class="glass-navbar">
        
        <div class="logo">
            <a href="index.jsp">
                <img src="images/logo1.jpg" alt="Logo">
            </a>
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
    <a href="cart.jsp" class="icon-btn" title="Giỏ hàng" style="position: relative;">
        <i class="fas fa-shopping-cart"></i>
        <span id="cart-badge" class="cart-badge" style="<%= (cartCount > 0) ? "display:flex" : "display:none" %>">
    <%= cartCount %>
</span>
    </a>

    <div class="notification-wrapper" style="position: relative;">
        <a href="javascript:void(0)" class="icon-btn" title="Thông báo" onclick="toggleNotify()">
    <i class="fas fa-bell"></i>
    <%-- Dùng notifyCount lấy từ Java để quyết định hiện hay ẩn số đỏ ngay khi load trang --%>
    <span id="notify-count" class="cart-badge" 
          style="background: #ff4d4d; border-color: #ff4d4d; <%= (notifyCount > 0) ? "display:flex" : "display:none" %>">
        <%= notifyCount %>
    </span>
</a>

        <div id="notify-dropdown" class="vnn-popup-glass" style="right: 0; width: 280px; padding: 0;">
            <div style="padding: 15px; border-bottom: 1px solid rgba(255,255,255,0.1); font-weight: bold; color: #00f0ff; font-size: 14px;">
                <i class="fas fa-bolt"></i> THÔNG BÁO MỚI
            </div>
            <div id="notify-content-list" style="max-height: 300px; overflow-y: auto;">
                <p style="padding: 20px; font-size: 12px; color: #888; text-align: center;">Đang kiểm tra thông báo...</p>
            </div>
        </div>
    </div>
    <%-- ĐOẠN ĐÃ SỬA LẠI ĐỂ KHỚP VỚI SERVLET --%>
    <%
        // Sửa "username" thành "customerName" cho đúng với Servlet đã viết
        String customerName = (String) session.getAttribute("customerName");
        
        // Nếu bạn có lưu role ở LoginServlet thì để lại, nếu không có thể tạm xóa
        String role = (String) session.getAttribute("role"); 
        
        if (customerName == null) {
    %>
        <%-- CHƯA ĐĂNG NHẬP: Hiện icon dẫn đến trang login --%>
        <a href="login.jsp" class="icon-btn" title="Đăng nhập"><i class="fas fa-user"></i></a>
    <%
        } else {
    %>
        <%-- ĐÃ ĐĂNG NHẬP: Hiện nút kích hoạt Popup --%>
        <div style="position: relative; display: inline-block;">
            <a href="javascript:void(0)" class="icon-btn" id="user-trigger-btn" title="Tài khoản">
                <i class="fas fa-user-check" style="color: #00f0ff;"></i>
            </a>

            <div id="vnn-user-popup" class="vnn-popup-glass">
                <div class="vnn-popup-info">
                    <%-- Hiển thị đúng tên từ session --%>
                    <span class="vnn-username">Hi, <%= customerName %></span>
                </div>
                <hr class="vnn-sep">
                <nav class="vnn-nav">
                    <a href="profile.jsp"><i class="fas fa-id-card"></i> Hồ sơ &amp; Ảnh</a>

                    <a href="don_hang.jsp"><i class="fas fa-box"></i> Đơn hàng</a>

                    <a href="lich_su_don_hang.jsp"><i class="fas fa-history"></i> Lịch sử</a> 
                   
                    <a class="nav-link" href="${pageContext.request.contextPath}/vouchers.jsp" style="color: #ffca28; font-weight: bold;">
                    <i class="fas fa-ticket-alt"></i> VOUCHER
                    </a>

                    
                    <%-- Hiện nút Admin nếu bạn có xử lý phân quyền --%>
                    
                    
                    <hr class="vnn-sep">
                    <a href="LogoutServletkhachhang" class="vnn-logout">
                        <i class="fas fa-sign-out-alt"></i> Đăng xuất
                    </a>
                </nav>
            </div>
        </div>
    <%
        }
    %>
</div>
        </div>

    </div>
</header>

<script>
    // 1. Khai báo biến đăng nhập từ Session Java
    const IS_LOGGED_IN = <%= (session.getAttribute("customerName") != null) ? "true" : "false" %>;
    console.log("--- LĂNG KÍNH HỆ THỐNG ---");
    console.log("Trạng thái đăng nhập:", IS_LOGGED_IN);

    // 2. Hàm khởi tạo khi trang đã tải xong
    document.addEventListener("DOMContentLoaded", function() {
        // Tự động load thông báo nếu đã đăng nhập
        if (IS_LOGGED_IN) {
            loadNotifications();
        }

        // Xử lý Active Menu (Tự động sáng menu đang đứng)
        let current = window.location.pathname.split("/").pop();
        if (current === "" || current === null) current = "index.jsp";
        
        document.querySelectorAll(".menu a").forEach(link => {
            if (link.getAttribute("href") === current) {
                link.classList.add("active");
            }
        });
    });

    // 3. Điều khiển Popup Tài khoản (Hiện/Ẩn khi click)
    document.addEventListener("click", function(e) {
        const btn = document.getElementById("user-trigger-btn");
        const popup = document.getElementById("vnn-user-popup");

        if (btn && popup) {
            if (btn.contains(e.target)) {
                popup.classList.toggle("show");
            } else if (!popup.contains(e.target)) {
                popup.classList.remove("show");
            }
        }
    });
    let lastUnreadCount = 0;
    // 4. Hàm lấy thông báo từ Database (GetNotifyServlet)
    // Hàm lấy thông báo từ Server (Bản chuẩn file cũ - Fix lỗi mất chữ)
function loadNotifications() {
    if (!IS_LOGGED_IN) return;

    fetch('GetNotifyServlet') 
        .then(res => res.json())
        .then(data => {
            console.log("Dữ liệu nhận được:", data);
            const countBox = document.getElementById("notify-count");
            const list = document.getElementById("notify-content-list");
            
            if (data && data.length > 0) {
            	let unreadCount = data.filter(item => item.isRead == 0).length;

            	if (unreadCount > 0) {
            	    countBox.innerText = unreadCount;
            	    countBox.style.display = "flex";
            	    
            	    // Thêm hiệu ứng rung chuông lăng kính
            	    const bellIcon = document.querySelector(".fa-bell");
            	    if(bellIcon) {
            	        bellIcon.style.animation = "vnn-ring 0.5s ease";
            	        setTimeout(() => bellIcon.style.animation = "none", 500);
            	    }
            	} else {
            	    countBox.style.display = "none";
            	}
                
                let html = "";
                data.forEach(item => {
                    // Lấy đúng tên cột từ Servlet của ní gửi lên (noidung, ngay)
                    let noiDungTxt = item.noidung || item.NoiDung || "Đơn hàng của ní đã cập nhật!";
                    let ngayTxt = item.ngay || item.Ngay || "";

                    // THÊM DẤU \ TRƯỚC $ ĐỂ JSP KHÔNG NUỐT MẤT BIẾN JS
                    html += `
                        <div class="notify-item" style="padding: 15px; border-bottom: 1px solid rgba(255,255,255,0.05); display: block !important; width: 100%;">
                            <div style="color: #ffffff !important; font-size: 13px !important; line-height: 1.5; margin-bottom: 5px; text-align: left !important; display: block !important;">
                                \${noiDungTxt} 
                            </div>
                            <div style="color: #00f0ff !important; font-size: 10px !important; display: flex !important; align-items: center; gap: 5px; text-align: left !important;">
                                <i class="far fa-clock"></i> <span>\${ngayTxt}</span>
                            </div>
                        </div>
                    `;
                });
                list.innerHTML = html;
            } else {
                list.innerHTML = '<div style="padding: 30px; font-size: 12px; color: #888; text-align: center;">Ní chưa có thông báo mới nào.</div>';
                countBox.style.display = "none";
            }
        })
        .catch(err => {
            console.error("Lỗi lăng kính:", err);
            document.getElementById("notify-content-list").innerHTML = '<p style="color:#ff4d4d; padding:20px; font-size:12px; text-align:center;">Lỗi kết nối Server!</p>';
        });
}

    // 5. Hàm đóng mở bảng thông báo & Đánh dấu đã đọc
   function toggleNotify() {
    const panel = document.getElementById("notify-dropdown");
    const userPopup = document.getElementById("vnn-user-popup");
    const countBox = document.getElementById("notify-count");

    // 1. Đóng popup tài khoản nếu đang mở
    if(userPopup) userPopup.classList.remove("show");
    
    // 2. Bật/Tắt bảng thông báo
    panel.classList.toggle("show");

    // 3. XỬ LÝ KHI MỞ BẢNG (Logic mất số đỏ)
    if (panel.classList.contains("show")) {
        // Ẩn số đỏ trên giao diện ngay lập tức
        if (countBox) countBox.style.display = "none";

        // Gửi lệnh xuống Servlet để cập nhật is_read = 1 trong Database
        fetch('MarkAsReadServlet', { method: 'POST' })
            .then(res => {
                console.log("Đã đánh dấu đã đọc thành công!");
            })
            .catch(err => console.error("Lỗi cập nhật trạng thái đọc:", err));
    }
}

    // 6. Click ra ngoài để đóng bảng thông báo
    document.addEventListener("click", function(e) {
        const wrapper = document.querySelector(".notification-wrapper");
        const panel = document.getElementById("notify-dropdown");
        
        if (wrapper && !wrapper.contains(e.target)) {
            if (panel && panel.classList.contains("show")) {
                panel.classList.remove("show");
            }
        }
    });
 // Hàm lấy số lượng giỏ hàng thực tế từ Database (AJAX)
    function loadCartCount() {
        fetch('GetCartCountServlet') // Ní cần tạo thêm Servlet này hoặc dùng cách cộng dồn
            .then(res => res.json())
            .then(data => {
                const badge = document.getElementById("cart-badge");
                if (badge) {
                    badge.innerText = data.count;
                    badge.style.display = data.count > 0 ? "flex" : "none";
                }
            })
            .catch(err => console.error("Lỗi lấy số giỏ hàng:", err));
    }
 // 1. Hàm tự động làm mới thông báo sau mỗi 30 giây
    function startAutoRefreshNotify() {
        setInterval(function() {
            console.log("--- Lăng kính đang quét thông báo mới... ---");
            
            // Gọi lại hàm loadNotifications mà ní đã có sẵn
            if (typeof loadNotifications === "function" && IS_LOGGED_IN) {
                loadNotifications();
            }
        }, 10000); // 30000ms = 30 giây. Ní thích nhanh hơn thì chỉnh thành 10000 (10s)
    }

    // 2. Kích hoạt khi trang đã sẵn sàng
    document.addEventListener("DOMContentLoaded", function() {
        startAutoRefreshNotify();
    });
</script>