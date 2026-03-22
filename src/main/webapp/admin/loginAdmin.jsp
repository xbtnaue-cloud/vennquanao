<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng nhập Hệ thống</title>
    <style>
        :root {
            --glass-bg: rgba(255, 255, 255, 0.07);
            --glass-border: rgba(255, 255, 255, 0.18);
            --input-bg: rgba(0, 0, 0, 0.2);
            --text-color: #ffffff;
        }

        body {
            margin: 0;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #0a0f1e; /* Nền tối sâu */
            overflow: hidden;
            position: relative;
        }

        /* Hiệu ứng các khối chất lỏng chuyển động ngầm */
        .background-blobs {
            position: absolute;
            width: 100%;
            height: 100%;
            z-index: -1;
        }

        .blob {
            position: absolute;
            border-radius: 50%;
            filter: blur(80px);
            opacity: 0.4;
            animation: move 15s infinite alternate ease-in-out;
        }

        /* Chỉ dùng tông màu xanh biển sâu và trắng để làm nổi bật kính */
        .blob-1 { width: 450px; height: 450px; background: #1e3a8a; top: -10%; left: 10%; }
        .blob-2 { width: 350px; height: 350px; background: #0ea5e9; bottom: 10%; right: 15%; animation-delay: -7s; }

        @keyframes move {
            from { transform: translate(0, 0) scale(1); }
            to { transform: translate(50px, 80px) scale(1.1); }
        }

        /* THẺ KÍNH CHÍNH (LIQUID GLASS CARD) */
        .glass-card {
            width: 380px;
            padding: 50px 40px;
            border-radius: 35px;
            background: var(--glass-bg);
            backdrop-filter: blur(25px);
            -webkit-backdrop-filter: blur(25px);
            border: 1px solid var(--glass-border);
            
            /* Đổ bóng tạo hiệu ứng nổi khối trên mặt nước */
            box-shadow: 
                0 25px 50px -12px rgba(0, 0, 0, 0.7),
                inset 0 1px 1px rgba(255, 255, 255, 0.2);
            
            text-align: center;
            position: relative;
            z-index: 1;
        }

        .title {
            font-size: 24px;
            font-weight: 600;
            color: var(--text-color);
            margin-bottom: 40px;
            letter-spacing: 2px;
            text-shadow: 0 2px 10px rgba(0,0,0,0.3);
        }

        /* FORM VÀ INPUT */
        form {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }

        .glass-input {
            width: 100%;
            padding: 16px 20px;
            border-radius: 15px;
            border: 1px solid rgba(255, 255, 255, 0.1);
            background: var(--input-bg);
            color: #fff;
            font-size: 15px;
            outline: none;
            box-sizing: border-box;
            transition: all 0.3s ease;
        }

        .glass-input:focus {
            background: rgba(255, 255, 255, 0.1);
            border-color: #38bdf8;
            box-shadow: 0 0 15px rgba(56, 189, 248, 0.2);
        }

        /* NÚT BẤM CÂN ĐỐI */
       .login-btn {
    width: 100%;
    padding: 16px;
    margin-top: 10px;
    border: none;
    border-radius: 15px;
    
    /* Đổi từ trắng sang màu xanh Liquid */
    background: linear-gradient(135deg, #00d2ff 0%, #3a7bd5 100%);
    background-size: 200% auto; /* Hỗ trợ hiệu ứng chuyển động */
    
    color: #ffffff; /* Đổi chữ sang màu trắng cho dễ nhìn trên nền xanh */
    font-size: 16px;
    font-weight: 700;
    cursor: pointer;
    transition: all 0.4s ease;
    
    /* Đổ bóng màu xanh nhẹ */
    box-shadow: 0 4px 15px rgba(0, 210, 255, 0.3);
}

.login-btn:hover {
    /* Hiệu ứng khi di chuột vào: màu xanh sáng hơn và di chuyển gradient */
    background-position: right center;
    transform: translateY(-2px);
    box-shadow: 0 8px 25px rgba(58, 123, 213, 0.5);
}

        .footer {
            margin-top: 30px;
            font-size: 13px;
            color: rgba(255, 255, 255, 0.5);
        }

        /* Hộp lỗi đồng bộ giao diện */
        .error-box {
            margin-top: 20px;
            padding: 12px;
            border-radius: 12px;
            background: rgba(239, 68, 68, 0.15);
            border: 1px solid rgba(239, 68, 68, 0.3);
            color: #fca5a5;
            font-size: 14px;
        }
    </style>
</head>
<body>

    <div class="background-blobs">
        <div class="blob blob-1"></div>
        <div class="blob blob-2"></div>
    </div>

    <div class="glass-card">
        <div class="title">ADMIN LOGIN</div>

        <form action="<%=request.getContextPath()%>/AdminLoginServlet" method="post">
            <input class="glass-input" type="text" name="username" placeholder="Tên đăng nhập" required>
            <input class="glass-input" type="password" name="password" placeholder="Mật khẩu" required>
            <button class="login-btn" type="submit">ĐĂNG NHẬP</button>
        </form>

        <div class="footer">
            Hệ thống quản lý nội bộ
        </div>

        <%
            String error = request.getParameter("error");
            if(error != null){
        %>
            <div class="error-box">
                Sai tên đăng nhập hoặc mật khẩu!
            </div>
        <%
            }
        %>
    </div>

</body>
</html>