<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection" %>

<%
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    int[] monthOrders = new int[6];
    int dangXuLy = 0, dangGiao = 0, daGiao = 0, daHuy = 0;
    int tongDonHang = 0;
    long doanhThu = 0;
    String bestProduct = "Chưa có";

    try {
        conn = DBConnection.getConnection();

        ps = conn.prepareStatement("SELECT MONTH(ngaydat) thang, COUNT(*) tong FROM donhang GROUP BY MONTH(ngaydat)");
        rs = ps.executeQuery();
        while (rs.next()) {
            int thang = rs.getInt("thang");
            if (thang <= 6) monthOrders[thang - 1] = rs.getInt("tong");
        }

        ps = conn.prepareStatement("SELECT trangthai, COUNT(*) tong FROM donhang GROUP BY trangthai");
        rs = ps.executeQuery();
        while (rs.next()) {
            String t = rs.getString("trangthai").toLowerCase();
            int cnt = rs.getInt("tong");
            if (t.contains("xu ly") || t.contains("choduyet")) dangXuLy += cnt;
            else if (t.contains("dangiao") || t.contains("dang giao")) dangGiao += cnt;
            else if (t.contains("dagiao") || t.contains("da giao")) daGiao += cnt;
            else if (t.contains("huy")) daHuy += cnt;
            tongDonHang += cnt;
        }

        ps = conn.prepareStatement("SELECT COALESCE(SUM(tongtien),0) FROM donhang WHERE trangthai='dagiao'");
        rs = ps.executeQuery();
        if (rs.next()) doanhThu = rs.getLong(1);

        ps = conn.prepareStatement("SELECT s.tensp, SUM(ct.soluong) sl FROM chitietdonhang ct JOIN sanpham s ON ct.sanpham_id=s.id GROUP BY s.tensp ORDER BY sl DESC LIMIT 1");
        rs = ps.executeQuery();
        if (rs.next()) bestProduct = rs.getString("tensp");

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (conn != null) try { conn.close(); } catch (Exception ignored) {}
    }

    String doanhThuFmt;
    if (doanhThu >= 1_000_000) doanhThuFmt = String.format("%.1fM₫", doanhThu / 1_000_000.0);
    else doanhThuFmt = String.format("%,d₫", doanhThu);

    int total = tongDonHang > 0 ? tongDonHang : 1;
    int pXL = (int) Math.round(dangXuLy  * 100.0 / total);
    int pDG = (int) Math.round(dangGiao   * 100.0 / total);
    int pDn = (int) Math.round(daGiao     * 100.0 / total);
    int pHy = (int) Math.round(daHuy      * 100.0 / total);
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Tổng quan — VennShop</title>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<style>
*, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }

