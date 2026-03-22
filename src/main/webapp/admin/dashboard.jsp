<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="menu.jsp" %>
<%@ page import="java.sql.*,util.DBConnection" %>

<%
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    int tongSanPham = 0;
    int tongDonHang = 0;
    int tongKhachHang = 0;
    long doanhThu = 0; // Dùng long cho chắc ăn nếu doanh thu lớn

    int[] doanhThuThang = new int[6];
    int[] donHangThang = new int[6];

    try {
        conn = DBConnection.getConnection();

        // 1. Tổng sản phẩm
        ps = conn.prepareStatement("SELECT COUNT(*) FROM sanpham");
        rs = ps.executeQuery();
        if(rs.next()) tongSanPham = rs.getInt(1);

        // 2. Tổng đơn hàng
        ps = conn.prepareStatement("SELECT COUNT(*) FROM donhang");
        rs = ps.executeQuery();
        if(rs.next()) tongDonHang = rs.getInt(1);

        // 3. Tổng khách hàng (ĐÃ FIX: Đổi từ khachhang sang taikhoan_khach)
        ps = conn.prepareStatement("SELECT COUNT(*) FROM taikhoan_khach");
        rs = ps.executeQuery();
        if(rs.next()) tongKhachHang = rs.getInt(1);

        // 4. Tổng doanh thu
        ps = conn.prepareStatement("SELECT IFNULL(SUM(tongtien),0) FROM donhang");
        rs = ps.executeQuery();
        if(rs.next()) doanhThu = rs.getLong(1);

        // 5. Thống kê theo tháng (Lấy 6 tháng gần nhất)
        String sqlStats = "SELECT MONTH(ngaydat) as thang, SUM(tongtien) as doanhthu, COUNT(*) as sldon " +
                         "FROM donhang WHERE ngaydat >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) " +
                         "GROUP BY MONTH(ngaydat) ORDER BY MONTH(ngaydat)";
        ps = conn.prepareStatement(sqlStats);
        rs = ps.executeQuery();
        while(rs.next()){
            int m = rs.getInt("thang");
            if(m >= 1 && m <= 6) { // Tạm thời map vào mảng 6 tháng đầu năm theo code cũ của ní
                doanhThuThang[m-1] = rs.getInt("doanhthu");
                donHangThang[m-1] = rs.getInt("sldon");
            }
        }
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        if(rs != null) rs.close();
        if(ps != null) ps.close();
        if(conn != null) conn.close();
    }
%>

