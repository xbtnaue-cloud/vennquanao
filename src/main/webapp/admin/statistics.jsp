<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="menu.jsp" %>
<%@ page import="java.sql.*,util.DBConnection" %>

<%
    Connection conn=null;
    PreparedStatement ps=null;
    ResultSet rs=null;

    int[] monthOrders=new int[6];
    int dangXuLy=0, dangGiao=0, daGiao=0, daHuy=0;
    String bestProduct="Chưa có";

    try {
        conn=DBConnection.getConnection();
        
        // Đơn hàng theo tháng
        ps=conn.prepareStatement("SELECT MONTH(ngaydat) thang, COUNT(*) tong FROM donhang GROUP BY MONTH(ngaydat)");
        rs=ps.executeQuery();
        while(rs.next()){
            int thang=rs.getInt("thang");
            if(thang<=6) monthOrders[thang-1]=rs.getInt("tong");
        }

        // Trạng thái đơn (Sửa logic khớp với DB của ní)
        ps=conn.prepareStatement("SELECT trangthai, COUNT(*) tong FROM donhang GROUP BY trangthai");
        rs=ps.executeQuery();
        while(rs.next()){
            String t=rs.getString("trangthai").toLowerCase();
            if(t.contains("xu ly")) dangXuLy=rs.getInt("tong");
            else if(t.contains("dang giao")) dangGiao=rs.getInt("tong");
            else if(t.contains("da giao")) daGiao=rs.getInt("tong");
            else if(t.contains("da huy")) daHuy=rs.getInt("tong");
        }

        // Sản phẩm bán chạy
        ps=conn.prepareStatement("SELECT s.tensp, SUM(ct.soluong) sl FROM chitietdonhang ct JOIN sanpham s ON ct.sanpham_id=s.id GROUP BY s.tensp ORDER BY sl DESC LIMIT 1");
        rs=ps.executeQuery();
        if(rs.next()) bestProduct=rs.getString("tensp");

    } catch(Exception e) { out.println(e); }
%>

