<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="menu.jsp" %>
<%@ page import="java.sql.*, java.util.*, util.DBConnection" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Hộp thư Hỗ trợ — VennShop</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        /* --- GIỮ NGUYÊN STYLE PRISM LĂNG KÍNH --- */
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
        body {
            font-family: 'Outfit', sans-serif;
            min-height: 100vh;
            background:
                radial-gradient(ellipse 80% 60% at 15% 10%,  rgba(0,120,255,0.38) 0%, transparent 60%),
                radial-gradient(ellipse 55% 70% at 85% 85%,  rgba(0,60,200,0.32) 0%, transparent 60%),
                linear-gradient(135deg, #000d1f 0%, #001433 45%, #000e24 100%);
            color: #e8f0fe;
            overflow: hidden;
        }
        .prism-accent { position: fixed; top: 0; left: 260px; right: 0; height: 1px; background: linear-gradient(90deg, transparent, rgba(0,140,255,0.5), transparent); z-index: 2; }
        
        .content { margin-left: 260px; padding: 30px; height: 100vh; display: flex; flex-direction: column; }
        .page-header { margin-bottom: 20px; }
        .page-title { font-size: 24px; font-weight: 600; color: #fff; }

        /* --- LAYOUT CHAT 2 CỘT --- */
        .chat-container {
            flex: 1;
            display: flex;
            background: rgba(255, 255, 255, 0.03);
            backdrop-filter: blur(30px);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 20px 50px rgba(0,0,0,0.4);
        }

        /* SIDEBAR TRÁI */
        .chat-sidebar {
            width: 320px;
            border-right: 1px solid rgba(255, 255, 255, 0.08);
            display: flex;
            flex-direction: column;
            background: rgba(0, 0, 0, 0.2);
        }
        .sidebar-search { padding: 15px; border-bottom: 1px solid rgba(255, 255, 255, 0.05); }
        .sidebar-search input {
            width: 100%; padding: 10px 15px; border-radius: 12px;
            background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1);
            color: #fff; font-size: 13px; outline: none;
        }

        #customer-list { flex: 1; overflow-y: auto; }
        .user-item {
            padding: 18px 20px; cursor: pointer; transition: 0.3s;
            border-bottom: 1px solid rgba(255, 255, 255, 0.03);
            display: flex; align-items: center; gap: 12px;
        }
        .user-item:hover, .user-item.active { background: rgba(0, 240, 255, 0.1); }
        .user-avatar {
            width: 42px; height: 42px; border-radius: 50%;
            background: linear-gradient(135deg, #00f0ff, #0072ff);
            display: flex; align-items: center; justify-content: center;
            color: #000; font-weight: 700; font-size: 14px;
        }

        /* KHUNG CHAT PHẢI */
        .chat-main { flex: 1; display: flex; flex-direction: column; background: rgba(0,0,0,0.1); }
        .chat-header {
            padding: 15px 25px; border-bottom: 1px solid rgba(255, 255, 255, 0.08);
            display: flex; justify-content: space-between; align-items: center;
        }
        
        #chat-window {
            flex: 1; padding: 25px; overflow-y: auto;
            display: flex; flex-direction: column; gap: 15px;
        }

        /* TIN NHẮN BUBBLE */
        .msg { max-width: 75%; padding: 12px 16px; border-radius: 18px; font-size: 14px; line-height: 1.5; position: relative; }
        .msg.khach { 
            align-self: flex-start; background: rgba(255,255,255,0.08); 
            border: 1px solid rgba(255,255,255,0.1); border-bottom-left-radius: 4px;
        }
        .msg.shop { 
            align-self: flex-end; background: rgba(0, 240, 255, 0.15); 
            border: 1px solid rgba(0, 240, 255, 0.4); border-bottom-right-radius: 4px; 
            color: #fff; box-shadow: 0 4px 15px rgba(0, 240, 255, 0.1);
        }
        .msg-time { font-size: 9px; opacity: 0.4; margin-top: 5px; display: block; }

        /* INPUT */
        .chat-input-area {
            padding: 20px; background: rgba(0,0,0,0.2);
            display: flex; gap: 12px; align-items: center;
        }
        .chat-input-area input {
            flex: 1; background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1);
            border-radius: 25px; padding: 12px 20px; color: #fff; outline: none;
        }
        .chat-input-area button {
            width: 45px; height: 45px; border-radius: 50%; border: none;
            background: #00f0ff; color: #000; cursor: pointer; transition: 0.3s;
        }
        .chat-input-area button:hover { transform: scale(1.1); box-shadow: 0 0 20px rgba(0, 240, 255, 0.5); }
        /* Style cho Modal chọn sản phẩm */
