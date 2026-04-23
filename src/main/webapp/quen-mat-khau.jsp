<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Khôi phục mật khẩu | Liquid Glass</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        /* Dùng lại toàn bộ CSS từ file login của bạn */
        :root { --neon-blue: #00f0ff; --neon-red: #ff4b3a; --glass-white: rgba(255, 255, 255, 0.05); }
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', sans-serif; }
        body { background: #061f25; min-height: 100vh; display: flex; justify-content: center; align-items: center; overflow: hidden; position: relative; color: #fff; }
        
        .color-orb { position: fixed; filter: blur(80px); z-index: 0; opacity: 0.8; border-radius: 50%; animation: float 8s ease-in-out infinite alternate; }
        .orb-1 { width: 400px; height: 400px; background: #ff007f; top: -100px; left: -100px; }
        .orb-2 { width: 500px; height: 500px; background: #00f0ff; bottom: -150px; right: -100px; }
        @keyframes float { 0% { transform: translateY(0px); } 100% { transform: translateY(30px); } }

        .glass-container {
            position: relative; width: 450px; padding: 50px 35px; z-index: 10; border-radius: 40px;
            background: var(--glass-white); backdrop-filter: blur(25px); -webkit-backdrop-filter: blur(25px);
            border: 1px solid rgba(255, 255, 255, 0.1); box-shadow: 0 25px 45px rgba(0, 0, 0, 0.4);
        }

        .btn-back { 
    position: absolute; 
    top: 25px; 
    left: 25px; 
    width: 42px; 
    height: 42px; 
    border-radius: 50%; 
    border: 1px solid rgba(255, 255, 255, 0.2); 
    display: flex; 
    align-items: center; 
    justify-content: center; 
    color: #fff; 
    text-decoration: none; 
    z-index: 20;
    background: rgba(255, 255, 255, 0.1); 
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); /* Hiệu ứng mượt hơn */
    backdrop-filter: blur(5px);
}
.btn-back:hover { 
    border-color: var(--neon-blue); 
    box-shadow: 0 0 15px var(--neon-blue); 
    color: var(--neon-blue); 
    transform: translateX(-3px); /* Nhích nhẹ sang trái tạo cảm giác "quay lại" */
    background: rgba(0, 240, 255, 0.1);
}
.btn-back:active {
    transform: scale(0.9);
}

        h2 { font-size: 26px; margin-bottom: 25px; text-align: center; text-transform: uppercase; letter-spacing: 1px; }
        p { text-align: center; font-size: 13px; color: rgba(255,255,255,0.6); margin-bottom: 25px; }

        .input-group { margin-bottom: 20px; }
        .input-group input { width: 100%; padding: 16px; border-radius: 15px; background: rgba(255, 255, 255, 0.08); border: 1px solid rgba(255, 255, 255, 0.1); outline: none; color: #fff; }
        .input-group input:focus { border-color: var(--neon-blue); box-shadow: 0 0 10px rgba(0, 240, 255, 0.2); }

        .btn-submit { width: 100%; padding: 16px; border-radius: 15px; border: 1px solid var(--neon-blue); background: transparent; color: #fff; font-weight: bold; cursor: pointer; transition: 0.3s; text-transform: uppercase; }
        .btn-submit:hover { background: var(--neon-blue); color: #061f25; box-shadow: 0 0 20px var(--neon-blue); }
    </style>
</head>
<body>
    <div class="color-orb orb-1"></div>
    <div class="color-orb orb-2"></div>

    <div class="glass-container">
        <a href="login.jsp" class="btn-back"><i class="fas fa-chevron-left"></i></a>
        
        <form action="<%=request.getContextPath()%>/QuenMatKhauServlet" method="POST">
            <h2>Đặt lại mật khẩu</h2>
            <p>Vui lòng nhập Email và mật khẩu mới của bạn</p>
            
            <div class="input-group">
                <input type="email" name="email" placeholder="Email đã đăng ký" required>
            </div>
            
            <div class="input-group">
                <input type="password" name="newPassword" placeholder="Mật khẩu mới" required>
            </div>

            <div class="input-group">
                <input type="password" name="confirmPassword" placeholder="Xác nhận mật khẩu mới" required>
            </div>

            <button type="submit" class="btn-submit">Cập nhật mật khẩu</button>
        </form>
    </div>
</body>
</html>