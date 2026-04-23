<%@ page contentType="text/html;charset=UTF-8" %>
<jsp:include page="header.jsp"/>

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link rel="stylesheet" href="css/style.css">

<style>
html, body{
    overflow-y: scroll; 
    scrollbar-width: none;
}

html::-webkit-scrollbar{
    width: 0px;
}
/* NỀN TRANG ĐỒNG BỘ */
body {
    background: #061f25;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    color: white;
    margin: 0;
    padding-bottom: 120px; /* Đệm dưới để không dính Footer fixed */
}

.contact-page {
    width: 1200px;
    max-width: 95%;
    margin: 0 auto;
    padding-top: 40px;
}

/* BANNER LIQUID GLASS */
.contact-banner {
    padding: 60px;
    text-align: center;
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px);
    -webkit-backdrop-filter: blur(25px);
    border-radius: 35px;
    border: 1px solid rgba(255, 255, 255, 0.15);
    border-top: 1px solid rgba(255, 255, 255, 0.3);
    border-left: 1px solid rgba(255, 255, 255, 0.3);
    box-shadow: 0 15px 35px rgba(0,0,0,0.2);
    margin-bottom: 50px;
    transition: 0.4s ease;
}

.contact-banner:hover {
    transform: translateY(-5px);
    border-color: rgba(255, 255, 255, 0.3);
    box-shadow: 0 20px 40px rgba(0, 240, 255, 0.1);
}

.contact-banner h1 {
    font-size: 46px;
    margin: 0 0 15px 0;
    text-shadow: 0 0 15px rgba(255,255,255,0.4);
    letter-spacing: 2px;
}

.contact-banner p {
    font-size: 18px;
    color: #00f0ff;
    margin: 0;
}

/* LAYOUT CHIA 2 CỘT */
.contact-container {
    display: grid;
    grid-template-columns: 1fr 1.2fr;
    gap: 40px;
    margin-bottom: 50px;
}

/* KHỐI KÍNH CHUNG (Cho Info, Form và Map) */
.glass-panel {
    padding: 40px;
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(25px);
    -webkit-backdrop-filter: blur(25px);
    border-radius: 30px;
    border: 1px solid rgba(255, 255, 255, 0.15);
    border-top: 1px solid rgba(255, 255, 255, 0.3);
    border-left: 1px solid rgba(255, 255, 255, 0.3);
    box-shadow: 0 15px 35px rgba(0,0,0,0.2);
    transition: 0.4s ease;
}

.glass-panel:hover {
    transform: translateY(-8px);
    border-color: rgba(255, 255, 255, 0.4);
    box-shadow: 0 20px 40px rgba(0,0,0,0.4), inset 0 0 20px rgba(255, 255, 255, 0.05);
}

.glass-panel h2 {
    font-size: 28px;
    margin: 0 0 30px 0;
    text-shadow: 0 2px 10px rgba(0,0,0,0.5);
    border-bottom: 1px solid rgba(255,255,255,0.1);
    padding-bottom: 15px;
}

/* THÔNG TIN CỬA HÀNG */
.info-item {
    display: flex;
    align-items: flex-start;
    gap: 20px;
    margin-bottom: 25px;
    font-size: 16px;
    color: rgba(255,255,255,0.8);
    transition: 0.3s;
}

.info-item:hover {
    color: #fff;
    transform: translateX(5px);
}

.info-icon {
    width: 45px;
    height: 45px;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.2);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 20px;
    color: #00f0ff;
    flex-shrink: 0;
    box-shadow: inset 0 0 10px rgba(0, 240, 255, 0.1);
}

.info-item:hover .info-icon {
    background: rgba(0, 240, 255, 0.1);
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.3);
}

.info-text h4 {
    margin: 0 0 5px 0;
    color: #fff;
    font-size: 18px;
}

.info-text p {
    margin: 0;
    line-height: 1.5;
}

/* FORM LIÊN HỆ */
.input-group {
    margin-bottom: 20px;
}