.modal-overlay {
    position: fixed; top:0; left:0; width:100%; height:100%;
    background: rgba(0,0,0,0.7); backdrop-filter: blur(5px);
    display: none; align-items: center; justify-content: center; z-index: 1000;
}
.product-modal {
    background: #001433; width: 500px; max-height: 80vh;
    border: 1px solid rgba(0, 240, 255, 0.3); border-radius: 20px;
    padding: 20px; display: flex; flex-direction: column;
}
.product-list-scroll { flex: 1; overflow-y: auto; margin-top: 15px; }
.product-item-select {
    display: flex; align-items: center; padding: 10px; gap: 10px;
    border-bottom: 1px solid rgba(255,255,255,0.05); cursor: pointer; transition: 0.2s;
}
.product-item-select:hover { background: rgba(0,240,255,0.1); }
.product-item-select img { width: 50px; height: 50px; border-radius: 8px; object-fit: cover; }

/* Style hiển thị sản phẩm trong khung chat */
.product-card-msg {
    background: rgba(255,255,255,0.1); border-radius: 12px; padding: 8px;
    margin-bottom: 5px; border: 1px solid rgba(255,255,255,0.2);
}
.product-card-msg img { width: 100%; border-radius: 8px; margin-bottom: 5px; }
.product-card-msg .p-name { font-weight: 600; font-size: 13px; color: #00f0ff; }
/* Ẩn thanh cuộn cho Chrome, Safari và Opera */
.product-list-scroll::-webkit-scrollbar {
    display: none;
}

/* Ẩn thanh cuộn cho IE, Edge và Firefox */
.product-list-scroll {
    -ms-overflow-style: none;  /* IE và Edge */
    scrollbar-width: none;  /* Firefox */
}
/* Ẩn thanh cuộn cho Khung Chat */
#chat-window::-webkit-scrollbar {
    display: none;
}
#chat-window {
    -ms-overflow-style: none;
    scrollbar-width: none;
}

/* Ẩn thanh cuộn cho Danh sách khách hàng bên trái */
#customer-list::-webkit-scrollbar {
    display: none;
}
#customer-list {
    -ms-overflow-style: none;
    scrollbar-width: none;
}
    </style>
</head>

<body>
<div class="prism-accent"></div>

<div class="content">
    <div class="page-header">
        <div class="page-title">Hộp thư Hỗ trợ</div>
    </div>

    <div class="chat-container">
        <div class="chat-sidebar">
            <div class="sidebar-search">
                <input type="text" placeholder="Tìm tên khách hàng...">
            </div>
            <div id="customer-list">
                <p style="text-align:center; padding:20px; color:#555;">Đang tải danh sách...</p>
            </div>
        </div>

        <div class="chat-main">
            <div class="chat-header">
                <div style="font-weight: 600;">Hội thoại: <span id="current-user-name" style="color:#00f0ff;">Chưa chọn</span></div>
                <div style="font-size: 12px; color: rgba(255,255,255,0.3);">Real-time Support</div>
            </div>

            <div id="chat-window">
                <div style="text-align:center; margin-top:100px; color:rgba(255,255,255,0.1);">
                    <i class="fas fa-comments" style="font-size: 50px; margin-bottom: 10px;"></i>
                    <p>Chọn khách hàng bên trái để trả lời</p>
                </div>
            </div>

            <div class="chat-input-area">
    <button onclick="openProductModal()" style="background: rgba(255,255,255,0.1); color: #fff; margin-right: 5px;">
        <i class="fas fa-plus"></i>
    </button>
    
    <input type="text" id="admin-reply-input" placeholder="Nhập câu trả lời..." onkeydown="if(event.key==='Enter') sendAdminMessage()">
    <button onclick="sendAdminMessage()"><i class="fas fa-paper-plane"></i></button>
