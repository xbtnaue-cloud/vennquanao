<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
    /* CSS cho Footer Liquid Glass */
    .glass-footer-wrapper {
        margin-top: 80px; /* Tạo khoảng cách với nội dung phía trên */
        padding-bottom: 30px; 
        display: flex;
        justify-content: center;
        font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        position: relative;
        z-index: 10;
    }

    .glass-footer {
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        justify-content: space-between;
        width: 95%;
        max-width: 1400px;
        padding: 25px 40px;
        border-radius: 30px; /* Bo góc mềm mại như viên thuốc */
        
        /* Hiệu ứng kính lỏng */
        background: rgba(255, 255, 255, 0.05);
        backdrop-filter: blur(20px);
        -webkit-backdrop-filter: blur(20px);
        border: 1px solid rgba(255, 255, 255, 0.2);
        border-bottom: 1px solid rgba(255, 255, 255, 0.05); /* Viền dưới mờ hơn tạo khối */
        border-right: 1px solid rgba(255, 255, 255, 0.05);
        box-shadow: 0 15px 35px rgba(0, 0, 0, 0.2), 
                    inset 0 0 15px rgba(255, 255, 255, 0.05);
        color: rgba(255, 255, 255, 0.8);
    }

    /* Phía trái: Thương hiệu */
    .glass-footer .footer-brand {
        display: flex;
        flex-direction: column;
        gap: 5px;
    }

    .glass-footer .footer-brand strong {
        font-size: 22px;
        color: #fff;
        letter-spacing: 1px;
        text-shadow: 0 0 10px rgba(255, 255, 255, 0.3);
    }

    .glass-footer .footer-brand span {
        font-size: 14px;
        color: rgba(255, 255, 255, 0.6);
    }

    /* Ở giữa: Liên hệ */
    .glass-footer .footer-contact {
        display: flex;
        gap: 30px;
        font-size: 15px;
    }

    .glass-footer .footer-contact div {
        display: flex;
        align-items: center;
        gap: 10px;
        transition: all 0.3s ease;
        cursor: pointer;
    }

    /* Hiệu ứng sáng chữ khi di chuột vào thông tin liên hệ */
    .glass-footer .footer-contact div:hover {
        color: #00f0ff;
        text-shadow: 0 0 8px rgba(0, 240, 255, 0.5);
        transform: translateY(-2px);
    }

    .glass-footer .footer-contact i {
        color: #00f0ff; /* Icon màu xanh neon */
        font-size: 18px;
    }

    /* Phía phải: Mạng xã hội */
    .glass-footer .footer-social {
        display: flex;
        gap: 15px;
    }

    /* Nút icon tròn kính */
    .glass-footer .footer-social a {
        color: rgba(255, 255, 255, 0.8);
        font-size: 18px;
        width: 45px;
        height: 45px;
        display: flex;
        align-items: center;
        justify-content: center;
        border-radius: 50%;
        background: rgba(255, 255, 255, 0.05);
        border: 1px solid rgba(255, 255, 255, 0.15);
        text-decoration: none;
        transition: all 0.3s ease;
    }

    /* Hiệu ứng phát sáng và nảy lên khi hover icon mạng xã hội */
    .glass-footer .footer-social a:hover {
        background: rgba(255, 255, 255, 0.1);
        color: #00f0ff;
        border-color: #00f0ff;
        transform: translateY(-5px);
        box-shadow: 0 8px 20px rgba(0, 0, 0, 0.2),
                    0 0 12px rgba(0, 240, 255, 0.4),
                    inset 0 0 8px rgba(0, 240, 255, 0.2);
    }

    /* Đảm bảo Footer không bị vỡ trên màn hình điện thoại nhỏ */
    @media (max-width: 900px) {
        .glass-footer {
            flex-direction: column;
            text-align: center;
            gap: 25px;
            padding: 30px 20px;
        }
        .glass-footer .footer-contact {
            flex-direction: column;
            gap: 15px;
        }
    }
</style>

<footer class="glass-footer-wrapper">
    <div class="glass-footer">
        
        <div class="footer-brand">
            <strong>VennShop</strong>
            <span>Thời trang nam streetwear</span>
        </div>

        <div class="footer-contact">
            <div><i class="fas fa-map-marker-alt"></i> Nghệ An</div>
            <div><i class="fas fa-phone-alt"></i> 0123 456 789</div>
            <div><i class="fas fa-envelope"></i> shop@gmail.com</div>
        </div>

        <div class="footer-social">
            <a href="#" title="Facebook"><i class="fab fa-facebook-f"></i></a>
            <a href="#" title="Instagram"><i class="fab fa-instagram"></i></a>
            <a href="#" title="TikTok"><i class="fab fa-tiktok"></i></a>
        </div>

    </div>
</footer>