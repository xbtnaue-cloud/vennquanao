<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // 1. KIỂM TRA ĐĂNG NHẬP NGAY LẬP TỨC
    // Dùng biến "username" vì trong LoginServlet ní đặt tên như vậy
    if (session == null || session.getAttribute("username") == null) {
        // Nếu không có session, "đá" về trang đăng nhập
        // Lưu ý: Nếu file này nằm trong thư mục admin, hãy dùng "loginAdmin.jsp"
        response.sendRedirect("loginAdmin.jsp");
        return; // Dừng mọi mã lệnh phía dưới, không cho hiện User: null nữa
    }

    // 2. Nếu có session thì mới lấy role và uri để hiện menu
    String role = (String)session.getAttribute("role");
    String uri = request.getRequestURI();

    if(role != null){
        role = role.trim().toLowerCase();
    }
%>
<style>

/* SCROLL ẨN THANH CUỘN */

html, body{
    height:100%;
    overflow-y:scroll;
    scrollbar-width:none;
}

html::-webkit-scrollbar,
body::-webkit-scrollbar{
    display:none;
}

/* SIDEBAR */

.sidebar{

    position:fixed;
    top:0;
    left:0;

    width:240px;
    height:100vh;

    padding:25px 18px 80px 18px;

    background:rgba(255,255,255,0.05);
    backdrop-filter:blur(20px);

    border-right:1px solid rgba(255,255,255,0.2);

    overflow-y:auto;

    scrollbar-width:none;

}

/* ẩn scrollbar sidebar */

.sidebar::-webkit-scrollbar{
    display:none;
}

/* title */

.sidebar h3{

    color:white;
    font-size:18px;
    margin-bottom:20px;

}

/* list */

.sidebar ul{
    list-style:none;
    padding:0;
    margin:0;
}

/* title group */

.menu-title{

    font-size:11px;
    color:rgba(255,255,255,0.6);

    margin:18px 0 6px 6px;

    letter-spacing:1px;

}

/* item */

.sidebar li{
    margin-bottom:10px;
}

/* LIQUID GLASS BUTTON */

.sidebar a{

    display:block;

    padding:12px 16px;

    border-radius:18px;

    text-decoration:none;

    color:white;

    font-size:14px;

    background:rgba(255,255,255,0.08);

    backdrop-filter:blur(10px);

    border:1px solid rgba(255,255,255,0.15);

    transition:0.25s;

    box-shadow:
        inset 0 1px 1px rgba(255,255,255,0.4),
        0 4px 12px rgba(0,0,0,0.4);

}

/* hover */

.sidebar a:hover{

    background:rgba(255,255,255,0.18);

    transform:translateX(4px);

}

/* ACTIVE */

.sidebar a.active{

    background:rgba(255,255,255,0.25);

    border:1px solid rgba(255,255,255,0.5);

    box-shadow:
        0 0 15px rgba(255,255,255,0.2),
        inset 0 1px 1px rgba(255,255,255,0.7);

}

/* LOGOUT BUTTON */

.logout-btn{

    background:linear-gradient(
        135deg,
        rgba(255,60,60,0.7),
        rgba(200,0,0,0.55)
    ) !important;

    border:1px solid rgba(255,120,120,0.8);

    color:white;

    backdrop-filter:blur(12px);

    box-shadow:
        inset 0 2px 3px rgba(255,255,255,0.35),
        0 6px 15px rgba(255,0,0,0.35);

}

.logout-btn:hover{

    background:linear-gradient(
        135deg,
        rgba(255,80,80,0.9),
        rgba(220,0,0,0.7)
    ) !important;

    transform:translateX(4px);

}
/* NÂNG CẤP USER GLASS */
.user-glass {
    position: relative;
    margin: 10px 0 25px 0;
    padding: 15px;
    border-radius: 20px;
    background: rgba(255, 255, 255, 0.1);
    backdrop-filter: blur(15px);
    border: 1px solid rgba(255, 255, 255, 0.2);
    display: flex;
    align-items: center;
    gap: 12px;
    overflow: hidden;
    transition: 0.3s;
}

.user-glass:hover {
    background: rgba(255, 255, 255, 0.15);
    border-color: rgba(255, 255, 255, 0.4);
}

