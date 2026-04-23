<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Tất cả đánh giá</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    <style>
        /* Tùy chỉnh riêng cho trang Review để giống Shopee */
        .filter-section {
            display: flex;
            gap: 15px;
            padding: 20px;
            margin-bottom: 20px;
            flex-wrap: wrap;
            background: rgba(255, 255, 255, 0.05);
            border-radius: 15px;
        }
        
        /* Sửa lại CSS cho nút lọc */
.filter-item {
    padding: 8px 20px;
    border-radius: 20px;
    border: 1px solid rgba(0, 240, 255, 0.3);
    color: #fff;
    cursor: pointer;
    transition: 0.3s;
    background: rgba(255, 255, 255, 0.05);
    
    /* CÁC DÒNG QUAN TRỌNG ĐỂ MẤT GẠCH CHÂN */
    text-decoration: none; /* Bỏ gạch chân mặc định của thẻ a */
    display: inline-block; /* Để thẻ a nhận padding và border chuẩn */
    font-size: 0.9rem;
}
.filter-item.active, .filter-item:hover {
    background: #00f0ff;
    color: #000 !important; /* Chữ chuyển đen cho nổi bật */
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.5);
    text-decoration: none; /* Đảm bảo không hiện lại gạch chân */
}

        .review-full-card {
            margin-bottom: 20px;
            padding: 25px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .review-meta {
            font-size: 0.85rem;
            color: rgba(255, 255, 255, 0.5);
            margin: 10px 0;
        }

        .review-img-container {
            display: flex;
            gap: 12px;
            margin-top: 15px;
        }

        .review-img-item {
            width: 100px;
            height: 100px;
            object-fit: cover;
            border-radius: 8px;
            cursor: zoom-in;
            border: 1px solid rgba(255,255,255,0.1);
        }

        .shop-reply {
            background: rgba(0, 240, 255, 0.05);
            padding: 15px;
            border-radius: 10px;
            margin-top: 15px;
            border-left: 3px solid #00f0ff;
        }

        .btn-back {
            margin-bottom: 20px;
            display: inline-block;
            color: #00f0ff;
            text-decoration: none;
        }
    </style>
</head>
<body>


<div class="container" style="margin-top: 30px; max-width: 900px;">
    
    <a href="index.jsp" class="btn-back"><i class="fas fa-arrow-left"></i> Quay lại trang chủ</a>

    <div class="glass review-container" style="padding: 30px; border-radius: 25px;">
        <h2 style="margin-bottom: 25px; color: #00f0ff;">Đánh giá sản phẩm</h2>

       <div class="filter-section">
    <a href="ReviewController?action=viewAll" 
       class="filter-item ${empty param.stars && param.action != 'filterImage' ? 'active' : ''}">
       Tất cả
    </a>

    <a href="ReviewController?action=filter&stars=5" 
       class="filter-item ${param.stars == '5' ? 'active' : ''}">
       5 Sao (${c5})
    </a>
    
    <a href="ReviewController?action=filter&stars=4" 
       class="filter-item ${param.stars == '4' ? 'active' : ''}">
       4 Sao (${c4})
    </a>
    
    <a href="ReviewController?action=filter&stars=3" 
       class="filter-item ${param.stars == '3' ? 'active' : ''}">
       3 Sao (${c3})
    </a>

    <a href="ReviewController?action=filterImage" 
       class="filter-item ${param.action == 'filterImage' ? 'active' : ''}">
       Có Hình ảnh/Video
    </a>
</div>

        <div class="review-list">
    <c:choose>
        <%-- TRƯỜNG HỢP CÓ ĐÁNH GIÁ --%>
        <c:when test="${not empty allReviews}">
            <c:forEach var="r" items="${allReviews}">
                <div class="review-full-card">
    <div class="review-item-container" style="display: flex; gap: 15px;">
        <div class="avatar-column">
            <img src="images/${not empty r.userAvatar ? r.userAvatar : 'default-user.jpg'}" 
                 class="review-avatar" 
                 style="width: 45px; height: 45px; border-radius: 50%; object-fit: cover; border: 1px solid rgba(0, 240, 255, 0.3);" 
                 onerror="this.onerror=null; this.src='https://ui-avatars.com/api/?name=${r.userName}&background=random';">
        </div>

        <div class="content-column" style="flex: 1;">
            <h4 style="margin: 0; font-size: 0.95rem; color: #fff;">${r.userName}</h4>
            
            <div class="stars" style="color: #ffd700; margin: 4px 0; font-size: 0.8rem;">
                <c:forEach begin="1" end="${r.stars}">⭐</c:forEach>
            </div>
            
            <div class="review-meta" style="font-size: 0.8rem; color: rgba(255, 255, 255, 0.5); margin-bottom: 8px;">
                <span>Phân loại hàng: ${r.productName}, ${r.color}, ${r.size}</span> | 
                <span>${r.dateCreated}</span>
            </div>

            <div class="review-content" style="line-height: 1.5; font-size: 0.95rem; color: #eee;">
                ${r.content}
            </div>

            <%-- Giữ nguyên đường dẫn ảnh khách đánh giá vì ní bảo nó đã hiện rồi --%>
            <c:if test="${not empty r.image}">
                <div class="review-img-container" style="margin-top: 12px;">
                    <img src="uploads/reviews/${r.image}" 
                         class="review-img-item" 
                         style="width: 120px; height: 120px; border-radius: 8px; object-fit: cover; cursor: zoom-in;"
                         onclick="openLightbox(this.src)"
                         onerror="this.style.display='none'">
                </div>
            </c:if>

            <c:if test="${not empty r.shopReply}">
                <div class="shop-reply" style="margin-top: 12px; background: rgba(0, 240, 255, 0.05); padding: 12px; border-radius: 8px; border-left: 3px solid #00f0ff;">
                    <strong style="color: #00f0ff; font-size: 0.85rem;">Phản Hồi Của Người Bán:</strong>
                    <p style="margin: 5px 0 0 0; font-size: 0.9rem; color: rgba(255,255,255,0.7);">
                        ${r.shopReply}
                    </p>
                </div>
            </c:if>
        </div>
    </div>
</div>
            </c:forEach>
        </c:when>

        <%-- TRƯỜNG HỢP CHƯA CÓ ĐÁNH GIÁ --%>
        <c:otherwise>
            <div style="text-align: center; padding: 60px 20px; color: rgba(255,255,255,0.3);">
                <div style="font-size: 4rem; margin-bottom: 20px; opacity: 0.2;">
                    <i class="fa-solid fa-comments-slash"></i>
                </div>
                <h3 style="color: #fff; font-weight: 400;">Chưa có đánh giá nào</h3>
                <p style="font-size: 0.9rem; margin-top: 10px;">
                    Mục này hiện đang trống, ní hãy quay lại sau hoặc chọn mục khác nhé!
                </p>
            </div>
        </c:otherwise>
    </c:choose>
</div>
    </div>
</div>

<div id="lightbox" onclick="this.style.display='none'" style="display:none; position:fixed; z-index:9999; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.9); justify-content:center; align-items:center;">
    <img id="lightbox-img" src="" style="max-width:90%; max-height:90%; border-radius:10px; border: 2px solid #00f0ff;">
</div>

<jsp:include page="footer.jsp"/>

<script>
    function openLightbox(src) {
        document.getElementById('lightbox-img').src = src;
        document.getElementById('lightbox').style.display = 'flex';
    }
</script>

</body>
</html>