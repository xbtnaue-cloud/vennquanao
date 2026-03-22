<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="menu.jsp" %>
<%@ page import="java.sql.*,util.DBConnection" %>

<%
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    double homnay = 0, thangnay = 0, namnay = 0;
    double[] chartData = new double[6];

    try {
        conn = DBConnection.getConnection();

        // 1. Doanh thu hôm nay
        ps = conn.prepareStatement("SELECT IFNULL(SUM(tongtien),0) FROM donhang WHERE DATE(ngaydat)=CURDATE()");
        rs = ps.executeQuery();
        if(rs.next()) homnay = rs.getDouble(1);

        // 2. Doanh thu tháng này
        ps = conn.prepareStatement("SELECT IFNULL(SUM(tongtien),0) FROM donhang WHERE MONTH(ngaydat)=MONTH(CURDATE()) AND YEAR(ngaydat)=YEAR(CURDATE())");
        rs = ps.executeQuery();
        if(rs.next()) thangnay = rs.getDouble(1);

        // 3. Doanh thu năm nay
        ps = conn.prepareStatement("SELECT IFNULL(SUM(tongtien),0) FROM donhang WHERE YEAR(ngaydat)=YEAR(CURDATE())");
        rs = ps.executeQuery();
        if(rs.next()) namnay = rs.getDouble(1);

        // 4. Dữ liệu biểu đồ (6 tháng)
        ps = conn.prepareStatement("SELECT MONTH(ngaydat) as thang, SUM(tongtien) as tong FROM donhang GROUP BY MONTH(ngaydat)");
        rs = ps.executeQuery();
        while(rs.next()){
            int m = rs.getInt("thang");
            if(m <= 6) chartData[m-1] = rs.getDouble("tong");
        }
    } catch(Exception e) { e.printStackTrace(); }
%>