.glass-input {
    width: 100%;
    padding: 16px 20px;
    border-radius: 18px;
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.15);
    color: white;
    font-size: 15px;
    outline: none;
    transition: all 0.3s ease;
    font-family: inherit;
}

.glass-input::placeholder {
    color: rgba(255, 255, 255, 0.4);
}

.glass-input:focus {
    background: rgba(255, 255, 255, 0.1);
    border-color: #00f0ff;
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.2);
    transform: translateY(-2px);
}

textarea.glass-input {
    resize: vertical;
    min-height: 120px;
}

/* NÚT GỬI */
.btn-submit {
    width: 100%;
    padding: 16px;
    border-radius: 18px;
    background: rgba(255, 255, 255, 0.08);
    border: 1px solid rgba(255, 255, 255, 0.2);
    color: white;
    font-size: 16px;
    font-weight: bold;
    cursor: pointer;
    transition: all 0.3s ease;
    display: flex;
    justify-content: center;
    align-items: center; gap: 10px;
}

.btn-submit:hover {
    background: rgba(0, 240, 255, 0.1);
    border-color: #00f0ff;
    color: #00f0ff;
    box-shadow: 0 10px 25px rgba(0, 240, 255, 0.2);
    transform: translateY(-3px);
}

/* BẢN ĐỒ */
.map-container {
    padding: 30px;
}

.map-container h2 {
    margin-bottom: 25px;
}

.map-wrapper {
    border-radius: 20px;
    overflow: hidden;
    border: 1px solid rgba(255, 255, 255, 0.2);
    box-shadow: 0 10px 30px rgba(0,0,0,0.3);
    transition: 0.3s;
}

.map-wrapper:hover {
    border-color: #00f0ff;
    box-shadow: 0 0 20px rgba(0, 240, 255, 0.2);
}

.map-wrapper iframe {
    width: 100%;
    height: 400px;
    border: none;
    display: block;
}

/* RESPONSIVE CHO ĐIỆN THOẠI */
@media (max-width: 900px) {
    .contact-container {
        grid-template-columns: 1fr;
    }
}
/* CÂU HỎI THƯỜNG GẶP (FAQ) */
.faq-container {
    padding: 40px;
}

.faq-list {
    display: flex;
    flex-direction: column;
    gap: 15px;
}

.faq-item {
    background: rgba(255, 255, 255, 0.03);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 18px;
    overflow: hidden;
    transition: all 0.4s ease;
}

/* Khi nhấp vào FAQ sẽ phát sáng viền */
.faq-item.active {
    background: rgba(255, 255, 255, 0.08);
    border-color: #00f0ff;
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.1);
}

.faq-question {
    padding: 20px 25px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    cursor: pointer;
    font-size: 16px;
    font-weight: 600;
    color: rgba(255, 255, 255, 0.9);
    transition: 0.3s;
}

.faq-question:hover {
    color: #00f0ff;
}

.faq-question i {
    transition: transform 0.4s ease;
    color: #00f0ff;
}

/* Xoay mũi tên khi mở */
.faq-item.active .faq-question i {
    transform: rotate(180deg);
}

.faq-answer {
    max-height: 0;
    overflow: hidden;
    transition: max-height 0.4s ease, padding 0.4s ease;
    padding: 0 25px;
}

.faq-item.active .faq-answer {
    max-height: 200px; /* Xổ xuống mượt mà */
    padding: 0 25px 25px 25px;
}

.faq-answer p {
    margin: 0;
    color: rgba(255, 255, 255, 0.7);
    line-height: 1.6;
    font-size: 15px;
    border-top: 1px solid rgba(255, 255, 255, 0.1);
    padding-top: 15px;
}