<style>
    :root {
        --glass-bg: rgba(255, 255, 255, 0.05);
        --glass-border: rgba(255, 255, 255, 0.2);
        --neon-cyan: #00f0ff;
        --neon-purple: #bd00ff;
    }

    body {
        background: radial-gradient(circle at top right, #1a2a6c, #b21f1f, #fdbb2d); /* Màu nền sâu hơn */
        background-attachment: fixed;
        font-family: 'Inter', sans-serif;
        color: white;
        margin: 0;
    }

    .content {
        margin-left: 280px; /* Khớp với menu.jsp của ní */
        padding: 40px;
        min-height: 100vh;
    }

    h2 {
        font-size: 28px;
        font-weight: 700;
        text-shadow: 0 0 15px rgba(0, 240, 255, 0.5);
        margin-bottom: 40px;
        letter-spacing: 1px;
    }

    /* Grid layout */
    .dashboard-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
        gap: 30px;
    }

    /* Card Style - Liquid Glass */
    .card {
        padding: 30px;
        border-radius: 30px;
        background: var(--glass-bg);
        backdrop-filter: blur(20px);
        -webkit-backdrop-filter: blur(20px);
        border: 1px solid var(--glass-border);
        box-shadow: 0 15px 35px rgba(0,0,0,0.3), inset 0 0 15px rgba(255,255,255,0.05);
        transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        overflow: hidden;
    }

    .card:hover {
        transform: translateY(-10px);
        border-color: var(--neon-cyan);
        box-shadow: 0 20px 40px rgba(0, 240, 255, 0.2);
    }

    .card i {
        font-size: 40px;
        color: var(--neon-cyan);
        margin-bottom: 15px;
        display: block;
        opacity: 0.8;
    }

    .card p {
        font-size: 14px;
        color: rgba(255,255,255,0.6);
        margin: 0;
        text-transform: uppercase;
        letter-spacing: 1px;
    }

    .card h3 {
        font-size: 36px;
        margin: 10px 0 0 0;
        font-weight: 800;
        background: linear-gradient(to right, #fff, var(--neon-cyan));
        -webkit-background-clip: text;
        -webkit-text-fill-color: transparent;
    }

    /* Chart Box */
    .chart-container {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 30px;
        margin-top: 50px;
    }

    .chart-box {
        padding: 30px;
        border-radius: 32px;
        background: rgba(0, 0, 0, 0.2);
        backdrop-filter: blur(30px);
        border: 1px solid var(--glass-border);
        box-shadow: 0 25px 50px rgba(0,0,0,0.4);
    }

    .chart-box h3 {
        margin-bottom: 25px;
        font-size: 18px;
        color: var(--neon-cyan);
        text-transform: uppercase;
    }

    @media(max-width: 1100px) {
        .chart-container { grid-template-columns: 1fr; }
        .content { margin-left: 0; padding: 20px; }
    }
</style>

<div class="content">
    <h2><i class="fas fa-chart-line"></i> TỔNG QUAN HỆ THỐNG</h2>

    <div class="dashboard-grid">
        <div class="card">
            <i class="fas fa-boxes"></i>
            <p>Tổng sản phẩm</p>
            <h3><%=tongSanPham%></h3>
        </div>

        <div class="card">
            <i class="fas fa-shopping-cart"></i>
            <p>Đơn hàng</p>
            <h3><%=tongDonHang%></h3>
        </div>

        <div class="card">
            <i class="fas fa-users"></i>
            <p>Khách hàng</p>
            <h3><%=tongKhachHang%></h3>
        </div>

        <div class="card">
            <i class="fas fa-wallet"></i>
            <p>Doanh thu</p>
            <h3><%=String.format("%,d", doanhThu)%> đ</h3>
        </div>
    </div>

    <div class="chart-container">
        <div class="chart-box">
            <h3>Doanh thu 6 tháng đầu năm</h3>
            <canvas id="revenueChart"></canvas>
        </div>

        <div class="chart-box">
            <h3>Số lượng đơn hàng</h3>
            <canvas id="orderChart"></canvas>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
    // Nhận dữ liệu từ Java
    const dataRevenue = [<%=doanhThuThang[0]%>, <%=doanhThuThang[1]%>, <%=doanhThuThang[2]%>, <%=doanhThuThang[3]%>, <%=doanhThuThang[4]%>, <%=doanhThuThang[5]%>];
    const dataOrders = [<%=donHangThang[0]%>, <%=donHangThang[1]%>, <%=donHangThang[2]%>, <%=donHangThang[3]%>, <%=donHangThang[4]%>, <%=donHangThang[5]%>];
    const labels = ['Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6'];

    // Cấu hình chung cho Chart
    const chartOptions = {
        responsive: true,
        plugins: {
            legend: { labels: { color: 'rgba(255,255,255,0.7)', font: { family: 'Inter' } } }
        },
        scales: {
            x: { grid: { display: false }, ticks: { color: 'rgba(255,255,255,0.5)' } },
            y: { grid: { color: 'rgba(255,255,255,0.1)' }, ticks: { color: 'rgba(255,255,255,0.5)' } }
        }
    };

    // Chart Doanh Thu
    new Chart(document.getElementById('revenueChart'), {
        type: 'line',
        data: {
            labels: labels,
            datasets: [{
                label: 'Doanh thu (VNĐ)',
                data: dataRevenue,
                borderColor: '#00f0ff',
                backgroundColor: 'rgba(0, 240, 255, 0.1)',
                borderWidth: 3,
                tension: 0.4,
                fill: true,
                pointBackgroundColor: '#00f0ff',
                pointRadius: 5
            }]
        },
        options: chartOptions
    });

    // Chart Đơn Hàng
    new Chart(document.getElementById('orderChart'), {
        type: 'bar',
        data: {
            labels: labels,
            datasets: [{
                label: 'Số đơn hàng',
                data: dataOrders,
                backgroundColor: 'rgba(189, 0, 255, 0.6)',
                borderRadius: 10,
                hoverBackgroundColor: '#bd00ff'
            }]
        },
        options: chartOptions
    });
</script>