</div>
        </div>
    </div>
</div>


<div id="productModal" class="modal-overlay" onclick="if(event.target===this) closeProductModal()">
    <div class="product-modal">
        <div style="display:flex; justify-content:space-between; align-items:center;">
            <h3 style="color:#00f0ff;">Chọn sản phẩm gửi kèm</h3>
            <i class="fas fa-times" onclick="closeProductModal()" style="cursor:pointer;"></i>
        </div>
        <div class="product-list-scroll" id="modal-product-list">
            </div>
    </div>
</div>


<script>
    // Lấy contextPath từ server để đảm bảo đường dẫn luôn đúng dù file nằm ở đâu
    const contextPath = window.location.origin + '/Vennshop'; 
    let currentCustomerId = null;
   

    // 1. Load danh sách khách hàng từ AdminChatServlet
    function loadSideBar() {
        // Sử dụng contextPath để tránh lỗi 404
        fetch(contextPath + '/AdminChatServlet?action=getList')
            .then(res => {
                if (!res.ok) throw new Error('Network response was not ok');
                return res.json();
            })
            .then(data => {
                const list = document.getElementById("customer-list");
                let html = '';
                
                if (!data || data.length === 0) {
                    list.innerHTML = '<p style="text-align:center; padding:20px; color:rgba(255,255,255,0.2);">Chưa có hội thoại nào</p>';
                    return;
                }

                data.forEach(user => {
                    // Kiểm tra xem user này có đang được chọn không
                    const isActive = (currentCustomerId == user.id) ? 'active' : '';
                    
                    // Xử lý nhãn cho tin nhắn liên hệ mới
                    const lastMsgText = user.lastMsg || "";
let lastMsgLabel = "";

// 1. Kiểm tra nếu là lời nhắn liên hệ mới
if (lastMsgText.includes("[LIÊN HỆ MỚI]")) {
    lastMsgLabel = '<b style="color:#ffca28;"><i class="fas fa-envelope"></i> [LỜI NHẮN MỚI]</b>';
} 
// 2. Kiểm tra nếu là tin nhắn gửi sản phẩm
else if (lastMsgText.includes("[PRODUCT_ID:")) {
    // Tách lấy tên sản phẩm sau dấu ] để hiển thị cho đẹp
    const productName = lastMsgText.split(']').pop().trim();
    lastMsgLabel = `<span style="color:#00f0ff;"><i class="fas fa-box"></i> Sản phẩm: \${productName}</span>`;
} 
// 3. Tin nhắn văn bản bình thường
else {
    lastMsgLabel = lastMsgText;
}

// Sau đó cộng chuỗi vào biến html như cũ
html += `
                        <div class="user-item \${isActive}" onclick="selectCustomer(\${user.id}, '\${user.name}')">
                            <div class="user-avatar">\${user.name ? user.name.charAt(0).toUpperCase() : '?'}</div>
                            <div style="flex:1; overflow:hidden;">
                                <div style="font-weight:600; font-size:14px; color:#fff;">\${user.name}</div>
                                <div style="font-size:11px; color:rgba(255,255,255,0.4); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">
                                    \${lastMsgLabel}
                                </div>
                            </div>
                            \${user.unread > 0 ? '<span style="background:#ff4d4d; width:8px; height:8px; border-radius:50%; box-shadow: 0 0 10px #ff4d4d;"></span>' : ''}
                        </div>`;
                });
                list.innerHTML = html;
            })
            .catch(err => {
                console.error("Lỗi loadSideBar:", err);
                document.getElementById("customer-list").innerHTML = '<p style="text-align:center; color:#ff4d4d; padding:20px;">Lỗi kết nối Server!</p>';
            });
    }

    // 2. Khi chọn một khách hàng để chat
    function selectCustomer(id, name) {
        currentCustomerId = id;
        document.getElementById("current-user-name").innerText = name;
        
        // Hiệu ứng Active giao diện
        document.querySelectorAll('.user-item').forEach(el => el.classList.remove('active'));
        // (Giao diện sẽ được cập nhật lại khi loadSideBar chạy vòng kế tiếp hoặc re-render)
        
        // Đánh dấu đã đọc bằng cách gọi Servlet
        fetch(contextPath + '/AdminChatServlet?action=markRead&khachhang_id=' + id)
            .then(() => loadSideBar()); // Load lại sidebar để mất dấu chấm đỏ ngay lập tức
        
        loadChatDetail();
    }

    // 3. Load chi tiết tin nhắn của khách hàng được chọn
    function loadChatDetail() {
    if (!currentCustomerId) return;
    
    fetch(contextPath + '/GetTinNhanServlet?khachhang_id=' + currentCustomerId)
        .then(res => res.json())
        .then(data => {
            const windowChat = document.getElementById("chat-window");
            let html = '';
            
            data.forEach(msg => {
                const isAdminSend = (msg.nguoi_gui === 'shop');
                let displayContent = msg.noidung;

                // --- LOGIC RENDER CARD SẢN PHẨM ---
               // Tìm đoạn if (msg.noidung.includes("[PRODUCT_ID:")) trong loadChatDetail và thay bằng:

if (msg.noidung.includes("[PRODUCT_ID:")) {
    // Regex chỉ bóc tách: ID, Ảnh, Giá
    const parts = msg.noidung.match(/\[PRODUCT_ID:(\d+)\|(.*?)\|(.*?)\]\s*(.*)/);
    
    if (parts) {
        const productImg = parts[2];
        const productPrice = parseFloat(parts[3]) || 0;
        const productName = parts[4];
        
        displayContent = `
            <div class="product-card-msg" style="width: 200px; padding: 0; overflow: hidden; border-radius: 12px; background: rgba(255,255,255,0.08); border: 1px solid rgba(0, 240, 255, 0.2);">
                <img src="\${contextPath}/images/\${productImg}" style="width: 100%; height: 140px; object-fit: cover;">
                <div style="padding: 10px; text-align: left;">
                    <div style="font-size: 14px; font-weight: 600; color: #fff; margin-bottom: 4px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                        \${productName}
                    </div>
                    <div style="font-size: 13px; color: #00f0ff; font-weight: 700;">
                        \${productPrice > 0 ? new Intl.NumberFormat('vi-VN').format(productPrice) + ' VNĐ' : 'Liên hệ'}
                    </div>
                </div>
            </div>
        `;
    }
}

                html += `
                    <div style="display: flex; justify-content: \${isAdminSend ? 'flex-end' : 'flex-start'}; width: 100%; margin-bottom: 12px;">
                        <div class="msg \${isAdminSend ? 'shop' : 'khach'}" 
                             style="max-width: 75%; padding: 12px 16px; border-radius: 18px; 
                                    \${isAdminSend ? 'border-bottom-right-radius: 4px;' : 'border-bottom-left-radius: 4px;'}">
                            \${displayContent}
                            <span class="msg-time" style="display: block; font-size: 9px; opacity: 0.5; margin-top: 8px; text-align: \${isAdminSend ? 'right' : 'left'};">
                                \${msg.thoigian || ''}
                            </span>
                        </div>
                    </div>`;
            });
            
            windowChat.innerHTML = html;
            windowChat.scrollTop = windowChat.scrollHeight;
        });
}

    // 4. Admin gửi tin nhắn trả lời khách
    function sendAdminMessage() {
        const input = document.getElementById("admin-reply-input");
        const noiDung = input.value.trim();
        
        if (!noiDung || !currentCustomerId) return;

        const params = new URLSearchParams();
        params.append('noidung', noiDung);
        params.append('khachhang_id', currentCustomerId);
        params.append('nguoi_gui', 'shop'); // Định danh là Admin gửi

        fetch(contextPath + '/SendTinNhanServlet', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        })
        .then(res => res.json())
        .then(data => {
            if (data.status === "success") {
                input.value = ""; // Xóa ô nhập sau khi gửi thành công
                loadChatDetail(); // Load lại khung chat
                loadSideBar();   // Cập nhật tin nhắn mới nhất lên sidebar
            } else {
                alert("Lỗi: " + data.message);
            }
        })
        .catch(err => console.error("Lỗi sendAdminMessage:", err));
    }

    // 5. Khởi tạo và Thiết lập thời gian tự động cập nhật (Polling)
    document.addEventListener("DOMContentLoaded", () => {
        loadSideBar();
        
        // Cứ 5 giây làm mới khung chat nếu đang mở
        setInterval(() => {
            if (currentCustomerId) loadChatDetail();
        }, 5000);

        // Cứ 10 giây làm mới danh sách khách hàng bên trái
        setInterval(loadSideBar, 10000);
    });
    
 // Mở Modal và load sản phẩm từ Server
  function openProductModal() {
    const modal = document.getElementById("productModal");
    modal.style.display = "flex";
    
    const listContainer = document.getElementById("modal-product-list");
    
    // Thêm thanh tìm kiếm nhanh trong modal
    listContainer.innerHTML = `
        <div style="padding: 10px; position: sticky; top: 0; background: #001433; z-index: 10;">
            <input type="text" id="search-prod-input" placeholder="Tìm nhanh sản phẩm..." 
                   onkeyup="filterModalProducts()"
                   style="width: 100%; padding: 8px 15px; border-radius: 10px; background: rgba(255,255,255,0.05); border: 1px solid rgba(0,240,255,0.3); color: #fff;">
        </div>
        <div id="actual-list" style="padding-top: 10px;">
            <p style="text-align:center; padding:20px;">Đang tải kho hàng...</p>
        </div>
    `;

    fetch(contextPath + '/GetAllProductsServlet') // Gọi servlet lấy toàn bộ SP
        .then(res => res.json())
        .then(products => {
            const actualList = document.getElementById("actual-list");
            if (!products || products.length === 0) {
                actualList.innerHTML = '<p style="text-align:center; padding:20px;">Kho hàng trống.</p>';
                return;
            }

            let html = '';
            products.forEach(p => {
                html += `
                    <div class="product-item-select modal-prod-item" data-name="\${p.tensp.toLowerCase()}" onclick="sendProductMsg(\${p.id}, '\${p.tensp}', '\${p.hinhanh}', \${p.gia})">
                        <img src="\${contextPath}/images/\${p.hinhanh}" onerror="this.src='https://via.placeholder.com/50'">
                        <div style="flex:1;">
                            <div style="font-size:14px; font-weight:500; color:#fff;">\${p.tensp}</div>
                            <div style="font-size:12px; color:#00f0ff;">\${new Intl.NumberFormat('vi-VN').format(p.gia)} VNĐ</div>
                        </div>
                        <i class="fas fa-paper-plane" style="font-size:12px; color:#00f0ff; opacity:0.7;"></i>
                    </div>`;
            });
            actualList.innerHTML = html;
        });
}

// Hàm lọc sản phẩm ngay trong Modal
function filterModalProducts() {
    const query = document.getElementById("search-prod-input").value.toLowerCase();
    const items = document.querySelectorAll(".modal-prod-item");
    items.forEach(item => {
        const name = item.getAttribute("data-name");
        item.style.display = name.includes(query) ? "flex" : "none";
    });
}
    function closeProductModal() {
        document.getElementById("productModal").style.display = "none";
    }

    // Gửi tin nhắn chứa mã sản phẩm
  function sendProductMsg(id, name, img, price) {
    const finalPrice = price || 0;
    
    // Lưu định dạng gọn nhẹ: [PRODUCT_ID:id|anh|gia] Tên sản phẩm
    const noiDung = `[PRODUCT_ID:\${id}|\${img}|\${finalPrice}] \${name}`; 
    
    const params = new URLSearchParams();
    params.append('noidung', noiDung);
    params.append('khachhang_id', currentCustomerId);
    params.append('nguoi_gui', 'shop');

    fetch(contextPath + '/SendTinNhanServlet', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: params.toString()
    })
    .then(res => res.json())
    .then(data => {
        if(data.status === "success") {
            closeProductModal();
            loadChatDetail(); 
        }
    });
}
</script>
</body>
</html>