body {
    font-family: 'Outfit', sans-serif;
    min-height: 100vh;
    background:
        radial-gradient(ellipse 80% 60% at 15% 10%,  rgba(0,120,255,0.38) 0%, transparent 60%),
        radial-gradient(ellipse 55% 70% at 85% 85%,  rgba(0,60,200,0.32) 0%, transparent 60%),
        radial-gradient(ellipse 65% 45% at 55% 45%,  rgba(30,100,255,0.18) 0%, transparent 55%),
        linear-gradient(135deg, #000d1f 0%, #001433 45%, #000e24 100%);
    color: #e8f0fe;
    overflow-x: hidden;
}

body::before {
    content: '';
    position: fixed; inset: 0; pointer-events: none; z-index: 0;
    background-image:
        repeating-linear-gradient(45deg,  rgba(255,255,255,0.012) 0px, rgba(255,255,255,0.012) 1px, transparent 1px, transparent 8px),
        repeating-linear-gradient(-45deg, rgba(255,255,255,0.008) 0px, rgba(255,255,255,0.008) 1px, transparent 1px, transparent 12px);
}

.prism-accent {
    position: fixed; top: 0; left: 260px; right: 0; height: 1px;
    background: linear-gradient(90deg, transparent, rgba(0,140,255,0.5),
                rgba(30,100,255,0.38), rgba(0,180,255,0.28), transparent);
    z-index: 2; pointer-events: none;
}

.content {
    margin-left: 260px;
    padding: 36px 40px 60px;
    position: relative; z-index: 1;
}

/* ── HEADER ── */
.page-header {
    display: flex; align-items: center; justify-content: space-between;
    margin-bottom: 32px;
}
.page-title { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub   { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

.live-pill {
    display: inline-flex; align-items: center; gap: 8px;
    padding: 8px 18px; border-radius: 999px;
    background: rgba(255,255,255,0.05);
    border: 1px solid rgba(255,255,255,0.10);
    backdrop-filter: blur(16px);
    font-size: 12.5px; font-weight: 500;
    color: rgba(100,220,170,0.9);
}
.live-dot {
    width: 7px; height: 7px; border-radius: 50%;
    background: #44ddaa;
    animation: ping 1.8s ease infinite;
}
@keyframes ping {
    0%   { box-shadow: 0 0 0 0   rgba(68,221,170,0.7); }
    70%  { box-shadow: 0 0 0 8px rgba(68,221,170,0);   }
    100% { box-shadow: 0 0 0 0   rgba(68,221,170,0);   }
}

/* ── GLASS BASE ── */
.glass-card {
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(28px) saturate(160%);
    -webkit-backdrop-filter: blur(28px) saturate(160%);
    border: 1px solid rgba(255,255,255,0.10);
    border-radius: 20px;
    box-shadow:
        inset 0 1px 0 rgba(255,255,255,0.10),
        inset 0 -1px 0 rgba(0,0,0,0.08),
        0 20px 60px rgba(0,0,0,0.22);
}

/* ── KPI GRID ── */
.kpi-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 16px; margin-bottom: 20px;
}
.kpi-card {
    padding: 22px 22px 20px; border-radius: 20px;
    position: relative; overflow: hidden;
    transition: transform 0.25s ease;
}
.kpi-card:hover { transform: translateY(-4px); }

.kpi-card::before {
    content: ''; position: absolute; top: 0; left: 10%; right: 10%; height: 1px; border-radius: 1px;
}
.kpi-card.blue::before  { background: linear-gradient(90deg, transparent, rgba(0,160,255,0.7), transparent); }
.kpi-card.teal::before  { background: linear-gradient(90deg, transparent, rgba(0,200,200,0.6), transparent); }
.kpi-card.green::before { background: linear-gradient(90deg, transparent, rgba(68,221,170,0.6), transparent); }
.kpi-card.amber::before { background: linear-gradient(90deg, transparent, rgba(255,190,40,0.6), transparent); }

.kpi-card::after {
    content: ''; position: absolute; bottom: -40px; right: -20px;
    width: 110px; height: 110px; border-radius: 50%;
    filter: blur(45px); opacity: 0.16; pointer-events: none;
}
.kpi-card.blue::after  { background: #0090ff; }
.kpi-card.teal::after  { background: #00c8c8; }
.kpi-card.green::after { background: #44ddaa; }
.kpi-card.amber::after { background: #ffbe28; }

.kpi-icon {
    width: 38px; height: 38px; border-radius: 11px;
    display: flex; align-items: center; justify-content: center;
    font-size: 16px; margin-bottom: 16px;
}
.kpi-card.blue  .kpi-icon { background: rgba(0,140,255,0.14);  color: #60b8ff; border: 1px solid rgba(0,140,255,0.22); }
.kpi-card.teal  .kpi-icon { background: rgba(0,200,200,0.12);  color: #60e0e0; border: 1px solid rgba(0,200,200,0.20); }
.kpi-card.green .kpi-icon { background: rgba(68,221,170,0.12); color: #6ee7b7; border: 1px solid rgba(68,221,170,0.20); }
.kpi-card.amber .kpi-icon { background: rgba(255,190,40,0.12); color: #fcd34d; border: 1px solid rgba(255,190,40,0.20); }

.kpi-label {
    font-size: 10.5px; font-weight: 500;
    letter-spacing: 0.08em; text-transform: uppercase;
    color: rgba(255,255,255,0.32); margin-bottom: 5px;
}
.kpi-val {
    font-size: 30px; font-weight: 700; color: #fff;
    letter-spacing: -0.5px; line-height: 1; margin-bottom: 7px;
}
.kpi-card.amber .kpi-val { color: #fcd34d; }
.kpi-note { font-size: 11.5px; color: rgba(255,255,255,0.28); }

/* ── BESTSELLER ── */
.bestseller {
    padding: 18px 26px; border-radius: 18px;
    display: flex; align-items: center; gap: 14px;
    margin-bottom: 20px; position: relative; overflow: hidden;
}
.bestseller::before {
    content: ''; position: absolute; top: 0; left: 5%; right: 5%; height: 1px;
    background: linear-gradient(90deg, transparent, rgba(255,190,40,0.45), transparent);
}
.bs-icon {
    width: 42px; height: 42px; border-radius: 13px; flex-shrink: 0;
    background: rgba(255,190,40,0.10); border: 1px solid rgba(255,190,40,0.22);
    display: flex; align-items: center; justify-content: center; font-size: 18px;
}
.bs-tag  { font-size: 10px; letter-spacing: 0.08em; text-transform: uppercase; color: rgba(255,255,255,0.28); margin-bottom: 3px; }
.bs-name { font-size: 16px; font-weight: 600; color: #fff; }
.bs-pill {
    margin-left: auto; padding: 5px 14px; border-radius: 999px;
    background: rgba(255,190,40,0.10); border: 1px solid rgba(255,190,40,0.22);
    font-size: 10px; font-weight: 600; letter-spacing: 0.1em; text-transform: uppercase;
    color: #fcd34d; white-space: nowrap;
}

/* ── CHARTS ROW ── */
.charts-row {
    display: grid; grid-template-columns: 1.75fr 1fr;
    gap: 18px; align-items: start;
}
.chart-panel { padding: 28px 26px; border-radius: 20px; height: 480px; }

.panel-header {
    display: flex; align-items: center; justify-content: space-between;
    margin-bottom: 24px;
}
.panel-title { font-size: 15px; font-weight: 600; color: rgba(255,255,255,0.88); }
.panel-badge {
    padding: 4px 13px; border-radius: 999px;
    font-size: 10px; font-weight: 600; letter-spacing: 0.1em; text-transform: uppercase;
}
.panel-badge.blue   { background: rgba(0,140,255,0.12);   border: 1px solid rgba(0,140,255,0.22);   color: #60b8ff; }
.panel-badge.purple { background: rgba(140,100,255,0.12); border: 1px solid rgba(140,100,255,0.22); color: #c0a0ff; }

.status-list { margin-top: 10px; display: flex; flex-direction: column; gap: 13px; }
.status-row  { display: flex; align-items: center; gap: 10px; }
.s-dot  { width: 7px; height: 7px; border-radius: 50%; flex-shrink: 0; }
.s-name { font-size: 11px; color: rgba(255,255,255,0.38); width: 68px; flex-shrink: 0; }
.s-track { flex: 1; height: 3px; background: rgba(255,255,255,0.06); border-radius: 3px; overflow: hidden; }
.s-fill  { height: 100%; border-radius: 3px; }
.s-count { font-size: 13px; font-weight: 600; color: rgba(255,255,255,0.78); min-width: 24px; text-align: right; }

.donut-wrap { position: relative; max-width: 200px; margin: 0 auto 20px; }
.donut-center {
    position: absolute; top: 50%; left: 50%;
    transform: translate(-50%, -50%);
    text-align: center; pointer-events: none;
}
.donut-big   { font-size: 26px; font-weight: 700; color: #fff; line-height: 1; }
.donut-small { font-size: 10px; letter-spacing: 0.12em; text-transform: uppercase; color: rgba(255,255,255,0.28); margin-top: 3px; }

@media (max-width: 1280px) {
    .kpi-grid   { grid-template-columns: repeat(2,1fr); }
    .charts-row { grid-template-columns: 1fr; }
}
@media (max-width: 900px) {
    .content  { margin-left: 0; padding: 24px 16px; }
    .kpi-grid { grid-template-columns: 1fr 1fr; }
}
</style>
</head>
<body>

<%@ include file="menu.jsp" %>

<div class="prism-accent"></div>

<div class="content">

    <div class="page-header">
        <div>
            <div class="page-title">Phân tích tổng quan</div>
            <div class="page-sub">Theo dõi hiệu suất hệ thống theo thời gian thực</div>
        </div>
        <div class="live-pill">
            <div class="live-dot"></div>
            Dữ liệu thực
        </div>
    </div>

    <div class="kpi-grid">
        <div class="kpi-card glass-card blue">
            <div class="kpi-icon">📦</div>
            <div class="kpi-label">Tổng đơn hàng</div>
            <div class="kpi-val"><%=tongDonHang%></div>
            <div class="kpi-note">T3 năm nay: +<%=monthOrders[2]%> đơn</div>
        </div>
        <div class="kpi-card glass-card teal">
            <div class="kpi-icon">⏳</div>
            <div class="kpi-label">Chờ xử lý</div>
            <div class="kpi-val"><%=dangXuLy%></div>
            <div class="kpi-note">Cần duyệt ngay</div>
        </div>
        <div class="kpi-card glass-card green">
            <div class="kpi-icon">✅</div>
            <div class="kpi-label">Đã giao xong</div>
            <div class="kpi-val"><%=daGiao%></div>
            <div class="kpi-note">Hoàn thành</div>
        </div>
        <div class="kpi-card glass-card amber">
            <div class="kpi-icon">💰</div>
            <div class="kpi-label">Doanh thu</div>
            <div class="kpi-val"><%=doanhThuFmt%></div>
            <div class="kpi-note">Đơn đã hoàn thành</div>
        </div>
    </div>

    <div class="bestseller glass-card">
        <div class="bs-icon">👑</div>
        <div>
            <div class="bs-tag">Sản phẩm bán chạy nhất</div>
            <div class="bs-name"><%=bestProduct%></div>
        </div>
        <div class="bs-pill">Best Seller</div>
    </div>

    <div class="charts-row">
        <div class="chart-panel glass-card">
            <div class="panel-header">
                <div class="panel-title">Xu hướng đơn hàng</div>
                <div class="panel-badge blue">6 tháng</div>
            </div>
            <canvas id="lineChart" height="115"></canvas>
        </div>

        <div class="chart-panel glass-card">
            <div class="panel-header">
                <div class="panel-title">Trạng thái đơn</div>
                <div class="panel-badge purple">Tổng quan</div>
            </div>
            <div class="donut-wrap">
                <canvas id="donutChart"></canvas>
                <div class="donut-center">
                    <div class="donut-big"><%=tongDonHang%></div>
                    <div class="donut-small">Tổng</div>
                </div>
            </div>
            <div class="status-list">
                <div class="status-row">
                    <div class="s-dot" style="background:#f59e0b;box-shadow:0 0 5px rgba(245,158,11,0.6);"></div>
                    <div class="s-name">Chờ duyệt</div>
                    <div class="s-track"><div class="s-fill" style="width:<%=pXL%>%;background:linear-gradient(90deg,#f59e0b,#fbbf24);"></div></div>
                    <div class="s-count"><%=dangXuLy%></div>
                </div>
                <div class="status-row">
                    <div class="s-dot" style="background:#0090ff;box-shadow:0 0 5px rgba(0,144,255,0.6);"></div>
                    <div class="s-name">Đang giao</div>
                    <div class="s-track"><div class="s-fill" style="width:<%=pDG%>%;background:linear-gradient(90deg,#0090ff,#60c0ff);"></div></div>
                    <div class="s-count"><%=dangGiao%></div>
                </div>
                <div class="status-row">
                    <div class="s-dot" style="background:#44ddaa;box-shadow:0 0 5px rgba(68,221,170,0.6);"></div>
                    <div class="s-name">Đã giao</div>
                    <div class="s-track"><div class="s-fill" style="width:<%=pDn%>%;background:linear-gradient(90deg,#44ddaa,#6ee7b7);"></div></div>
                    <div class="s-count"><%=daGiao%></div>
                </div>
                <div class="status-row">
                    <div class="s-dot" style="background:#ff6666;box-shadow:0 0 5px rgba(255,102,102,0.5);"></div>
                    <div class="s-name">Đã hủy</div>
                    <div class="s-track"><div class="s-fill" style="width:<%=pHy%>%;background:linear-gradient(90deg,#ff6666,#fca5a5);"></div></div>
                    <div class="s-count"><%=daHuy%></div>
                </div>
            </div>
        </div>
    </div>

</div><!-- /.content -->

<script>
const mData = [<%=monthOrders[0]%>,<%=monthOrders[1]%>,<%=monthOrders[2]%>,<%=monthOrders[3]%>,<%=monthOrders[4]%>,<%=monthOrders[5]%>];
const sData = [<%=dangXuLy%>,<%=dangGiao%>,<%=daGiao%>,<%=daHuy%>];

const ctx1 = document.getElementById('lineChart').getContext('2d');
const grad = ctx1.createLinearGradient(0, 0, 0, 240);
grad.addColorStop(0,   'rgba(0,140,255,0.28)');
grad.addColorStop(0.7, 'rgba(0,140,255,0.05)');
grad.addColorStop(1,   'transparent');

new Chart(ctx1, {
    type: 'line',
    data: {
        labels: ['T1','T2','T3','T4','T5','T6'],
        datasets: [{
            data: mData,
            borderColor: '#0090ff', borderWidth: 2.5, tension: 0.42,
            fill: true, backgroundColor: grad,
            pointRadius: 5, pointBackgroundColor: '#000e24',
            pointBorderColor: '#0090ff', pointBorderWidth: 2.5,
            pointHoverRadius: 8, pointHoverBackgroundColor: '#0090ff',
            pointHoverBorderColor: 'rgba(255,255,255,0.35)', pointHoverBorderWidth: 2,
        }]
    },
    options: {
        responsive: true,
        plugins: {
            legend: { display: false },
            tooltip: {
                backgroundColor: 'rgba(0,8,28,0.92)', borderColor: 'rgba(0,140,255,0.28)', borderWidth: 1,
                titleColor: 'rgba(255,255,255,0.38)', bodyColor: '#60b8ff',
                bodyFont: { family: 'Outfit', size: 15, weight: '600' },
                padding: 12, cornerRadius: 12,
                callbacks: { label: c => '  ' + c.raw + ' đơn' }
            }
        },
        scales: {
            x: { grid: { display: false }, border: { display: false }, ticks: { color: 'rgba(255,255,255,0.22)', font: { family:'Outfit', size: 11 } } },
            y: { grid: { color: 'rgba(255,255,255,0.04)' }, border: { display: false }, ticks: { color: 'rgba(255,255,255,0.22)', font: { family:'Outfit', size: 11 }, maxTicksLimit: 5 } }
        }
    }
});

new Chart(document.getElementById('donutChart'), {
    type: 'doughnut',
    data: {
        labels: ['Chờ duyệt','Đang giao','Đã giao','Đã hủy'],
        datasets: [{
            data: sData,
            backgroundColor: ['rgba(245,158,11,0.72)','rgba(0,144,255,0.72)','rgba(68,221,170,0.72)','rgba(255,102,102,0.72)'],
            borderColor:     ['rgba(245,158,11,0.18)','rgba(0,144,255,0.18)','rgba(68,221,170,0.18)','rgba(255,102,102,0.18)'],
            borderWidth: 1.5, hoverOffset: 8, spacing: 4,
        }]
    },
    options: {
        cutout: '74%', responsive: true,
        plugins: {
            legend: { display: false },
            tooltip: {
                backgroundColor: 'rgba(0,8,28,0.92)', borderColor: 'rgba(255,255,255,0.08)', borderWidth: 1,
                titleColor: 'rgba(255,255,255,0.38)', bodyColor: '#e8f0fe',
                bodyFont: { family: 'Outfit' }, padding: 12, cornerRadius: 12,
                callbacks: { label: c => '  ' + c.label + ': ' + c.raw + ' đơn' }
            }
        }
    }
});
</script>

</body>
</html>