/* --- THÊM CSS THÔNG BÁO NEON Ở ĐÂY --- */
#neonToast {
    position: fixed; top: -100px; left: 50%; transform: translateX(-50%);
    z-index: 10000; padding: 20px 40px; border-radius: 20px;
    background: rgba(255, 255, 255, 0.05); backdrop-filter: blur(20px);
    border: 1px solid #00f0ff; color: #fff; display: flex; align-items: center; gap: 15px;
    box-shadow: 0 0 20px rgba(0, 240, 255, 0.4), inset 0 0 10px rgba(0, 240, 255, 0.2);
    transition: top 0.5s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}
#neonToast.active { top: 40px; }
#neonToast i { font-size: 24px; color: #00f0ff; text-shadow: 0 0 10px #00f0ff; }
</style>

<body>

<div id="neonToast">
    <i class="fas fa-check-circle"></i>
    <div style="font-weight: 600; letter-spacing: 0.5px;" id="toastMsg">Gửi thành công rồi má ơi!</div>
</div>

<div class="contact-page">

    <div class="contact-banner">
        <h1>LIÊN HỆ VỚI CHÚNG TÔI</h1>
        <p>VennShop luôn sẵn sàng lắng nghe và hỗ trợ bạn</p>
    </div>

    <div class="contact-container">
        
        <div class="glass-panel contact-info">
            <h2>Thông tin cửa hàng</h2>
            
            <div class="info-item">
                <div class="info-icon"><i class="fas fa-map-marker-alt"></i></div>
                <div class="info-text">
                    <h4>Địa chỉ</h4>
                    <p>Nghệ An, Việt Nam</p>
                </div>
            </div>

            <div class="info-item">
                <div class="info-icon"><i class="fas fa-phone-alt"></i></div>
                <div class="info-text">
                    <h4>Điện thoại</h4>
                    <p>0123 456 789</p>
                </div>
            </div>

            <div class="info-item">
                <div class="info-icon"><i class="fas fa-envelope"></i></div>
                <div class="info-text">
                    <h4>Email</h4>
                    <p>shop@gmail.com</p>
                </div>
            </div>

            <div class="info-item">
                <div class="info-icon"><i class="fas fa-clock"></i></div>
                <div class="info-text">
                    <h4>Giờ mở cửa</h4>
                    <p>8:00 - 22:00 mỗi ngày</p>
                </div>
            </div>
        </div>

        <div class="glass-panel contact-form">
    <h2>Gửi tin nhắn cho VennShop</h2>
    <form id="formLienHe"> 
        <div class="input-group">
            <input type="text" name="name" id="name" class="glass-input" placeholder="Tên của bạn" 
                   value="<%= (session.getAttribute("customerName") != null) ? session.getAttribute("customerName") : "" %>" required>
        </div>
        
        <div class="input-group">
            <input type="email" name="email" id="email" class="glass-input" placeholder="Địa chỉ Email" required>
        </div>
        
        <div class="input-group">
            <textarea name="message" id="message" class="glass-input" rows="5" placeholder="Ní cần hỗ trợ gì nhắn Shop tại đây nhé..." required></textarea>
        </div>
        
        <button type="button" onclick="guiLienHe()" class="btn-submit">
            <i class="fas fa-paper-plane"></i> Gửi Liên Hệ
        </button>
    </form>
