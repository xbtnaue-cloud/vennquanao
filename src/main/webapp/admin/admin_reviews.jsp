<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="dao.ReviewDAO, model.Review, java.util.List" %>

<%
    // Lấy dữ liệu từ DAO nếu Controller chưa đổ vào
    ReviewDAO dao = new ReviewDAO();
    if (request.getAttribute("allReviews") == null) {
        List<Review> all = dao.getAllReviews();
        request.setAttribute("allReviews", all);
    }
    
    // Tính toán thống kê nhanh
    int totalReview = dao.getAllReviews().size();
    int fiveStars = dao.countReviewsByStars(5);
    int pendingReply = 0;
    for(Review r : (List<Review>)request.getAttribute("allReviews")) {
        if(r.getShopReply() == null || r.getShopReply().trim().isEmpty()) pendingReply++;
    }
%>

<jsp:include page="menu.jsp"/>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Đánh giá — VennShop</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }

        body {
            font-family: 'Outfit', sans-serif;
            min-height: 100vh;
            background:
                radial-gradient(ellipse 80% 60% at 15% 10%,  rgba(0,120,255,0.38) 0%, transparent 60%),
                radial-gradient(ellipse 55% 70% at 85% 85%,  rgba(0,60,200,0.32) 0%, transparent 60%),
                linear-gradient(135deg, #000d1f 0%, #001433 45%, #000e24 100%);
            color: #e8f0fe;
            overflow-x: hidden;
        }

        .prism-accent {
            position: fixed; top: 0; left: 260px; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, rgba(0,140,255,0.5), transparent);
            z-index: 2;
        }

        .content { margin-left: 260px; padding: 36px 40px; position: relative; z-index: 1; }
        .page-header { margin-bottom: 28px; }
        .page-title  { font-size: 26px; font-weight: 600; color: #fff; }

        /* STAT CARDS */
        .stats-row { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-bottom: 28px; }
        .stat-card {
            padding: 18px 20px;
            background: rgba(255,255,255,0.05);
            backdrop-filter: blur(20px);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 16px;
        }
        .stat-label { font-size: 11px; color: rgba(255,255,255,0.35); text-transform: uppercase; letter-spacing: 0.08em; }
        .stat-val   { font-size: 28px; font-weight: 600; color: #fff; margin-top: 5px; }

        /* TABLE */
        .glass-card {
            background: rgba(255,255,255,0.05);
            backdrop-filter: blur(28px);
            border: 1px solid rgba(255,255,255,0.10);
            border-radius: 20px;
            overflow: hidden;
        }
        table { width: 100%; border-collapse: collapse; }
        th { padding: 14px 20px; font-size: 11px; color: rgba(255,255,255,0.36); text-transform: uppercase; text-align: left; background: rgba(255,255,255,0.06); }
        td { padding: 15px 20px; font-size: 13.5px; border-bottom: 1px solid rgba(255,255,255,0.05); }

        /* BADGES & AVATARS */
        .user-badge { display: flex; align-items: center; gap: 10px; }
        .user-avatar {
            width: 32px; height: 32px; border-radius: 50%;
            background: linear-gradient(135deg, #0078ff, #00b4ff);
            display: flex; align-items: center; justify-content: center; font-weight: 600;
        }

        .reply-box {
            background: rgba(0,240,255,0.06);
            border-left: 3px solid #00f0ff;
            padding: 8px 12px; border-radius: 8px; font-size: 12px; margin-top: 5px;
        }

        /* BUTTONS */
        .glass-btn {
            padding: 8px 16px; border-radius: 999px; border: 1px solid rgba(255,255,255,0.14);
            background: rgba(255,255,255,0.07); color: #fff; cursor: pointer; transition: 0.2s;
            text-decoration: none; font-size: 12px;
        }
        .btn-reply { background: rgba(0,120,255,0.14) !important; color: #60b0ff !important; border-color: rgba(0,120,255,0.28) !important; }

        /* MODAL */
        .popup {
            position: fixed; inset: 0; background: rgba(0,8,24,0.72); backdrop-filter: blur(8px);
            display: none; align-items: center; justify-content: center; z-index: 1000;
        }
        .popup-box {
            width: 450px; background: rgba(0,10,30,0.8); backdrop-filter: blur(40px);
            border: 1px solid rgba(0,120,255,0.20); border-radius: 24px; padding: 30px;
        }
        .form-field {
            width: 100%; padding: 12px; background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.1);
            border-radius: 12px; color: #fff; outline: none; margin-top: 10px; resize: none;
        }
    </style>
</head>
<body>
    <div class="prism-accent"></div>

    <div class="content">
        <div class="page-header">
            <div class="page-title">Quản lý Đánh giá</div>
            <div class="page-sub">Phản hồi và kiểm soát chất lượng phục vụ</div>
        </div>

        <div class="stats-row">
            <div class="stat-card">
                <div class="stat-label">Tổng đánh giá</div>
                <div class="stat-val"><%=totalReview%></div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Đánh giá 5 sao</div>
                <div class="stat-val"><%=fiveStars%></div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Chờ phản hồi</div>
                <div class="stat-val" style="color: #ffcc44;"><%=pendingReply%></div>
            </div>
        </div>

        <div class="glass-card">
            <table>
                <thead>
                    <tr>
                        <th>Khách hàng</th>
                        <th>Sản phẩm</th>
                        <th>Nội dung</th>
                        <th>Phản hồi của Shop</th>
                        <th style="text-align:center;">Thao tác</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="r" items="${allReviews}">
                        <tr>
                            <td>
                                <div class="user-badge">
                                    <div class="user-avatar">${r.userName.substring(0,1)}</div>
                                    <div>
                                        <div style="font-weight: 500; color: #fff;">${r.userName}</div>
                                        <div style="font-size: 10px; color: #ffd700;">
                                            <c:forEach begin="1" end="${r.stars}">★</c:forEach>
                                        </div>
                                    </div>
                                </div>
                            </td>
                            <td>
                                <div style="color: #90c8ff; font-weight: 500;">${r.productName}</div>
                                <div style="font-size: 11px; opacity: 0.4;">${r.size} | ${r.color}</div>
                            </td>
                            <td>
                                <div style="max-width: 220px; line-height: 1.5; opacity: 0.8;">${r.content}</div>
                                <c:if test="${not empty r.image}">
                                    <div style="color: #44ddaa; font-size: 11px; margin-top: 5px;"><i class="fas fa-image"></i> Có ảnh</div>
                                </c:if>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${not empty r.shopReply}">
                                        <div class="reply-box">
                                            <b style="color: #00f0ff; font-size: 10px;">VENNSHOP:</b><br>
                                            ${r.shopReply}
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <span style="opacity: 0.3; font-style: italic; font-size: 12px;">Chưa phản hồi</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td style="text-align:center;">
                                <button class="glass-btn btn-reply" 
                                    onclick="openReply('${r.id}', '${r.userName}')">
                                    <i class="fas fa-reply"></i> Trả lời
                                </button>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <div id="replyModal" class="popup">
        <div class="popup-box">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
                <h3 id="replyTitle" style="color: #fff; font-size: 18px;">Trả lời khách</h3>
                <span onclick="closeReply()" style="cursor:pointer; opacity: 0.5;">✕</span>
            </div>
            <form action="${pageContext.request.contextPath}/ReviewController" method="post">
                <input type="hidden" name="action" value="replyReview">
                <input type="hidden" name="reviewId" id="modalReviewId">
                
                <label style="font-size: 11px; color: rgba(255,255,255,0.4); text-transform: uppercase;">Lời nhắn của Shop</label>
                <textarea name="shopReply" class="form-field" rows="4" placeholder="Nhập nội dung phản hồi..."></textarea>
                
                <div style="display: flex; gap: 10px; margin-top: 25px;">
                    <button type="submit" style="flex:1; padding: 12px; border-radius: 12px; border: none; background: #0078ff; color: #fff; font-weight: 600; cursor: pointer;">Gửi phản hồi</button>
                    <button type="button" onclick="closeReply()" style="padding: 12px; border-radius: 12px; border: 1px solid rgba(255,255,255,0.1); background: transparent; color: #fff; cursor: pointer;">Hủy</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function openReply(id, name) {
            document.getElementById('modalReviewId').value = id;
            document.getElementById('replyTitle').innerText = "Phản hồi " + name;
            document.getElementById('replyModal').style.display = 'flex';
        }
        function closeReply() {
            document.getElementById('replyModal').style.display = 'none';
        }
        // Đóng khi click ngoài
        window.onclick = function(e) {
            if (e.target.className === 'popup') closeReply();
        }
    </script>
</body>
</html>