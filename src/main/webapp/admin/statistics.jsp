<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="menu.jsp" %>
<%@ page import="java.sql.*,util.DBConnection" %>

<%
    Connection conn=null;
    PreparedStatement ps=null;
    ResultSet rs=null;

    int[] monthOrders=new int[6];
    int dangXuLy=0, dangGiao=0, daGiao=0, daHuy=0;
    int tongDonHang=0;
    long doanhThu=0;
    String bestProduct="Chưa có";

    try {
        conn=DBConnection.getConnection();

        ps=conn.prepareStatement("SELECT MONTH(ngaydat) thang, COUNT(*) tong FROM donhang GROUP BY MONTH(ngaydat)");
        rs=ps.executeQuery();
        while(rs.next()){
            int thang=rs.getInt("thang");
            if(thang<=6) monthOrders[thang-1]=rs.getInt("tong");
        }

        ps=conn.prepareStatement("SELECT trangthai, COUNT(*) tong FROM donhang GROUP BY trangthai");
        rs=ps.executeQuery();
        while(rs.next()){
            String t=rs.getString("trangthai").toLowerCase();
            if(t.contains("xu ly")||t.contains("choduyet")) dangXuLy+=rs.getInt("tong");
            else if(t.contains("dangiao")||t.contains("dang giao")) dangGiao+=rs.getInt("tong");
            else if(t.contains("dagiao")||t.contains("da giao")) daGiao+=rs.getInt("tong");
            else if(t.contains("huy")) daHuy+=rs.getInt("tong");
            tongDonHang+=rs.getInt("tong");
        }

        ps=conn.prepareStatement("SELECT COALESCE(SUM(tongtien),0) FROM donhang WHERE trangthai='dagiao'");
        rs=ps.executeQuery();
        if(rs.next()) doanhThu=rs.getLong(1);

        ps=conn.prepareStatement("SELECT s.tensp, SUM(ct.soluong) sl FROM chitietdonhang ct JOIN sanpham s ON ct.sanpham_id=s.id GROUP BY s.tensp ORDER BY sl DESC LIMIT 1");
        rs=ps.executeQuery();
        if(rs.next()) bestProduct=rs.getString("tensp");

    } catch(Exception e) { out.println(e); }

    String doanhThuFmt;
    if(doanhThu>=1000000) doanhThuFmt=String.format("%.1fM₫", doanhThu/1000000.0);
    else doanhThuFmt=String.format("%,d₫", doanhThu);
    int total = tongDonHang>0?tongDonHang:1;
%>

<link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600&family=Space+Grotesk:wght@400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

body {
    font-family: 'Inter', sans-serif;
    background: #060912;
    color: #fff;
    min-height: 100vh;
    overflow-x: hidden;
}

/* ═══════════════════════════════
   SCENE BACKGROUND — orbs, mesh
   ═══════════════════════════════ */
.scene {
    position: fixed;
    inset: 0;
    z-index: 0;
    pointer-events: none;
    overflow: hidden;
}

.orb {
    position: absolute;
    border-radius: 50%;
    filter: blur(80px);
    animation: drift 18s ease-in-out infinite alternate;
}
.orb-1 {
    width: 700px; height: 700px;
    top: -200px; left: -150px;
    background: radial-gradient(circle, rgba(99,102,241,0.35) 0%, transparent 70%);
    animation-delay: 0s;
}
.orb-2 {
    width: 600px; height: 600px;
    top: 20%; right: -100px;
    background: radial-gradient(circle, rgba(6,182,212,0.25) 0%, transparent 70%);
    animation-delay: -6s;
}
.orb-3 {
    width: 500px; height: 500px;
    bottom: -100px; left: 30%;
    background: radial-gradient(circle, rgba(168,85,247,0.2) 0%, transparent 70%);
    animation-delay: -12s;
}
.orb-4 {
    width: 400px; height: 400px;
    bottom: 20%; right: 20%;
    background: radial-gradient(circle, rgba(16,185,129,0.15) 0%, transparent 70%);
    animation-delay: -4s;
}

@keyframes drift {
    0%   { transform: translate(0, 0) scale(1); }
    50%  { transform: translate(40px, -30px) scale(1.05); }
    100% { transform: translate(-20px, 30px) scale(0.98); }
}