<style>
    :root {
        --glass-bg: rgba(255, 255, 255, 0.02);
        --glass-border: rgba(255, 255, 255, 0.1);
        --neon-cyan: #00f0ff;
        --neon-purple: #bd00ff;
    }

    body {
        margin: 0;
        background: #080c12; /* Nền tối sâu cực hạn */
        background-image: radial-gradient(circle at 50% -20%, #1a2a6c, transparent);
        font-family: 'Plus Jakarta Sans', sans-serif;
        color: white;
    }

    .content {
        margin-left: 280px; /* Độ rộng menu của ní */
        padding: 60px 50px;
        min-height: 100vh;
    }

    h2 {
        font-size: 32px;
        font-weight: 200;
        letter-spacing: -1px;
        margin-bottom: 50px;
    }
    h2 b { font-weight: 700; color: var(--neon-cyan); text-shadow: 0 0 20px var(--neon-cyan); }

    /* Grid layout cho Card số liệu */
    .stats-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
        gap: 30px;
        margin-bottom: 50px;
    }

    .glass-card {
        padding: 35px 25px;
        border-radius: 35px;
        background: var(--glass-bg);
        backdrop-filter: blur(40px) saturate(160%);
        -webkit-backdrop-filter: blur(40px) saturate(160%);
        border: 1px solid var(--glass-border);
        box-shadow: 0 25px 50px rgba(0,0,0,0.5), inset 0 0 20px rgba(255,255,255,0.02);
        transition: all 0.5s cubic-bezier(0.23, 1, 0.32, 1);
        position: relative;
        overflow: hidden;
    }

    .glass-card:hover {
        transform: translateY(-10px);
        border-color: var(--neon-cyan);
        background: rgba(255, 255, 255, 0.05);
    }

    .glass-card h3 {
        font-size: 13px;
        color: rgba(255,255,255,0.5);
        text-transform: uppercase;
        letter-spacing: 2px;
        margin-bottom: 15px;
    }

    .glass-card h1 {
        font-size: 36px;
        font-weight: 200;
        margin: 0;
    }

    .glass-card b { font-weight: 700; color: #fff; }

    /* Layout Biểu đồ */
    .charts-row {
        display: grid;
        grid-template-columns: 1.6fr 1fr;
        gap: 35px;
    }

    .chart-glass-box {
        padding: 40px;
        border-radius: 40px;
        background: rgba(0, 0, 0, 0.3);
        backdrop-filter: blur(50px);
        border: 1px solid var(--glass-border);
        box-shadow: 0 30px 60px rgba(0,0,0,0.6);
    }

    .chart-glass-box h4 {
        font-size: 16px;
        font-weight: 500;
        margin-bottom: 30px;
        color: var(--neon-cyan);
        text-transform: uppercase;
    }

    canvas { max-width: 100% !important; }

    @media(max-width: 1200px) {
        .charts-row { grid-template-columns: 1fr; }
        .content { margin-left: 0; }
    }
</style>

<div class="content">
    <h2>Phân tích <b>Hệ thống</b></h2>

    <div class="stats-grid">
        <div class="glass-card">
            <h3>Best Seller</h3>
            <h1 style="font-size: 20px; font-weight: 700; color: var(--neon-cyan);">
                <i class="fas fa-crown"></i> <%=bestProduct%>
            </h1>
        </div>
        
        <div class="glass-card">
            <h3>Tháng 03</h3>
            <h1><b><%=monthOrders[2]%></b> <small style="font-size: 14px; opacity: 0.5;">Đơn</small></h1>
        </div>

        <div class="glass-card">
            <h3>Xử lý</h3>
            <h1><b><%=dangXuLy%></b> <small style="font-size: 14px; opacity: 0.5;">Đang đợi</small></h1>
        </div>

        <div class="glass-card" style="border-color: #fdbb2d;">
            <h3>Hoàn thành</h3>
            <h1 style="color: #fdbb2d;"><b><%=daGiao%></b> <small style="font-size: 14px; opacity: 0.7;">Đơn</small></h1>
        </div>
    </div>

    <div class="charts-row">
        <div class="chart-glass-box">
            <h4>Xu hướng đơn hàng 6 tháng</h4>
            <canvas id="orderChart"></canvas>
        </div>

        <div class="chart-glass-box">
            <h4>Tỷ lệ trạng thái</h4>
            <canvas id="statusChart"></canvas>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
    // Nhận dữ liệu
    const monthData = [<%=monthOrders[0]%>, <%=monthOrders[1]%>, <%=monthOrders[2]%>, <%=monthOrders[3]%>, <%=monthOrders[4]%>, <%=monthOrders[5]%>];
    const statusData = [<%=dangXuLy%>, <%=dangGiao%>, <%=daGiao%>, <%=daHuy%>];

    // Chart 1: Xu hướng (Line)
    const ctx1 = document.getElementById("orderChart").getContext('2d');
    const grad1 = ctx1.createLinearGradient(0, 0, 0, 300);
    grad1.addColorStop(0, 'rgba(0, 240, 255, 0.2)');
    grad1.addColorStop(1, 'transparent');

    new Chart(ctx1, {
        type: "line",
        data: {
            labels: ["T1", "T2", "T3", "T4", "T5", "T6"],
            datasets: [{
                data: monthData,
                borderColor: "#00f0ff",
                borderWidth: 3,
                tension: 0.5,
                fill: true,
                backgroundColor: grad1,
                pointRadius: 5,
                pointBackgroundColor: "#00f0ff"
            }]
        },
        options: {
            responsive: true,
            plugins: { legend: { display: false } },
            scales: {
                x: { grid: { display: false }, ticks: { color: "rgba(255,255,255,0.3)" } },
                y: { grid: { color: "rgba(255,255,255,0.05)" }, ticks: { color: "rgba(255,255,255,0.3)" } }
            }
        }
    });

    // Chart 2: Trạng thái (Doughnut - Sang hơn Pie)
    new Chart(document.getElementById("statusChart"), {
        type: "doughnut",
        data: {
            labels: ["Xử lý", "Giao", "Xong", "Hủy"],
            datasets: [{
                data: statusData,
                backgroundColor: ["#FFC107", "#2196F3", "#00f0ff", "#F44336"],
                borderWidth: 0,
                hoverOffset: 20
            }]
        },
        options: {
            cutout: '70%',
            responsive: true,
            plugins: {
                legend: { position: 'bottom', labels: { color: '#fff', padding: 20, font: { size: 11 } } }
            }
        }
    });
</script>