<style>
    /* --- STYLE LIQUID GLASS IOS 26 --- */
    :root {
        --glass-bg: rgba(255, 255, 255, 0.03);
        --glass-border: rgba(255, 255, 255, 0.1);
        --neon-cyan: #00f0ff;
        --neon-purple: #bd00ff;
    }

    body {
        background: #0a0e14; /* Nền tối sâu để tôn chất kính */
        background-image: radial-gradient(at 0% 0%, rgba(0, 240, 255, 0.05) 0px, transparent 50%);
        font-family: 'Plus Jakarta Sans', sans-serif;
        color: white;
        margin: 0;
    }

    .dashboard {
        margin-left: 280px; /* Khớp với Sidebar của ní */
        padding: 40px;
        display: flex;
        flex-direction: column;
        align-items: flex-start;
    }

    h2 {
        font-size: 30px;
        font-weight: 300;
        margin-bottom: 40px;
        letter-spacing: -1px;
    }

    h2 span { font-weight: 700; color: var(--neon-cyan); text-shadow: 0 0 15px var(--neon-cyan); }

    /* Stats Row */
    .stats {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: 30px;
        width: 100%;
        margin-bottom: 40px;
    }

    .stat-card {
        padding: 30px;
        border-radius: 35px;
        background: var(--glass-bg);
        backdrop-filter: blur(30px) saturate(150%);
        -webkit-backdrop-filter: blur(30px) saturate(150%);
        border: 1px solid var(--glass-border);
        box-shadow: 0 20px 40px rgba(0,0,0,0.4);
        transition: 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
    }

    .stat-card:hover {
        transform: translateY(-8px);
        border-color: var(--neon-cyan);
        box-shadow: 0 0 20px rgba(0, 240, 255, 0.1);
    }

    .stat-card p { font-size: 13px; color: rgba(255,255,255,0.5); text-transform: uppercase; letter-spacing: 1px; }
    .stat-card h3 { font-size: 28px; margin: 10px 0 0 0; font-weight: 700; color: #fff; }

    /* Biểu đồ & Bảng Row */
    .main-row {
        display: grid;
        grid-template-columns: 1fr 1.5fr;
        gap: 30px;
        width: 100%;
    }

    .glass-box {
        padding: 30px;
        border-radius: 40px;
        background: rgba(0, 0, 0, 0.2);
        backdrop-filter: blur(40px);
        border: 1px solid var(--glass-border);
        box-shadow: 0 30px 60px rgba(0,0,0,0.5);
    }

    .glass-box h3 { margin-bottom: 25px; font-size: 16px; font-weight: 500; color: var(--neon-cyan); }

    /* Table Style */
    table { width: 100%; border-collapse: separate; border-spacing: 0 10px; }
    th { padding: 15px; text-align: left; color: rgba(255,255,255,0.4); font-size: 12px; text-transform: uppercase; }
    td { padding: 15px; background: rgba(255,255,255,0.02); color: #eee; font-size: 14px; }
    td:first-child { border-radius: 15px 0 0 15px; }
    td:last-child { border-radius: 0 15px 15px 0; }
    tr:hover td { background: rgba(0, 240, 255, 0.05); color: #fff; }

    @media(max-width: 1100px) { .main-row { grid-template-columns: 1fr; } .dashboard { margin-left: 0; } }
</style>

<div class="dashboard">
    <h2>Báo cáo <span>Doanh thu</span></h2>

    <div class="stats">
        <div class="stat-card">
            <p><i class="fas fa-calendar-day"></i> Hôm nay</p>
            <h3><%=String.format("%,.0f", homnay)%> đ</h3>
        </div>
        <div class="stat-card" style="border-color: var(--neon-purple);">
            <p><i class="fas fa-calendar-alt"></i> Tháng này</p>
            <h3 style="color: #bd00ff;"><%=String.format("%,.0f", thangnay)%> đ</h3>
        </div>
        <div class="stat-card">
            <p><i class="fas fa-chart-line"></i> Năm nay</p>
            <h3><%=String.format("%,.0f", namnay)%> đ</h3>
        </div>
    </div>

    <div class="main-row">
        <div class="glass-box">
            <h3>Xu hướng doanh thu</h3>
            <canvas id="revenueChart"></canvas>
        </div>

        <div class="glass-box">
            <h3>Đơn hàng mới nhất</h3>
            <table>
                <thead>
                    <tr>
                        <th>Mã đơn</th>
                        <th>Khách hàng</th>
                        <th>Ngày đặt</th>
                        <th>Tổng tiền</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    try {
                        // FIX: Đổi từ khachhang sang taikhoan_khach
                        ps = conn.prepareStatement(
                            "SELECT d.id, k.username as ten, d.ngaydat, d.tongtien " +
                            "FROM donhang d " +
                            "JOIN taikhoan_khach k ON d.khachhang_id = k.id " +
                            "ORDER BY d.ngaydat DESC LIMIT 6"
                        );
                        rs = ps.executeQuery();
                        while(rs.next()){
                %>
                    <tr>
                        <td style="color: var(--neon-cyan);">#DH<%=rs.getInt("id")%></td>
                        <td><%=rs.getString("ten")%></td>
                        <td style="font-size: 12px; opacity: 0.6;"><%=rs.getTimestamp("ngaydat")%></td>
                        <td style="font-weight: 700;"><%=String.format("%,.0f", rs.getDouble("tongtien"))%> đ</td>
                    </tr>
                <%
                        }
                    } catch(Exception e) { out.println("Lỗi load bảng: " + e.getMessage()); }
                    finally { if(conn != null) conn.close(); }
                %>
                </tbody>
            </table>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
    const ctx = document.getElementById('revenueChart').getContext('2d');
    const gradient = ctx.createLinearGradient(0, 0, 0, 300);
    gradient.addColorStop(0, 'rgba(0, 240, 255, 0.2)');
    gradient.addColorStop(1, 'transparent');

    new Chart(ctx, {
        type: 'line',
        data: {
            labels: ['T1', 'T2', 'T3', 'T4', 'T5', 'T6'],
            datasets: [{
                label: 'Doanh thu',
                data: [<%=chartData[0]%>, <%=chartData[1]%>, <%=chartData[2]%>, <%=chartData[3]%>, <%=chartData[4]%>, <%=chartData[5]%>],
                borderColor: '#00f0ff',
                backgroundColor: gradient,
                borderWidth: 3,
                tension: 0.4,
                fill: true,
                pointRadius: 4,
                pointBackgroundColor: '#00f0ff'
            }]
        },
        options: {
            responsive: true,
            plugins: { legend: { display: false } },
            scales: {
                x: { grid: { display: false }, ticks: { color: 'rgba(255,255,255,0.3)' } },
                y: { grid: { color: 'rgba(255,255,255,0.05)' }, ticks: { color: 'rgba(255,255,255,0.3)' } }
            }
        }
    });
</script>