/* Noise grain overlay */
.scene::after {
    content: '';
    position: absolute;
    inset: 0;
    background-image: url("data:image/svg+xml,%3Csvg viewBox='0 0 256 256' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='4' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='0.04'/%3E%3C/svg%3E");
    opacity: 0.35;
}

/* ═══════════════════════════════
   LAYOUT
   ═══════════════════════════════ */
.dash {
    position: relative;
    z-index: 1;
    margin-left: 280px;
    padding: 44px 36px 80px;
}

/* ═══════════════════════════════
   LIQUID GLASS — base mixin
   ═══════════════════════════════ */
.glass {
    background: linear-gradient(
        135deg,
        rgba(255,255,255,0.10) 0%,
        rgba(255,255,255,0.04) 50%,
        rgba(255,255,255,0.07) 100%
    );
    backdrop-filter: blur(28px) saturate(180%);
    -webkit-backdrop-filter: blur(28px) saturate(180%);
    border: 1px solid rgba(255,255,255,0.13);
    box-shadow:
        inset 0 1px 0 rgba(255,255,255,0.2),
        inset 0 -1px 0 rgba(255,255,255,0.05),
        0 8px 32px rgba(0,0,0,0.35),
        0 2px 8px rgba(0,0,0,0.2);
}

/* Thicker glass for big panels */
.glass-deep {
    background: linear-gradient(
        145deg,
        rgba(255,255,255,0.09) 0%,
        rgba(255,255,255,0.03) 40%,
        rgba(255,255,255,0.06) 100%
    );
    backdrop-filter: blur(40px) saturate(200%);
    -webkit-backdrop-filter: blur(40px) saturate(200%);
    border: 1px solid rgba(255,255,255,0.11);
    box-shadow:
        inset 0 1px 0 rgba(255,255,255,0.18),
        inset 0 -1px 0 rgba(255,255,255,0.04),
        inset 1px 0 0 rgba(255,255,255,0.06),
        0 20px 60px rgba(0,0,0,0.45),
        0 4px 16px rgba(0,0,0,0.25);
}

/* ═══════════════════════════════
   HEADER
   ═══════════════════════════════ */
.header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 40px;
    animation: slideDown 0.7s cubic-bezier(0.22,1,0.36,1) both;
}

@keyframes slideDown {
    from { opacity: 0; transform: translateY(-20px); }
    to   { opacity: 1; transform: translateY(0); }
}

.header-left .tag {
    font-size: 10px;
    letter-spacing: 4px;
    text-transform: uppercase;
    color: rgba(165,180,252,0.7);
    margin-bottom: 6px;
}

.header-left h1 {
    font-family: 'Space Grotesk', sans-serif;
    font-size: 32px;
    font-weight: 700;
    letter-spacing: -0.5px;
    background: linear-gradient(135deg, #fff 40%, rgba(165,180,252,0.8) 100%);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
}

.live-pill {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 9px 18px;
    border-radius: 50px;
    font-size: 12px;
    font-weight: 500;
    color: rgba(110,231,183,0.9);
}

.live-pulse {
    width: 7px; height: 7px;
    border-radius: 50%;
    background: #10b981;
    box-shadow: 0 0 0 0 rgba(16,185,129,0.6);
    animation: ping 1.8s ease infinite;
}

@keyframes ping {
    0%   { box-shadow: 0 0 0 0 rgba(16,185,129,0.7); }
    70%  { box-shadow: 0 0 0 8px rgba(16,185,129,0); }
    100% { box-shadow: 0 0 0 0 rgba(16,185,129,0); }
}

/* ═══════════════════════════════
   KPI CARDS
   ═══════════════════════════════ */
.kpi-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 18px;
    margin-bottom: 20px;
}

.kpi {
    border-radius: 24px;
    padding: 26px 24px;
    position: relative;
    overflow: hidden;
    transition: transform 0.35s cubic-bezier(0.22,1,0.36,1),
                box-shadow 0.35s ease;
    animation: fadeUp 0.6s cubic-bezier(0.22,1,0.36,1) both;
}

.kpi:nth-child(1) { animation-delay: 0.08s; }
.kpi:nth-child(2) { animation-delay: 0.14s; }
.kpi:nth-child(3) { animation-delay: 0.20s; }
.kpi:nth-child(4) { animation-delay: 0.26s; }