/* Tạo vòng tròn Avatar giả */
.user-avatar {
    width: 45px;
    height: 45px;
    background: linear-gradient(135deg, #6e8efb, #a7a7af);
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: bold;
    color: white;
    font-size: 18px;
    text-transform: uppercase;
    box-shadow: 0 4px 10px rgba(0,0,0,0.2);
    flex-shrink: 0;
}

.user-info {
    display: flex;
    flex-direction: column;
    gap: 2px;
}

.user-name {
    margin: 0;
    font-size: 14px;
    font-weight: 600;
    color: #fff;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    max-width: 130px;
}

/* Style cho Badge của Role */
.user-role-badge {
    display: inline-block;
    padding: 2px 8px;
    border-radius: 8px;
    font-size: 10px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.5px;
    width: fit-content;
}

/* Màu sắc theo từng Role */
.role-admin {
    background: rgba(255, 71, 87, 0.2);
    color: #ff4757;
    border: 1px solid rgba(255, 71, 87, 0.3);
}

.role-manager {
    background: rgba(46, 213, 115, 0.2);
    color: #2ed573;
    border: 1px solid rgba(46, 213, 115, 0.3);
}

.role-default {
    background: rgba(112, 161, 255, 0.2);
    color: #70a1ff;
    border: 1px solid rgba(112, 161, 255, 0.3);
}

/* Hiệu ứng ánh sáng quét qua (Shine effect) */
.user-glass::after {
    content: "";
    position: absolute;
    top: -50%;
    left: -50%;
    width: 200%;
    height: 200%;
    background: linear-gradient(45deg, transparent, rgba(255,255,255,0.1), transparent);
    transform: rotate(45deg);
    animation: shine 5s infinite;
}

@keyframes shine {
    0% { transform: translateX(-100%) rotate(45deg); }
    20%, 100% { transform: translateX(100%) rotate(45deg); }
}
</style>




<div class="sidebar">

<h3>️MENU HỆ THỐNG️</h3>
<div class="user-glass">
    <% 
        String username = (String)session.getAttribute("username");
        String displayRole = (String)session.getAttribute("role");
        // Lấy chữ cái đầu làm avatar
        String firstLetter = (username != null && !username.isEmpty()) ? username.substring(0,1) : "?";
        
        // Xác định class cho badge
        String roleClass = "role-default";
        if("admin".equalsIgnoreCase(displayRole)) roleClass = "role-admin";
        else if("manager".equalsIgnoreCase(displayRole)) roleClass = "role-manager";
    %>
    
    <div class="user-avatar">
        <%= firstLetter %>
    </div>

    <div class="user-info">
        <div class="user-name" title="<%= username %>">
            <%= username %>
        </div>
        <div class="user-role-badge <%= roleClass %>">
            <i class="fas fa-shield-alt" style="font-size: 8px;"></i> <%= displayRole %>
        </div>
    </div>
</div>
<ul>
    <li>
        <a href="${pageContext.request.contextPath}/admin/dashboard.jsp" class="<%= uri.contains("dashboard")?"active":"" %>">
            Dashboard
        </a>
    </li>

    <% if("admin".equals(role) || "manager".equals(role)){ %>
    <li class="menu-title">SẢN PHẨM</li>

    <li>
        <a href="${pageContext.request.contextPath}/admin/products.jsp" class="<%= uri.contains("products")?"active":"" %>">
            Sản phẩm
        </a>
    </li>

    <li>
        <a href="${pageContext.request.contextPath}/ReviewController?action=adminView" 
           class="<%= (uri.contains("admin_reviews") || uri.contains("ReviewController")) ? "active" : "" %>">
            Quản lý Đánh giá
        </a>
    </li>
    <% } %>

    <li class="menu-title">ĐƠN HÀNG</li>

    <li>
        <a href="${pageContext.request.contextPath}/admin/orders.jsp" class="<%= uri.contains("orders")?"active":"" %>">
            Đơn hàng
        </a>
    </li>

    <li>
        <a href="${pageContext.request.contextPath}/admin/cart.jsp" class="<%= uri.contains("cart")?"active":"" %>">
            Giỏ hàng
        </a>
    </li>

    <li class="menu-title">KHÁCH HÀNG</li>

    <li>
        <a href="${pageContext.request.contextPath}/admin/customers.jsp" class="<%= uri.contains("customers")?"active":"" %>">
            Tài Khoản Khách Hàng
        </a>
    </li>
    
    <li>
        <a href="${pageContext.request.contextPath}/admin/admin_contact.jsp" class="<%= uri.contains("admin_contact") ? "active":"" %>">
            <i class="fas fa-envelope-open-text"></i> Tin nhắn liên hệ
        </a>
    </li>

    <% if("admin".equals(role)){ %>
    <li class="menu-title">HỆ THỐNG</li>

    <li>
        <a href="${pageContext.request.contextPath}/admin/statistics.jsp" class="<%= uri.contains("statistics")?"active":"" %>">
            Thống kê
        </a>
    </li>

    <li>
        <a href="${pageContext.request.contextPath}/admin/revenue.jsp" class="<%= uri.contains("revenue")?"active":"" %>">
            Doanh thu
        </a>
    </li>

    <li>
        <a href="${pageContext.request.contextPath}/admin/admin_promos.jsp" class="<%= uri.contains("admin_promos")?"active":"" %>">
            Quản lý Mã giảm giá
        </a>
    </li>

    <li>
        <a href="${pageContext.request.contextPath}/admin/users.jsp" class="<%= uri.contains("users")?"active":"" %>">
            Phân quyền
        </a>
    </li>
    <% } %>

    <li style="margin-top:15px;">
        <a href="${pageContext.request.contextPath}/LogoutServlet" class="logout-btn">
            Đăng xuất
        </a>
    </li>

    <li style="height:150px;"></li>
</ul>

</div>
<script>
// 1. Lưu vị trí ngay khi click
document.querySelectorAll(".sidebar a").forEach(link => {
    link.addEventListener("click", function() {
        const sidebar = document.querySelector(".sidebar");
        if (sidebar) {
            // Lưu chính xác số pixel thanh cuộn đang đứng
            localStorage.setItem("sidebar_scroll", sidebar.scrollTop);
        }
    });
});

// 2. Ép nó đứng im khi trang vừa load xong
document.addEventListener("DOMContentLoaded", function() {
    const sidebar = document.querySelector(".sidebar");
    const savedPos = localStorage.getItem("sidebar_scroll");

    if (sidebar && savedPos !== null) {
        // Ép thanh cuộn nhảy về đúng vị trí cũ ngay lập tức (không dùng hiệu ứng smooth để tránh bị nhảy)
        sidebar.scrollTo(0, savedPos);
    }
});

// 3. Xóa bộ nhớ khi nhấn Đăng xuất để lần sau đăng nhập nó về đầu trang
const logoutBtn = document.querySelector(".logout-btn");
if (logoutBtn) {
    logoutBtn.addEventListener("click", () => {
        localStorage.removeItem("sidebar_scroll");
    });
}
</script>