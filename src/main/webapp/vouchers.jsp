<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*, util.DBConnection" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Kho Voucher - VENNSHOP</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #00f0ff;
            --bg-dark: #030a0c;
            --liquid-glass: rgba(255, 255, 255, 0.05);
            --liquid-border: rgba(0, 240, 255, 0.2);
            --hot: #ff3b30;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            background: var(--bg-dark); font-family: 'Segoe UI', sans-serif; color: white;
            min-height: 100vh; display: flex; align-items: center; justify-content: center;
            background-image: radial-gradient(circle at 20% 30%, rgba(0, 240, 255, 0.07), transparent 40%);
            overflow: hidden;
        }

        .outer-frame {
            width: 95%; max-width: 1000px; height: 85vh;
            background: rgba(255, 255, 255, 0.02); backdrop-filter: blur(30px);
            border: 1px solid rgba(255, 255, 255, 0.05); border-radius: 40px;
            position: relative; display: flex; flex-direction: column; padding: 30px;
        }

        .btn-exit {
            position: absolute; top: 25px; left: 25px; width: 40px; height: 40px;
            background: var(--liquid-glass); border: 1px solid var(--liquid-border);
            border-radius: 12px; display: flex; align-items: center; justify-content: center;
            color: var(--primary); text-decoration: none; transition: 0.3s; z-index: 10;
        }
        .btn-exit:hover { background: var(--primary); color: #000; box-shadow: 0 0 15px var(--primary); }

        .header { text-align: center; margin-bottom: 20px; }
        .header h1 { font-size: 28px; letter-spacing: 4px; text-transform: uppercase; color: #fff; text-shadow: 0 0 10px rgba(255,255,255,0.3); }

        .filter-bar {
            display: flex; justify-content: center; gap: 15px; margin-bottom: 30px;
        }
        .filter-btn {
            background: rgba(255,255,255,0.03); border: 1px solid var(--liquid-border);
            padding: 8px 20px; border-radius: 100px; color: rgba(255,255,255,0.6);
            cursor: pointer; font-size: 11px; font-weight: 700; text-transform: uppercase;
            transition: 0.3s; letter-spacing: 1px;
        }
        .filter-btn.active, .filter-btn:hover {
            background: var(--primary); color: #000; border-color: var(--primary);
            box-shadow: 0 0 20px rgba(0, 240, 255, 0.4);
        }

        .voucher-scroll { flex: 1; overflow-y: auto; padding-right: 10px; }
        .voucher-scroll::-webkit-scrollbar { width: 3px; }
        .voucher-scroll::-webkit-scrollbar-thumb { background: var(--liquid-border); }

        .voucher-grid {
            display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 20px;
            /* FIX LỖI BỊ CHE: Thêm padding để bóng đổ loang ra được */
            padding: 10px;
        }

        /* STYLE VOUCHER - FIX LỖI HOVER BỊ CHE */
        .voucher-card {
            background: linear-gradient(135deg, rgba(255,255,255,0.05), rgba(255,255,255,0.01));
            border: 1px solid rgba(255,255,255,0.1); 
            border-radius: 20px;
            display: flex; 
            position: relative; 
            height: 130px; 
            transition: all 0.4s cubic-bezier(0.165, 0.84, 0.44, 1);
            /* BỎ overflow: hidden; */
            cursor: pointer;
        }

        /* HIỆU ỨNG HOVER RỰC RỠ KHÔNG BỊ CHE */
        .voucher-card:hover { 
            border-color: var(--primary); 
            background: rgba(0, 240, 255, 0.05);
            transform: translateY(-5px) scale(1.02);
            /* Bóng đổ lan tỏa */
            box-shadow: 0 10px 40px rgba(0, 240, 255, 0.3),
                        inset 0 0 15px rgba(0, 240, 255, 0.1);
        }

        .badge {
            position: absolute; top: -8px; right: -8px; font-size: 8px; font-weight: 900;
            padding: 4px 10px; border-radius: 6px; text-transform: uppercase; z-index: 5;
            box-shadow: 0 5px 15px rgba(0,0,0,0.3);
        }
        .badge-hot { background: var(--hot); color: #fff; border: 1px solid rgba(255,255,255,0.2); }

        .voucher-left {
            width: 30%; background: rgba(0, 240, 255, 0.03);
            display: flex; flex-direction: column; justify-content: center; align-items: center;
            border-right: 2px dashed rgba(255,255,255,0.1);
            /* Phải bo góc cho phần nền này khớp */
            border-top-left-radius: 19px; border-bottom-left-radius: 19px;
        }
        .voucher-left h2 { font-size: 24px; color: var(--primary); font-weight: 900; text-shadow: 0 0 10px rgba(0,240,255,0.4); }
        .voucher-left span { font-size: 9px; opacity: 0.5; font-weight: 700; }

        .voucher-right { width: 70%; padding: 15px 20px; display: flex; flex-direction: column; justify-content: center; gap: 8px; }
        .code-text { font-size: 16px; font-weight: 800; letter-spacing: 1px; color: #fff; }
        .expiry-text { font-size: 9px; opacity: 0.4; font-weight: 500; }

        .btn-copy {
            width: fit-content; padding: 7px 18px; background: transparent;
            color: var(--primary); border: 1px solid var(--liquid-border);
            border-radius: 8px; font-weight: 800; font-size: 9px; cursor: pointer; transition: 0.2s;
            text-transform: uppercase; letter-spacing: 1px;
        }
        .btn-copy:hover { 
            background: var(--primary); color: #000; 
            box-shadow: 0 0 15px var(--primary);
        }

        /* KHUYẾT RĂNG CƯA LĂNG KÍNH */
        .voucher-card::before, .voucher-card::after {
            content: ''; position: absolute; width: 14px; height: 14px;
            /* Màu này phải khớp với màu nền blur */
            background: #040e11; 
            border-radius: 50%; left: 30%; margin-left: -7px;
            z-index: 2;
            box-shadow: inset 0 0 5px rgba(0,0,0,0.5);
        }
        .voucher-card::before { top: -7px; }
        .voucher-card::after { bottom: -7px; }

        #toast {
            position: fixed; top: 30px; left: 50%; transform: translateX(-50%);
            background: var(--primary); color: #000; padding: 10px 20px;
            border-radius: 10px; font-weight: 800; font-size: 11px; display: none; z-index: 1000;
            box-shadow: 0 10px 30px rgba(0, 240, 255, 0.4);
        }
    </style>
</head>
<body>

    <div id="toast">MÃ ĐÃ ĐƯỢC SAO CHÉP!</div>

    <div class="outer-frame">
        <a href="index.jsp" class="btn-exit"><i class="fas fa-chevron-left"></i></a>

        <div class="header">
            <h1>KHO VOUCHER</h1>
        </div>

        <div class="filter-bar">
            <button class="filter-btn active" onclick="filterVoucher('all', this)">Tất cả</button>
            <button class="filter-btn" onclick="filterVoucher('hot', this)">Ưu đãi HOT</button>
            <button class="filter-btn" onclick="filterVoucher('new', this)">Mới nhất</button>
            <button class="filter-btn" onclick="filterVoucher('expiring', this)">Sắp hết hạn</button>
        </div>

        <div class="voucher-scroll">
            <div class="voucher-grid" id="main-grid">
                <%
                    try (Connection conn = DBConnection.getConnection()) {
                        String sql = "SELECT *, DATEDIFF(ngay_het_han, NOW()) as days_left FROM magiamgia " +
                                     "WHERE ngay_het_han > NOW() AND trang_thai = 1 ORDER BY id DESC";
                        Statement st = conn.createStatement();
                        ResultSet rs = st.executeQuery(sql);
                        int count = 0;
                        while(rs.next()){
                            count++;
                            String code = rs.getString("ma_code");
                            double rawPct = rs.getDouble("phan_tram_giam");
                            int discount = (int)(rawPct * 100);
                            int daysLeft = rs.getInt("days_left");
                            int id = rs.getInt("id");

                            String type = "all";
                            if(discount >= 20) type += " hot";
                            if(daysLeft <= 4) type += " expiring";
                            
                            // Giả sử 2 cái đầu tiên là mới
                            if(count <= 2) type += " new";
                %>
                <div class="voucher-card <%= type %>" data-id="<%= id %>">
                    <% if(discount >= 20) { %> <div class="badge badge-hot">HOT</div> <% } %>
                    
                    <div class="voucher-left">
                        <h2><%= discount %>%</h2>
                        <span>OFF</span>
                    </div>
                    <div class="voucher-right">
                        <div>
                            <div class="code-text"><%= code %></div>
                            <div class="expiry-text">Còn <%= daysLeft %> ngày nữa hết hạn</div>
                        </div>
                        <button class="btn-copy" onclick="copyToClipboard('<%= code %>')">COPY CODE</button>
                    </div>
                </div>
                <% } } catch(Exception e) { e.printStackTrace(); } %>
            </div>
        </div>
    </div>

    <script>
        function filterVoucher(category, btn) {
            document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');

            const cards = document.querySelectorAll('.voucher-card');
            cards.forEach(card => {
                if (category === 'all') {
                    card.style.display = 'flex';
                } else {
                    card.style.display = card.classList.contains(category) ? 'flex' : 'none';
                }
            });
        }

        function copyToClipboard(text) {
            navigator.clipboard.writeText(text).then(() => {
                const toast = document.getElementById('toast');
                toast.style.display = 'block';
                setTimeout(() => { toast.style.display = 'none'; }, 2000);
            });
        }
    </script>
</body>
</html>