@keyframes fadeUp {
    from { opacity: 0; transform: translateY(28px); }
    to   { opacity: 1; transform: translateY(0); }
}

.kpi:hover {
    transform: translateY(-5px) scale(1.01);
    box-shadow:
        inset 0 1px 0 rgba(255,255,255,0.25),
        0 24px 60px rgba(0,0,0,0.5),
        0 4px 16px rgba(0,0,0,0.3);
}

/* Prismatic shimmer on top edge */
.kpi::before {
    content: '';
    position: absolute;
    top: 0; left: 10%; right: 10%;
    height: 1px;
    border-radius: 1px;
}
.kpi.indigo::before  { background: linear-gradient(90deg, transparent, #818cf8, transparent); }
.kpi.cyan::before    { background: linear-gradient(90deg, transparent, #22d3ee, transparent); }
.kpi.emerald::before { background: linear-gradient(90deg, transparent, #34d399, transparent); }
.kpi.amber::before   { background: linear-gradient(90deg, transparent, #fbbf24, transparent); }

/* Color-tinted glow corner */
.kpi::after {
    content: '';
    position: absolute;
    bottom: -50px; right: -30px;
    width: 130px; height: 130px;
    border-radius: 50%;
    filter: blur(50px);
    opacity: 0.18;
    pointer-events: none;
}
.kpi.indigo::after  { background: #818cf8; }
.kpi.cyan::after    { background: #22d3ee; }
.kpi.emerald::after { background: #34d399; }
.kpi.amber::after   { background: #fbbf24; }

.kpi-icon {
    width: 40px; height: 40px;
    border-radius: 12px;
    display: flex; align-items: center; justify-content: center;
    font-size: 15px;
    margin-bottom: 18px;
    position: relative;
}
.kpi.indigo  .kpi-icon { background: rgba(129,140,248,0.15); color: #a5b4fc; border: 1px solid rgba(129,140,248,0.25); }
.kpi.cyan    .kpi-icon { background: rgba(34,211,238,0.12);  color: #67e8f9; border: 1px solid rgba(34,211,238,0.22); }
.kpi.emerald .kpi-icon { background: rgba(52,211,153,0.12);  color: #6ee7b7; border: 1px solid rgba(52,211,153,0.22); }
.kpi.amber   .kpi-icon { background: rgba(251,191,36,0.12);  color: #fcd34d; border: 1px solid rgba(251,191,36,0.22); }

.kpi-label {
    font-size: 10px;
    letter-spacing: 2.5px;
    text-transform: uppercase;
    color: rgba(255,255,255,0.35);
    margin-bottom: 6px;
    font-weight: 500;
}

.kpi-val {
    font-family: 'Space Grotesk', sans-serif;
    font-size: 30px;
    font-weight: 700;
    line-height: 1;
    color: #fff;
    margin-bottom: 8px;
    letter-spacing: -0.5px;
}

.kpi.amber .kpi-val { color: #fcd34d; }

.kpi-note {
    font-size: 11px;
    color: rgba(255,255,255,0.3);
}

/* ═══════════════════════════════
   BESTSELLER STRIP
   ═══════════════════════════════ */
.bestseller {
    border-radius: 20px;
    padding: 20px 28px;
    display: flex;
    align-items: center;
    gap: 16px;
    margin-bottom: 20px;
    position: relative;
    overflow: hidden;
    animation: fadeUp 0.6s cubic-bezier(0.22,1,0.36,1) 0.3s both;
}

.bestseller::before {
    content: '';
    position: absolute;
    top: 0; left: 5%; right: 5%;
    height: 1px;
    background: linear-gradient(90deg, transparent, rgba(251,191,36,0.5), transparent);
}

.bs-icon {
    width: 44px; height: 44px;
    border-radius: 14px;
    background: rgba(251,191,36,0.12);
    border: 1px solid rgba(251,191,36,0.25);
    display: flex; align-items: center; justify-content: center;
    font-size: 17px;
    color: #fcd34d;
    flex-shrink: 0;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.1);
}

.bs-tag {
    font-size: 10px;
    letter-spacing: 3px;
    text-transform: uppercase;
    color: rgba(255,255,255,0.3);
    margin-bottom: 3px;
}

.bs-name {
    font-family: 'Space Grotesk', sans-serif;
    font-size: 17px;
    font-weight: 600;
    color: #fff;
}

.bs-pill {
    margin-left: auto;
    padding: 5px 14px;
    border-radius: 50px;
    background: rgba(251,191,36,0.1);
    border: 1px solid rgba(251,191,36,0.22);
    font-size: 10px;
    font-weight: 600;
    letter-spacing: 2px;
    text-transform: uppercase;
    color: #fcd34d;
    white-space: nowrap;
}

/* ═══════════════════════════════
   CHARTS SECTION
   ═══════════════════════════════ */
.charts-row {
    display: grid;
    grid-template-columns: 1.75fr 1fr;
    gap: 20px;
    animation: fadeUp 0.6s cubic-bezier(0.22,1,0.36,1) 0.35s both;
}

.chart-panel {
    border-radius: 28px;
    padding: 32px 28px;
    position: relative;
    overflow: hidden;
}

/* Specular highlight on left edge */
.chart-panel::after {
    content: '';
    position: absolute;
    top: 12%; left: 0;
    width: 1px;
    height: 76%;
    background: linear-gradient(180deg, transparent, rgba(255,255,255,0.18), transparent);
}

.panel-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 26px;
}

.panel-title {
    font-family: 'Space Grotesk', sans-serif;
    font-size: 15px;
    font-weight: 600;
    color: rgba(255,255,255,0.9);
}

.panel-badge {
    padding: 4px 12px;
    border-radius: 50px;
    font-size: 10px;
    font-weight: 600;
    letter-spacing: 1.5px;
    text-transform: uppercase;
}
.panel-badge.cyan   { background: rgba(34,211,238,0.1); border: 1px solid rgba(34,211,238,0.2); color: #67e8f9; }
.panel-badge.violet { background: rgba(167,139,250,0.1); border: 1px solid rgba(167,139,250,0.2); color: #c4b5fd; }

/* Status list */
.status-list { margin-top: 8px; display: flex; flex-direction: column; gap: 13px; }

.status-row { display: flex; align-items: center; gap: 10px; }

.s-dot {
    width: 7px; height: 7px; border-radius: 50%; flex-shrink: 0;
}

.s-name {
    font-size: 11px;
    color: rgba(255,255,255,0.4);
    width: 68px; flex-shrink: 0;
}

.s-track {
    flex: 1;
    height: 3px;
    background: rgba(255,255,255,0.06);
    border-radius: 3px;
    overflow: hidden;
}

.s-fill {
    height: 100%;
    border-radius: 3px;
    transition: width 1.4s cubic-bezier(0.22,1,0.36,1);
}

.s-count {
    font-family: 'Space Grotesk', sans-serif;
    font-size: 13px;
    font-weight: 600;
    color: rgba(255,255,255,0.8);
    min-width: 24px;
    text-align: right;
}

/* Doughnut center */
.donut-wrap { position: relative; max-width: 210px; margin: 0 auto 22px; }
.donut-center {
    position: absolute; top: 50%; left: 50%;
    transform: translate(-50%, -50%);
    text-align: center; pointer-events: none;
}
.donut-big   { font-family: 'Space Grotesk', sans-serif; font-size: 26px; font-weight: 700; color: #fff; line-height: 1; }
.donut-small { font-size: 10px; letter-spacing: 2px; text-transform: uppercase; color: rgba(255,255,255,0.3); margin-top: 3px; }

@media (max-width: 1280px) {
    .kpi-grid { grid-template-columns: repeat(2,1fr); }
    .charts-row { grid-template-columns: 1fr; }
}
@media (max-width: 900px) {
    .dash { margin-left: 0; padding: 24px 16px; }
    .kpi-grid { grid-template-columns: 1fr 1fr; }
}
</style>

<!-- Scene -->
<div class="scene">
    <div class="orb orb-1"></div>
    <div class="orb orb-2"></div>
    <div class="orb orb-3"></div>
    <div class="orb orb-4"></div>
</div>

<div class="dash">

    <!-- HEADER -->
    <div class="header">
        <div class="header-left">
            <div class="tag">Admin · Hệ thống</div>
            <h1>Phân tích tổng quan</h1>
        </div>
        <div class="live-pill glass" style="border-radius:50px;">
            <div class="live-pulse"></div>
            Dữ liệu thực
        </div>
    </div>

    <!-- KPI -->
    <div class="kpi-grid">
        <div class="kpi glass indigo">
            <div class="kpi-icon"><i class="fas fa-layer-group"></i></div>
            <div class="kpi-label">Tổng đơn hàng</div>
            <div class="kpi-val"><%=tongDonHang%></div>
            <div class="kpi-note">T3 năm nay: +<%=monthOrders[2]%> đơn</div>
        </div>

        <div class="kpi glass cyan">
            <div class="kpi-icon"><i class="fas fa-hourglass-half"></i></div>
            <div class="kpi-label">Chờ xử lý</div>
            <div class="kpi-val"><%=dangXuLy%></div>
            <div class="kpi-note">Cần duyệt ngay</div>
        </div>

        <div class="kpi glass emerald">
            <div class="kpi-icon"><i class="fas fa-circle-check"></i></div>
            <div class="kpi-label">Đã giao xong</div>
            <div class="kpi-val"><%=daGiao%></div>
            <div class="kpi-note">Hoàn thành</div>
        </div>

        <div class="kpi glass amber">
            <div class="kpi-icon"><i class="fas fa-coins"></i></div>
            <div class="kpi-label">Doanh thu</div>
            <div class="kpi-val"><%=doanhThuFmt%></div>
            <div class="kpi-note">Đơn đã hoàn thành</div>
        </div>
    </div>

    <!-- BESTSELLER -->
    <div class="bestseller glass">
        <div class="bs-icon"><i class="fas fa-crown"></i></div>
        <div>
            <div class="bs-tag">Sản phẩm bán chạy nhất</div>
            <div class="bs-name"><%=bestProduct%></div>
        </div>
        <div class="bs-pill">Best Seller</div>
    </div>

    <!-- CHARTS -->
    <div class="charts-row">

        <div class="chart-panel glass-deep">
            <div class="panel-header">
                <div class="panel-title">Xu hướng đơn hàng</div>
                <div class="panel-badge cyan">6 tháng</div>
            </div>
            <canvas id="lineChart" height="115"></canvas>
        </div>

        <div class="chart-panel glass-deep">
            <div class="panel-header">
                <div class="panel-title">Trạng thái đơn</div>
                <div class="panel-badge violet">Tổng quan</div>
            </div>

            <div class="donut-wrap">
                <canvas id="donutChart"></canvas>
                <div class="donut-center">
                    <div class="donut-big"><%=tongDonHang%></div>
                    <div class="donut-small">Tổng</div>
                </div>
            </div>

            <%
                int pXL = (int)Math.round(dangXuLy  * 100.0/total);
                int pDG = (int)Math.round(dangGiao   * 100.0/total);
                int pDn = (int)Math.round(daGiao     * 100.0/total);
                int pHy = (int)Math.round(daHuy      * 100.0/total);
            %>
            <div class="status-list">
                <div class="status-row">
                    <div class="s-dot" style="background:#f59e0b;box-shadow:0 0 5px rgba(245,158,11,0.7);"></div>
                    <div class="s-name">Chờ duyệt</div>
                    <div class="s-track"><div class="s-fill" style="width:<%=pXL%>%;background:linear-gradient(90deg,#f59e0b,#fbbf24);"></div></div>
                    <div class="s-count"><%=dangXuLy%></div>
                </div>
                <div class="status-row">
                    <div class="s-dot" style="background:#38bdf8;box-shadow:0 0 5px rgba(56,189,248,0.7);"></div>
                    <div class="s-name">Đang giao</div>
                    <div class="s-track"><div class="s-fill" style="width:<%=pDG%>%;background:linear-gradient(90deg,#38bdf8,#7dd3fc);"></div></div>
                    <div class="s-count"><%=dangGiao%></div>
                </div>
                <div class="status-row">
                    <div class="s-dot" style="background:#34d399;box-shadow:0 0 5px rgba(52,211,153,0.7);"></div>
                    <div class="s-name">Đã giao</div>
                    <div class="s-track"><div class="s-fill" style="width:<%=pDn%>%;background:linear-gradient(90deg,#34d399,#6ee7b7);"></div></div>
                    <div class="s-count"><%=daGiao%></div>
                </div>
                <div class="status-row">
                    <div class="s-dot" style="background:#f87171;box-shadow:0 0 5px rgba(248,113,113,0.7);"></div>
                    <div class="s-name">Đã hủy</div>
                    <div class="s-track"><div class="s-fill" style="width:<%=pHy%>%;background:linear-gradient(90deg,#f87171,#fca5a5);"></div></div>
                    <div class="s-count"><%=daHuy%></div>
                </div>
            </div>
        </div>

    </div>
</div>

<script>
const mData = [<%=monthOrders[0]%>,<%=monthOrders[1]%>,<%=monthOrders[2]%>,<%=monthOrders[3]%>,<%=monthOrders[4]%>,<%=monthOrders[5]%>];
const sData = [<%=dangXuLy%>,<%=dangGiao%>,<%=daGiao%>,<%=daHuy%>];

/* Line Chart */
const c1 = document.getElementById('lineChart').getContext('2d');
const g1 = c1.createLinearGradient(0,0,0,240);
g1.addColorStop(0,  'rgba(34,211,238,0.22)');
g1.addColorStop(0.7,'rgba(34,211,238,0.05)');
g1.addColorStop(1,  'transparent');

new Chart(c1, {
    type: 'line',
    data: {
        labels: ['T1','T2','T3','T4','T5','T6'],
        datasets: [{
            data: mData,
            borderColor: '#22d3ee',
            borderWidth: 2.5,
            tension: 0.42,
            fill: true,
            backgroundColor: g1,
            pointRadius: 5,
            pointBackgroundColor: '#060912',
            pointBorderColor: '#22d3ee',
            pointBorderWidth: 2.5,
            pointHoverRadius: 8,
            pointHoverBackgroundColor: '#22d3ee',
            pointHoverBorderColor: 'rgba(255,255,255,0.4)',
            pointHoverBorderWidth: 2,
        }]
    },
    options: {
        responsive: true,
        plugins: {
            legend: { display: false },
            tooltip: {
                backgroundColor: 'rgba(6,9,18,0.92)',
                borderColor: 'rgba(34,211,238,0.25)',
                borderWidth: 1,
                titleColor: 'rgba(255,255,255,0.4)',
                bodyColor: '#22d3ee',
                bodyFont: { family: 'Space Grotesk', size: 15, weight: '700' },
                padding: 12,
                cornerRadius: 12,
                callbacks: { label: c => '  ' + c.raw + ' đơn' }
            }
        },
        scales: {
            x: {
                grid: { display: false },
                border: { display: false },
                ticks: { color: 'rgba(255,255,255,0.22)', font: { size: 11 } }
            },
            y: {
                grid: { color: 'rgba(255,255,255,0.04)', drawBorder: false },
                border: { display: false },
                ticks: { color: 'rgba(255,255,255,0.22)', font: { size: 11 }, maxTicksLimit: 5 }
            }
        }
    }
});

/* Donut Chart */
new Chart(document.getElementById('donutChart'), {
    type: 'doughnut',
    data: {
        labels: ['Chờ duyệt','Đang giao','Đã giao','Đã hủy'],
        datasets: [{
            data: sData,
            backgroundColor: [
                'rgba(245,158,11,0.75)',
                'rgba(56,189,248,0.75)',
                'rgba(52,211,153,0.75)',
                'rgba(248,113,113,0.75)'
            ],
            borderColor: [
                'rgba(245,158,11,0.2)',
                'rgba(56,189,248,0.2)',
                'rgba(52,211,153,0.2)',
                'rgba(248,113,113,0.2)'
            ],
            borderWidth: 1.5,
            hoverOffset: 8,
            spacing: 4,
        }]
    },
    options: {
        cutout: '74%',
        responsive: true,
        plugins: {
            legend: { display: false },
            tooltip: {
                backgroundColor: 'rgba(6,9,18,0.92)',
                borderColor: 'rgba(255,255,255,0.08)',
                borderWidth: 1,
                titleColor: 'rgba(255,255,255,0.4)',
                bodyColor: '#fff',
                padding: 12,
                cornerRadius: 12,
                callbacks: { label: c => '  ' + c.label + ': ' + c.raw + ' đơn' }
            }
        }
    }
});
</script>
