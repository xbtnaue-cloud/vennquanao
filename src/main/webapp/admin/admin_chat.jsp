<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Chat - VennShop</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --glass: rgba(255, 255, 255, 0.05);
            --neon-cyan: #00f0ff;
            --border: rgba(255, 255, 255, 0.1);
        }

        body {
            background: #060b10;
            color: #fff;
            font-family: 'Segoe UI', sans-serif;
            margin: 0;
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .admin-chat-container {
            width: 95%;
            max-width: 1200px;
            height: 85vh;
            background: var(--glass);
            backdrop-filter: blur(20px);
            border: 1px solid var(--border);
            border-radius: 24px;
            display: flex;
            overflow: hidden;
            box-shadow: 0 25px 50px rgba(0,0,0,0.5);
        }

        /* SIDEBAR KHÁCH HÀNG */
        .chat-sidebar {
            width: 350px;
            border-right: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            background: rgba(0, 0, 0, 0.2);
        }

        .sidebar-header {
            padding: 24px;
            font-size: 18px;
            font-weight: bold;
            color: var(--neon-cyan);
            border-bottom: 1px solid var(--border);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        #admin-customer-list {
            flex: 1;
            overflow-y: auto;
        }

        .user-item {
            padding: 15px 20px;
            cursor: pointer;
            transition: 0.3s;
            border-bottom: 1px solid rgba(255,255,255,0.03);
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .user-item:hover, .user-item.active {
            background: rgba(0, 240, 255, 0.1);
        }

        .user-avatar {
            width: 45px;
            height: 45px;
            border-radius: 50%;
            background: var(--neon-cyan);
            display: flex;
            align-items: center;
            justify-content: center;
            color: #000;
            font-weight: bold;
        }

        /* KHUNG CHAT CHÍNH */
        .chat-main {
            flex: 1;
            display: flex;
            flex-direction: column;
        }

        .chat-header {
            padding: 20px;
            background: rgba(255,255,255,0.02);
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        #admin-chat-box {
            flex: 1;
            padding: 24px;
            overflow-y: auto;
            display: flex;
            flex-direction: column;
            gap: 12px;
            background: url('https://www.transparenttextures.com/patterns/carbon-fibre.png');
        }

        /* TIN NHẮN BUBBLE */
        .msg { max-width: 70%; padding: 10px 16px; border-radius: 16px; font-size: 14px; line-height: 1.5; }
        .msg.khach { align-self: flex-start; background: rgba(255,255,255,0.1); border-bottom-left-radius: 2px; }
        .msg.shop { align-self: flex-end; background: rgba(0, 240, 255, 0.2); border: 1px solid var(--neon-cyan); border-bottom-right-radius: 2px; }

        /* INPUT AREA */
        .chat-input-area {
            padding: 20px;
            background: rgba(0,0,0,0.3);
            display: flex;
            gap: 12px;
        }

        .chat-input-area input {
            flex: 1;
            background: rgba(255,255,255,0.05);
            border: 1px solid var(--border);
            border-radius: 30px;
            padding: 12px 20px;
            color: #fff;
            outline: none;
        }

        .chat-input-area input:focus { border-color: var(--neon-cyan); }

        .chat-input-area button {
            background: var(--neon-cyan);
            border: none;
            width: 45px;
            height: 45px;
            border-radius: 50%;
            cursor: pointer;
            transition: 0.3s;
        }

        .chat-input-area button:hover { transform: scale(1.1); box-shadow: 0 0 15px var(--neon-cyan); }
    </style>
</head>
<body>

<div class="admin-chat-container">
    <div class="chat-sidebar">
        <div class="sidebar-header">
            <i class="fas fa-comments"></i> KHÁCH HÀNG
        </div>
        <div id="admin-customer-list">
            </div>
    </div>

    <div class="chat-main">
        <div class="chat-header">
            <div>Đang hỗ trợ: <span id="current-user-name" style="color:var(--neon-cyan)">...</span></div>
            <button onclick="loadMessages()" style="background:none; border:none; color:#888; cursor:pointer;"><i class="fas fa-sync-alt"></i></button>
        </div>
        
        <div id="admin-chat-box">
            <p style="text-align:center; color:#555; margin-top:50px;">Vui lòng chọn một khách hàng để xem nội dung</p>
        </div>

        <div class="chat-input-area">
            <input type="text" id="admin-msg-input" placeholder="Nhập tin nhắn phản hồi..." onkeydown="if(event.key==='Enter') sendMessage()">
            <button onclick="sendMessage()"><i class="fas fa-paper-plane"></i></button>
        </div>
    </div>
</div>

<script>
    let currentSelectedUserId = null;

    // 1. Tự động load danh sách khách hàng khi mở trang
    document.addEventListener("DOMContentLoaded", () => {
        loadCustomerList();
        setInterval(loadCustomerList, 10000); // 10s cập nhật danh sách 1 lần
    });

    function loadCustomerList() {
        fetch('AdminChatServlet?action=getList')
            .then(r => r.json())
            .then(data => {
                let html = '';
                data.forEach(user => {
                    html += `
                        <div class="user-item \${currentSelectedUserId == user.id ? 'active' : ''}" onclick="selectUser(\${user.id}, '\${user.name}')">
                            <div class="user-avatar">\${user.name.charAt(0).toUpperCase()}</div>
                            <div style="flex:1">
                                <div style="font-weight:bold">\${user.name}</div>
                                <div style="font-size:11px; color:#888">\${user.lastMsg}</div>
                            </div>
                            \${user.unread > 0 ? '<span style="background:red; border-radius:50%; width:8px; height:8px;"></span>' : ''}
                        </div>`;
                });
                document.getElementById("admin-customer-list").innerHTML = html;
            });
    }

    function selectUser(id, name) {
        currentSelectedUserId = id;
        document.getElementById("current-user-name").innerText = name;
        loadMessages();
    }

    function loadMessages() {
        if(!currentSelectedUserId) return;
        fetch('GetTinNhanServlet?khachhang_id=' + currentSelectedUserId)
            .then(r => r.json())
            .then(data => {
                let html = '';
                data.forEach(msg => {
                    let type = msg.nguoi_gui === 'shop' ? 'shop' : 'khach';
                    html += `<div class="msg \${type}">\${msg.noidung}</div>`;
                });
                const box = document.getElementById("admin-chat-box");
                box.innerHTML = html;
                box.scrollTop = box.scrollHeight;
            });
    }

    function sendMessage() {
        const input = document.getElementById("admin-msg-input");
        const noiDung = input.value.trim();
        if(!noiDung || !currentSelectedUserId) return;

        fetch('SendTinNhanServlet', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: `noidung=\${encodeURIComponent(noiDung)}&khachhang_id=\${currentSelectedUserId}&nguoi_gui=shop`
        })
        .then(r => r.json())
        .then(data => {
            if(data.status === 'success') {
                input.value = '';
                loadMessages();
            }
        });
    }
</script>
</body>
</html>