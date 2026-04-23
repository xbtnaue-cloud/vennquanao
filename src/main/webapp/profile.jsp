<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*, util.DBConnection" %>
<%
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");

    Integer customerID = (Integer) session.getAttribute("customerID");
    if (customerID == null) { response.sendRedirect("login.jsp"); return; }

    // Ưu tiên lấy ảnh từ Session (để cập nhật ngay sau khi upload)
    String customerAvatar = (String) session.getAttribute("customerAvatar");
    String userName = "", email = "", status = "", createdAt = "";

    try (Connection conn = DBConnection.getConnection()) {
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM taikhoan_khach WHERE id = ?");
        ps.setInt(1, customerID);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            userName = rs.getString("username");
            email = rs.getString("email");
            status = rs.getString("status");
            createdAt = rs.getString("created_at");
            // Nếu session chưa có, lấy từ DB
            if (customerAvatar == null) {
                customerAvatar = rs.getString("avatar");
                session.setAttribute("customerAvatar", customerAvatar);
            }
        }
    } catch (Exception e) { e.printStackTrace(); }

    String avatarChar = (userName != null && !userName.isEmpty()) ? userName.substring(0, 1).toUpperCase() : "V";
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hồ sơ cá nhân | VENNSHOP</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --neon-blue: #00f0ff;
            --neon-red: #ff453a;
            --glass: rgba(255, 255, 255, 0.05);
            --glass-border: rgba(255, 255, 255, 0.1);
            --text-main: #ffffff;
            --text-dim: rgba(255, 255, 255, 0.5);
            --ease: cubic-bezier(0.2, 0.8, 0.2, 1);
        }

        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', sans-serif; }
        body { background: #061f25; min-height: 100vh; color: var(--text-main); display: flex; justify-content: center; align-items: center; padding: 40px 20px; overflow-x: hidden; }

        .orb { position: fixed; filter: blur(100px); z-index: -1; opacity: 0.4; border-radius: 50%; animation: float 15s infinite alternate; }
        .orb-1 { width: 500px; height: 500px; background: #ff007f; top: -150px; left: -100px; }
        .orb-2 { width: 600px; height: 600px; background: var(--neon-blue); bottom: -200px; right: -150px; }
        @keyframes float { 0% { transform: translate(0,0); } 100% { transform: translate(40px, 40px); } }

        .container { width: 100%; max-width: 950px; z-index: 10; position: relative; }

        .profile-wrapper { 
            background: var(--glass); 
            backdrop-filter: blur(35px); -webkit-backdrop-filter: blur(35px); 
            border: 1px solid var(--glass-border); border-radius: 45px; 
            padding: 50px; box-shadow: 0 40px 100px rgba(0, 0, 0, 0.6); 
            display: grid; grid-template-columns: 280px 1fr; gap: 40px; 
            position: relative; 
        }

        .btn-exit { 
            position: absolute; top: 30px; left: 30px; 
            width: 40px; height: 40px; border-radius: 50%; 
            border: 1px solid var(--glass-border); background: rgba(255,255,255,0.05); 
            display: flex; align-items: center; justify-content: center; 
            color: #fff; text-decoration: none; transition: 0.3s var(--ease); 
        }
        .btn-exit:hover { background: var(--neon-blue); color: #061f25; box-shadow: 0 0 15px var(--neon-blue); transform: scale(1.1); }

        .sidebar { text-align: center; border-right: 1px solid var(--glass-border); padding-right: 40px; margin-top: 20px; }
        
        /* AVATAR BOX VỚI CHỨC NĂNG SỬA */
        .avatar-box { 
            width: 130px; height: 130px; border-radius: 50%; 
            background: linear-gradient(135deg, var(--neon-blue), #0072ff); 
            margin: 0 auto 20px; position: relative;
            display: flex; align-items: center; justify-content: center; 
            font-size: 55px; font-weight: 800; border: 3px solid var(--neon-blue); 
            box-shadow: 0 0 30px rgba(0, 240, 255, 0.4); 
            cursor: pointer; overflow: hidden;
        }
        .avatar-box img { width: 100%; height: 100%; object-fit: cover; }
        
        /* Hiệu ứng khi hover vào để đổi ảnh */
        .avatar-overlay {
            position: absolute; top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(0,0,0,0.5); display: flex; align-items: center; justify-content: center;
            opacity: 0; transition: 0.3s;
        }
        .avatar-box:hover .avatar-overlay { opacity: 1; }
        .avatar-overlay i { font-size: 24px; color: #fff; }

        .user-name { font-size: 26px; text-transform: uppercase; letter-spacing: 2px; color: var(--neon-blue); margin-bottom: 30px; }

        .tab-btn { 
            width: 100%; background: var(--neon-blue); color: #061f25; 
            border: 1px solid var(--neon-blue); padding: 15px; border-radius: 18px; 
            font-weight: 800; text-transform: uppercase; font-size: 13px; text-align: left;
            box-shadow: 0 0 20px var(--neon-blue); margin-bottom: 20px;
        }
        .tab-btn i { margin-right: 10px; }

        .btn-logout { 
            display: flex; align-items: center; gap: 10px;
            color: var(--neon-red); text-decoration: none; font-size: 13px; font-weight: 800;
            padding: 12px; border-radius: 15px; 
            border: 1px solid rgba(255, 69, 58, 0.4); background: rgba(255, 69, 58, 0.05);
            transition: 0.3s;
        }
        .btn-logout:hover { background: var(--neon-red); color: #fff; box-shadow: 0 0 20px rgba(255, 69, 58, 0.5); }

        .content-area { padding-top: 20px; }
        .section-title { font-size: 14px; font-weight: 800; letter-spacing: 2px; color: var(--neon-blue); margin-bottom: 25px; text-transform: uppercase; }

        .info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
        .info-card { background: rgba(0,0,0,0.2); border: 1px solid var(--glass-border); border-radius: 25px; padding: 25px; }
        .info-label { font-size: 11px; text-transform: uppercase; color: var(--text-dim); letter-spacing: 1px; margin-bottom: 8px; }
        .info-val { font-size: 16px; font-weight: 600; color: #fff; }
    </style>
</head>
<body>
    <div class="orb orb-1"></div>
    <div class="orb orb-2"></div>

    <div class="container">
        <div class="profile-wrapper">
            <a href="index.jsp" class="btn-exit"><i class="fas fa-times"></i></a>
            
            <div class="sidebar">
                <form id="avatarForm" action="UploadAvatarServlet" method="POST" enctype="multipart/form-data" style="display:none;">
                    <input type="file" name="avatar" id="avatarInput" accept="image/*" onchange="document.getElementById('avatarForm').submit();">
                </form>

                <div class="avatar-box" onclick="document.getElementById('avatarInput').click();">
                    <% if (customerAvatar != null && !customerAvatar.isEmpty()) { %>
                        <img src="images/<%= customerAvatar %>" alt="Avatar">
                    <% } else { %>
                        <%= avatarChar %>
                    <% } %>
                    <div class="avatar-overlay">
                        <i class="fas fa-camera"></i>
                    </div>
                </div>

                <div class="user-name"><%= userName %></div>
                
                <button class="tab-btn"><i class="fas fa-user-circle"></i> Thông tin cá nhân</button>

                <a href="LogoutServletkhachhang" class="btn-logout">
                    <i class="fas fa-sign-out-alt"></i> ĐĂNG XUẤT
                </a>
            </div>

            <div class="content-area">
                <h3 class="section-title">Hồ sơ người dùng</h3>
                <div class="info-grid">
                    <div class="info-card">
                        <div class="info-label">Tên tài khoản</div>
                        <div class="info-val"><%= userName %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Email liên kết</div>
                        <div class="info-val"><%= email %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Ngày gia nhập</div>
                        <div class="info-val"><%= createdAt %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Trạng thái tài khoản</div>
                        <div class="info-val" style="color: var(--neon-blue);"><%= status %></div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>