</div>

    </div>

    <div class="glass-panel faq-container">
        <h2>Câu hỏi thường gặp (FAQ)</h2>
        <div class="faq-list">
            
            <div class="faq-item">
                <div class="faq-question">
                    <span>Bao lâu thì tôi nhận được hàng?</span>
                    <i class="fas fa-chevron-down"></i>
                </div>
                <div class="faq-answer">
                    <p>Thời gian giao hàng dự kiến từ 2-4 ngày làm việc đối với khu vực nội thành, và 3-5 ngày đối với các tỉnh thành khác. Bạn sẽ nhận được mã vận đơn ngay sau khi đơn hàng được gửi đi để tiện theo dõi.</p>
                </div>
            </div>

            <div class="faq-item">
                <div class="faq-question">
                    <span>Shop có chính sách đổi trả không?</span>
                    <i class="fas fa-chevron-down"></i>
                </div>
                <div class="faq-answer">
                    <p>VennShop hỗ trợ đổi trả trong vòng 7 ngày kể từ khi nhận hàng nếu sản phẩm có lỗi từ nhà sản xuất hoặc bạn mặc không vừa size. Vui lòng giữ nguyên tem mác và sản phẩm chưa qua sử dụng nhé.</p>
                </div>
            </div>

            <div class="faq-item">
                <div class="faq-question">
                    <span>Làm sao để chọn đúng size áo/quần?</span>
                    <i class="fas fa-chevron-down"></i>
                </div>
                <div class="faq-answer">
                    <p>Bạn có thể tham khảo Bảng Size chuẩn được đính kèm ở mỗi trang chi tiết sản phẩm. Nếu vẫn phân vân, đừng ngần ngại điền form Liên hệ ở trên để nhân viên VennShop tư vấn form chuẩn nhất cho bạn!</p>
                </div>
            </div>

        </div>
    </div>

</div>

<jsp:include page="footer.jsp"/>

<script>
    // 1. Xử lý đóng/mở FAQ
    document.querySelectorAll('.faq-question').forEach(question => {
        question.addEventListener('click', () => {
            const item = question.parentElement;
            item.classList.toggle('active');
        });
    });

    // 2. Hiện thông báo NEON rực rỡ
    <% if(request.getAttribute("successMsg") != null) { %>
        const toast = document.getElementById('neonToast');
        document.getElementById('toastMsg').innerText = '<%= request.getAttribute("successMsg") %>';
        toast.classList.add('active');
        setTimeout(() => { toast.classList.remove('active'); }, 4000);
    <% } %>
    
 // 2. LOGIC GỬI LIÊN HỆ VÀO HỆ THỐNG CHAT
    function guiLienHe() {
        const name = document.getElementById("name").value.trim();
        const email = document.getElementById("email").value.trim();
        const message = document.getElementById("message").value.trim();
        const toast = document.getElementById('neonToast');
        const toastMsg = document.getElementById('toastMsg');

        // Kiểm tra đăng nhập (Vì hệ thống chat dựa trên customerID)
        const IS_LOGGED = <%= (session.getAttribute("customerID") != null) ? "true" : "false" %>;
        
        if (!IS_LOGGED) {
            toastMsg.innerText = "Ní ơi, đăng nhập mới nhắn tin được nha!";
            toast.style.borderColor = "#ff4d4d"; // Đổi sang màu đỏ cảnh báo
            toast.classList.add('active');
            setTimeout(() => { toast.classList.remove('active'); }, 3000);
            return;
        }

        if (!name || !email || !message) {
            alert("Ní điền đủ thông tin giúp Shop nhé!");
            return;
        }

        // Hợp nhất nội dung tin nhắn để Admin biết khách nhắn từ trang Liên Hệ
        const fullContent = "[LIÊN HỆ MỚI] - Email: " + email + " \n Nội dung: " + message;

        const params = new URLSearchParams();
        params.append('noidung', fullContent);

        fetch('${pageContext.request.contextPath}/SendTinNhanServlet', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        })
        .then(res => res.json())
        .then(data => {
            if (data.status === "success") {
                // Hiện thông báo Neon rực rỡ
                toastMsg.innerText = "Đã gửi! Shop sẽ rep ní trong mục Thông báo nhé.";
                toast.style.borderColor = "#00f0ff";
                toast.classList.add('active');
                
                // Xóa trống ô nội dung
                document.getElementById("message").value = "";
                
                setTimeout(() => { toast.classList.remove('active'); }, 4000);
            } else {
                alert("Lỗi gửi tin: " + data.message);
            }
        })
        .catch(err => {
            console.error("Lỗi kết nối:", err);
            alert("Không thể kết nối máy chủ ní ơi!");
        });
    }
</script>

</body>
</html>