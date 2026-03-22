<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng ký | Giao diện Liquid Glass</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --neon-blue: #00f0ff;
            --neon-red: #ff4b3a;
            --glass-white: rgba(255, 255, 255, 0.05);
        }

        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
        
        body { 
            background: #061f25; 
            min-height: 100vh; 
            display: flex; 
            justify-content: center; 
            align-items: center; 
            overflow: hidden; 
            position: relative; 
            color: #fff; 
        }
        
        .color-orb { position: fixed; filter: blur(80px); z-index: 0; opacity: 0.8; border-radius: 50%; animation: float 8s ease-in-out infinite alternate; }
        .orb-1 { width: 400px; height: 400px; background: #ff007f; top: -100px; left: -100px; }
        .orb-2 { width: 500px; height: 500px; background: #00f0ff; bottom: -150px; right: -100px; animation-delay: -4s; }
        .orb-3 { width: 300px; height: 300px; background: #ffd700; top: 50%; left: 50%; transform: translate(-50%, -50%); opacity: 0.4; }
        
        @keyframes float { 0% { transform: translateY(0px) scale(1); } 100% { transform: translateY(30px) scale(1.1); } }

        .glass-container {
            position: relative; 
            width: 450px; 
            height: 580px; 
            z-index: 10; 
            border-radius: 40px;
            background: var(--glass-white); 
            backdrop-filter: blur(25px); 
            -webkit-backdrop-filter: blur(25px);
            border: 1px solid rgba(255, 255, 255, 0.1); 
            box-shadow: 0 25px 45px rgba(0, 0, 0, 0.4);
            display: flex;
            flex-direction: column;
            overflow: hidden; 
        }

        .scrollable-content {
            flex: 1;
            overflow-y: scroll; 
            padding: 50px 35px 40px;
            scrollbar-width: none; 
            -ms-overflow-style: none; 
        }
        .scrollable-content::-webkit-scrollbar { display: none; }

        .glass-container h2 { font-size: 30px; margin-bottom: 30px; text-align: center; letter-spacing: 1px; text-transform: uppercase; }

        .input-group { margin-bottom: 18px; }
        .input-group input { 
            width: 100%; padding: 16px 20px; border-radius: 15px; 
            background: rgba(255, 255, 255, 0.08); border: 1px solid rgba(255, 255, 255, 0.1); 
            outline: none; color: #fff; font-size: 15px; transition: 0.3s; 
        }
        .input-group input:focus { border-color: var(--neon-blue); box-shadow: 0 0 12px rgba(0, 240, 255, 0.2); }

        .btn-submit { 
            width: 100%; padding: 16px; border-radius: 15px; border: 1px solid var(--neon-blue); 
            background: transparent; color: #fff; font-weight: bold; cursor: pointer; margin-top: 10px; transition: 0.3s; text-transform: uppercase;
        }
        .btn-submit:hover { background: var(--neon-blue); color: #061f25; box-shadow: 0 0 20px var(--neon-blue); }

        .login-link { text-align: center; margin-top: 20px; font-size: 14px; color: rgba(255,255,255,0.7); }
        .login-link a { color: var(--neon-blue); text-decoration: none; font-weight: bold; }

        .social-section { margin-top: 35px; border-top: 1px solid rgba(255,255,255,0.1); padding-top: 25px; }
        .social-text { font-size: 11px; color: rgba(255,255,255,0.3); text-align: center; margin-bottom: 20px; letter-spacing: 2px; }
        .social-buttons { display: flex; gap: 15px; justify-content: center; }
        .btn-social { 
            width: 50px; height: 50px; border-radius: 50%; border: 1px solid rgba(255,255,255,0.1); 
            display: flex; align-items: center; justify-content: center; color: #fff; text-decoration: none; transition: 0.3s;
            background: rgba(255, 255, 255, 0.02);
        }
        .btn-social:hover { border-color: var(--neon-blue); color: var(--neon-blue); transform: translateY(-3px); }

        .btn-back {
            position: absolute; top: 25px; left: 25px; width: 42px; height: 42px; border-radius: 50%;
            border: 1px solid rgba(255, 255, 255, 0.2); display: flex; align-items: center; justify-content: center;
            color: #fff; text-decoration: none; z-index: 20; background: rgba(255, 255, 255, 0.1); transition: 0.3s ease;
        }
        .btn-back:hover { border-color: var(--neon-blue); box-shadow: 0 0 15px var(--neon-blue); color: var(--neon-blue); }

        /* TOAST LỖI CHÈN GIỮA MƯỢT MÀ */
        .vnn-error-toast {
            width: 100%; background: rgba(255, 75, 58, 0.15); backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 75, 58, 0.4); border-radius: 15px; padding: 10px; margin-top: 15px;
            color: var(--neon-red); font-size: 13px; font-weight: 500; display: flex; align-items: center; justify-content: center; gap: 10px;
            box-shadow: 0 5px 15px rgba(255, 75, 58, 0.2); transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            max-height: 100px; opacity: 1; overflow: hidden;
        }
        .vnn-hidden { max-height: 0; padding: 0; margin: 0; opacity: 0; border: none; pointer-events: none; }
    </style>
</head>
<body>
    <div class="color-orb orb-1"></div><div class="color-orb orb-2"></div><div class="color-orb orb-3"></div>

    <div class="glass-container">
        <a href="login.jsp" class="btn-back" title="Quay lại Đăng nhập"><i class="fas fa-chevron-left"></i></a>
        <div class="scrollable-content">
            <form action="<%=request.getContextPath()%>/RegisterServlet" method="POST">
                <h2>Đăng Ký</h2>
                <div class="input-group"><input type="text" name="fullname" placeholder="Họ và Tên" required></div>
                <div class="input-group"><input type="email" name="email" placeholder="Địa chỉ Email" required></div>
                <div class="input-group"><input type="password" name="password" placeholder="Mật khẩu" required></div>
                
                <button type="submit" class="btn-submit">Tạo Tài Khoản</button>

                <%-- HIỂN THỊ LỖI --%>
                <% 
                    String error = request.getParameter("error");
                    if(error != null) { 
                %>
                    <div id="error-toast" class="vnn-error-toast">
                        <i class="fas fa-exclamation-circle"></i>
                        <span>
                            <% if("exists".equals(error)) { %> Email hoặc Tên đã tồn tại!
                            <% } else if("system".equals(error)) { %> Lỗi hệ thống! Thử lại sau.
                            <% } else { %> Đăng ký thất bại! <% } %>
                        </span>
                    </div>
                <% } %>

                <div class="login-link">Bạn đã có tài khoản? <a href="login.jsp">Đăng Nhập</a></div>

                <div class="social-section">
                    <p class="social-text">HOẶC ĐĂNG KÝ QUA</p>
                    <div class="social-buttons">
                        <a href="#" class="btn-social"><i class="fab fa-google"></i></a>
                        <a href="#" class="btn-social"><i class="fab fa-facebook-f"></i></a>
                        <a href="#" class="btn-social"><i class="fab fa-apple"></i></a>
                    </div>
                </div>
            </form>
        </div>
    </div>

    <script>
        window.onload = function() {
            var toast = document.getElementById("error-toast");
            if(toast) {
                setTimeout(function() { toast.classList.add("vnn-hidden"); }, 3000);
            }
        };
    </script>
</body>
</html>