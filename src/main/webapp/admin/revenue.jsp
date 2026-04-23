<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="menu.jsp" %>
<%@ page import="java.sql.*,util.DBConnection,java.text.*,java.util.*" %>

<%
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    double homnay = 0, thangnay = 0, namnay = 0;
    double[] chartData = new double[6];
    int namHienTai = Calendar.getInstance().get(Calendar.YEAR);

    try {
        conn = DBConnection.getConnection();

        ps = conn.prepareStatement("SELECT IFNULL(SUM(tongtien),0) FROM donhang WHERE DATE(ngaydat)=CURDATE()");
        rs = ps.executeQuery();
        if(rs.next()) homnay = rs.getDouble(1);

        ps = conn.prepareStatement("SELECT IFNULL(SUM(tongtien),0) FROM donhang WHERE MONTH(ngaydat)=MONTH(CURDATE()) AND YEAR(ngaydat)=YEAR(CURDATE())");
        rs = ps.executeQuery();
        if(rs.next()) thangnay = rs.getDouble(1);

        ps = conn.prepareStatement("SELECT IFNULL(SUM(tongtien),0) FROM donhang WHERE YEAR(ngaydat)=YEAR(CURDATE())");
        rs = ps.executeQuery();
        if(rs.next()) namnay = rs.getDouble(1);

        ps = conn.prepareStatement("SELECT MONTH(ngaydat) as thang, SUM(tongtien) as tong FROM donhang GROUP BY MONTH(ngaydat)");
        rs = ps.executeQuery();
        while(rs.next()){
            int m = rs.getInt("thang");
            if(m <= 6) chartData[m-1] = rs.getDouble("tong");
        }
    } catch(Exception e) { e.printStackTrace(); }

    DecimalFormat df = new DecimalFormat("#,###");
    String fHomnay   = df.format(homnay)   + " ₫";
    String fThangnay = df.format(thangnay) + " ₫";
    String fNamnay   = df.format(namnay)   + " ₫";
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Báo cáo Doanh thu — VennShop</title>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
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

/* ── LAYOUT ── */
.content {
    margin-left: 260px;
    padding: 36px 40px 60px;
    position: relative; z-index: 1;
    display: flex; flex-direction: column; gap: 22px;
}

/* ── HEADER ── */
.page-header {
    display: flex; align-items: flex-end;
    justify-content: space-between;
}
.page-title { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub   { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* Year badge */
.year-badge {
    display: inline-flex; align-items: center; gap: 8px;
    padding: 8px 20px; border-radius: 999px;
    background: rgba(255,255,255,0.05);
    border: 1px solid rgba(255,255,255,0.10);
    backdrop-filter: blur(16px);
    font-size: 13px; font-weight: 500;
    color: rgba(160,200,255,0.8);
}
.year-dot {
    width: 7px; height: 7px; border-radius: 50%;
    background: #0090ff;
    box-shadow: 0 0 8px rgba(0,144,255,0.7);
    animation: blink 2.4s ease infinite;
}
@keyframes blink {
    0%,100% { opacity:1; } 50% { opacity:0.3; }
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

/* ── STAT CARDS ── */
.stats-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 16px;
}

.stat-card {
    padding: 24px 24px 20px;
    border-radius: 20px;
    position: relative; overflow: hidden;
    transition: transform 0.25s ease;
}
.stat-card:hover { transform: translateY(-4px); }

/* top shimmer */
.stat-card::before {
    content: '';
    position: absolute; top: 0; left: 10%; right: 10%; height: 1px;
}
.stat-card.s-today::before  { background: linear-gradient(90deg, transparent, rgba(0,160,255,0.7), transparent); }
.stat-card.s-month::before  { background: linear-gradient(90deg, transparent, rgba(80,100,255,0.6), transparent); }
.stat-card.s-year::before   { background: linear-gradient(90deg, transparent, rgba(68,200,255,0.6), transparent); }

/* glow */
.stat-card::after {
    content: '';
    position: absolute; bottom: -40px; right: -20px;
    width: 110px; height: 110px; border-radius: 50%;
    filter: blur(45px); opacity: 0.15; pointer-events: none;
}
.stat-card.s-today::after { background: #0090ff; }
.stat-card.s-month::after { background: #5060ff; }
.stat-card.s-year::after  { background: #00c8ff; }

.stat-icon-wrap {
    display: flex; align-items: center; justify-content: space-between;
    margin-bottom: 18px;
}
.stat-icon {
    width: 40px; height: 40px; border-radius: 12px;
    display: flex; align-items: center; justify-content: center;
    font-size: 17px;
}
.stat-card.s-today .stat-icon { background: rgba(0,140,255,0.14); color: #60b8ff; border: 1px solid rgba(0,140,255,0.22); }
.stat-card.s-month .stat-icon { background: rgba(80,100,255,0.14); color: #9090ff; border: 1px solid rgba(80,100,255,0.22); }
.stat-card.s-year  .stat-icon { background: rgba(0,200,255,0.12);  color: #60e0ff; border: 1px solid rgba(0,200,255,0.20); }

/* trend pill */
.trend-pill {
    padding: 3px 10px; border-radius: 999px; font-size: 11px; font-weight: 500;
    background: rgba(68,221,170,0.10); border: 1px solid rgba(68,221,170,0.22); color: #6ee7b7;
}

.stat-label {
    font-size: 10.5px; font-weight: 500;
    letter-spacing: 0.08em; text-transform: uppercase;
    color: rgba(255,255,255,0.32); margin-bottom: 8px;
}
.stat-val {
    font-size: 26px; font-weight: 700; color: #fff;
    letter-spacing: -0.5px; line-height: 1.1; margin-bottom: 8px;
}
.stat-sub { font-size: 12px; color: rgba(255,255,255,0.28); }

/* highlight bar */
.stat-bar {
    margin-top: 16px; height: 2px; border-radius: 2px;
    background: rgba(255,255,255,0.06);
    overflow: hidden;
}
.stat-bar-fill { height: 100%; border-radius: 2px; }
.stat-card.s-today .stat-bar-fill { background: linear-gradient(90deg,#0090ff,#60c0ff); width: 35%; }
.stat-card.s-month .stat-bar-fill { background: linear-gradient(90deg,#5060ff,#9090ff); width: 62%; }
.stat-card.s-year  .stat-bar-fill { background: linear-gradient(90deg,#00c8ff,#60e8ff); width: 85%; }

/* ── MAIN ROW ── */
.main-row {
    display: grid;
    grid-template-columns: 1fr 1.7fr;
    gap: 18px;
    align-items: start;
}

/* ── CHART PANEL ── */
.chart-panel { padding: 24px 22px; }
.chart-panel canvas { display: block; }

.panel-header {
    display: flex; align-items: center; justify-content: space-between;
    margin-bottom: 22px;
}
.panel-title { font-size: 15px; font-weight: 600; color: rgba(255,255,255,0.88); }
.panel-badge {
    padding: 4px 13px; border-radius: 999px;
    font-size: 10px; font-weight: 600;
    letter-spacing: 0.1em; text-transform: uppercase;
    background: rgba(0,140,255,0.12); border: 1px solid rgba(0,140,255,0.22); color: #60b8ff;
}

/* Month labels under chart */
.month-totals {
    display: grid; grid-template-columns: repeat(6,1fr);
    gap: 6px; margin-top: 14px;
}
.mo-item {
    text-align: center;
    padding: 6px 4px;
    border-radius: 10px;
    background: rgba(255,255,255,0.03);
    border: 1px solid rgba(255,255,255,0.06);
}
.mo-label { font-size: 10px; color: rgba(255,255,255,0.25); margin-bottom: 2px; }
.mo-val   { font-size: 11px; font-weight: 600; color: rgba(255,255,255,0.55); }

/* ── TABLE PANEL ── */
.table-panel { padding: 24px 22px; overflow: hidden; }

table { width: 100%; border-collapse: collapse; }
thead tr {
    background: rgba(255,255,255,0.04);
    border-bottom: 1px solid rgba(255,255,255,0.07);
}
th {
    padding: 10px 12px;
    font-size: 10px; font-weight: 500;
    letter-spacing: 0.08em; text-transform: uppercase;
    color: rgba(255,255,255,0.28); text-align: left;
}
td {
    padding: 10px 12px;
    font-size: 13px;
    color: rgba(255,255,255,0.72);
    border-bottom: 1px solid rgba(255,255,255,0.04);
    vertical-align: middle;
}
tr:last-child td { border-bottom: none; }
tbody tr { transition: background 0.15s; }
tbody tr:hover { background: rgba(255,255,255,0.04); }

.order-id   { color: #60b8ff; font-weight: 600; font-size: 12.5px; }
.order-amt  { font-weight: 700; color: #fff; white-space: nowrap; }
.order-date { font-size: 11.5px; color: rgba(255,255,255,0.30); white-space: nowrap; }

.badge {
    display: inline-block; padding: 3px 11px;
    border-radius: 999px; font-size: 11px; font-weight: 500;
    white-space: nowrap;
}
.badge.ok   { background: rgba(68,221,170,0.10); color: #6ee7b7; border: 1px solid rgba(68,221,170,0.22); }
.badge.pend { background: rgba(255,190,40,0.10);  color: #fcd34d; border: 1px solid rgba(255,190,40,0.22); }
.badge.err  { background: rgba(255,80,80,0.10);   color: #ff8080; border: 1px solid rgba(255,80,80,0.22); }

/* ── SUMMARY FOOTER STRIP ── */
.summary-strip {
    padding: 16px 26px;
    border-radius: 16px;
    display: flex; align-items: center; gap: 32px;
    flex-wrap: wrap;
}
.sum-item { display: flex; flex-direction: column; gap: 2px; }
.sum-label { font-size: 10px; letter-spacing: 0.08em; text-transform: uppercase; color: rgba(255,255,255,0.28); }
.sum-val   { font-size: 15px; font-weight: 600; color: #fff; }
.sum-divider {
    width: 1px; height: 32px; flex-shrink: 0;
    background: rgba(255,255,255,0.08);
}
.sum-note {
    margin-left: auto;
    font-size: 12px; color: rgba(255,255,255,0.25);
    font-style: italic;
}

@media (max-width: 1200px) {
    .stats-grid { grid-template-columns: repeat(2,1fr); }
    .main-row   { grid-template-columns: 1fr; }
}
@media (max-width: 800px) {
    .content { margin-left: 0; padding: 24px 16px; }
    .stats-grid { grid-template-columns: 1fr; }
}
</style>
</head>

<body>
<div class="prism-accent"></div>

<div class="content">

    <!-- HEADER -->
    <div class="page-header">
    <div>
        <div class="page-title">Báo cáo doanh thu</div>
        <div class="page-sub">Thống kê theo thời gian thực · VennShop</div>
    </div>
    <div style="display: flex; gap: 10px; align-items: center;">
        <a href="exportExcel.jsp" style="text-decoration: none;">
            <div class="year-badge" style="background: rgba(34, 197, 94, 0.15); border-color: rgba(34, 197, 94, 0.3); color: #4ade80; cursor: pointer;">
                <span style="font-size: 16px;">📊</span> Xuất Excel
            </div>
        </a>
        
        <div class="year-badge">
            <div class="year-dot"></div>
            Năm <%=namHienTai%>
        </div>
    </div>
</div>

    <!-- STAT CARDS -->
    <div class="stats-grid">
        <div class="stat-card glass-card s-today">
            <div class="stat-icon-wrap">
                <div class="stat-icon">📅</div>
                <div class="trend-pill">Hôm nay</div>
            </div>
            <div class="stat-label">Doanh thu hôm nay</div>
            <div class="stat-val"><%=fHomnay%></div>
            <div class="stat-sub">Cập nhật liên tục</div>
            <div class="stat-bar"><div class="stat-bar-fill"></div></div>
        </div>

        <div class="stat-card glass-card s-month">
            <div class="stat-icon-wrap">
                <div class="stat-icon">🗓️</div>
                <div class="trend-pill">Tháng này</div>
            </div>
            <div class="stat-label">Doanh thu tháng</div>
            <div class="stat-val"><%=fThangnay%></div>
            <div class="stat-sub">Tháng hiện tại</div>
            <div class="stat-bar"><div class="stat-bar-fill"></div></div>
        </div>

        <div class="stat-card glass-card s-year">
            <div class="stat-icon-wrap">
                <div class="stat-icon">📈</div>
                <div class="trend-pill">Năm <%=namHienTai%></div>
            </div>
            <div class="stat-label">Tổng doanh thu năm</div>
            <div class="stat-val"><%=fNamnay%></div>
            <div class="stat-sub">Lũy kế từ đầu năm</div>
            <div class="stat-bar"><div class="stat-bar-fill"></div></div>
        </div>
    </div>

    <!-- MAIN ROW -->
    <div class="main-row">

        <!-- Line Chart -->
        <div class="chart-panel glass-card">
            <div class="panel-header">
                <div class="panel-title">Xu hướng 6 tháng</div>
                <div class="panel-badge">Doanh thu</div>
            </div>
            <div style="position:relative;height:170px;width:100%;overflow:hidden;">
                <canvas id="revenueChart" style="max-height:170px;"></canvas>
            </div>
            <div class="month-totals">
                <% String[] months = {"T1","T2","T3","T4","T5","T6"};
                   for(int i=0;i<6;i++) { %>
                <div class="mo-item">
                    <div class="mo-label"><%=months[i]%></div>
                    <div class="mo-val"><%=chartData[i]>=1000000 ? String.format("%.1fM",chartData[i]/1000000) : (chartData[i]>0 ? df.format(chartData[i]) : "—")%></div>
                </div>
                <% } %>
            </div>
        </div>

        <!-- Recent Orders Table -->
        <div class="table-panel glass-card">
            <div class="panel-header">
                <div class="panel-title">Đơn hàng mới nhất</div>
                <div class="panel-badge" style="background:rgba(80,100,255,0.12);border-color:rgba(80,100,255,0.22);color:#9090ff;">8 gần nhất</div>
            </div>
            <table>
                <thead>
                    <tr>
                        <th>Mã đơn</th>
                        <th>Khách hàng</th>
                        <th>Ngày đặt</th>
                        <th>Tổng tiền</th>
                        <th style="text-align:center;">Trạng thái</th>
                    </tr>
                </thead>
                <tbody>
                <%
                try {
                    ps = conn.prepareStatement(
                        "SELECT d.id, k.username as ten, d.ngaydat, d.tongtien, d.trangthai " +
                        "FROM donhang d " +
                        "JOIN taikhoan_khach k ON d.khachhang_id = k.id " +
                        "ORDER BY d.ngaydat DESC LIMIT 8"
                    );
                    rs = ps.executeQuery();
                    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM HH:mm");
                    boolean hasOrders = false;
                    while(rs.next()){
                        hasOrders = true;
                        String tt = rs.getString("trangthai");
                        String badgeCls = "ok", badgeTxt = "Hoàn thành";
                        if(tt != null){
                            String ttl = tt.toLowerCase();
                            if(ttl.contains("ch"))  { badgeCls="pend"; badgeTxt="Chờ xử lý"; }
                            else if(ttl.contains("hu")){ badgeCls="err"; badgeTxt="Đã huỷ"; }
                        }
                        Timestamp ts = rs.getTimestamp("ngaydat");
                        String dateStr = ts != null ? sdf.format(ts) : "—";
                %>
                <tr>
                    <td class="order-id">#DH<%=rs.getInt("id")%></td>
                    <td><%=rs.getString("ten")%></td>
                    <td class="order-date"><%=dateStr%></td>
                    <td class="order-amt"><%=df.format(rs.getDouble("tongtien"))%> ₫</td>
                    <td style="text-align:center;"><span class="badge <%=badgeCls%>"><%=badgeTxt%></span></td>
                </tr>
                <%
                    }
                    if(!hasOrders){
                %>
                <tr>
                    <td colspan="5">
                        <div style="text-align:center;padding:32px 20px;">
                            <div style="font-size:32px;opacity:0.3;margin-bottom:10px;">◈</div>
                            <div style="font-size:13px;color:rgba(255,255,255,0.28);">Chưa có đơn hàng nào</div>
                        </div>
                    </td>
                </tr>
                <%
                    }
                } catch(Exception e) {
                    out.println("<tr><td colspan='5' style='color:rgba(255,100,100,0.8);padding:16px 14px;'>Lỗi: "+e.getMessage()+"</td></tr>");
                } finally {
                    if(conn != null) try{ conn.close(); }catch(Exception ignored){}
                }
                %>
                </tbody>
            </table>
        </div>

    </div>

    <!-- SUMMARY STRIP -->
    <div class="summary-strip glass-card">
        <div class="sum-item">
            <div class="sum-label">Hôm nay</div>
            <div class="sum-val"><%=fHomnay%></div>
        </div>
        <div class="sum-divider"></div>
        <div class="sum-item">
            <div class="sum-label">Tháng này</div>
            <div class="sum-val"><%=fThangnay%></div>
        </div>
        <div class="sum-divider"></div>
        <div class="sum-item">
            <div class="sum-label">Năm <%=namHienTai%></div>
            <div class="sum-val"><%=fNamnay%></div>
        </div>
        <div class="sum-note">Dữ liệu chỉ tính đơn đã giao thành công</div>
    </div>

</div><!-- /.content -->

<script>
(function(){
    const ctx = document.getElementById('revenueChart').getContext('2d');
    const grad = ctx.createLinearGradient(0, 0, 0, 200);
    grad.addColorStop(0,   'rgba(0,140,255,0.28)');
    grad.addColorStop(0.7, 'rgba(0,140,255,0.05)');
    grad.addColorStop(1,   'transparent');

    new Chart(ctx, {
        type: 'line',
        data: {
            labels: ['T1','T2','T3','T4','T5','T6'],
            datasets: [{
                label: 'Doanh thu',
                data: [<%=chartData[0]%>,<%=chartData[1]%>,<%=chartData[2]%>,<%=chartData[3]%>,<%=chartData[4]%>,<%=chartData[5]%>],
                borderColor: '#0090ff',
                backgroundColor: grad,
                borderWidth: 2.5,
                tension: 0.45,
                fill: true,
                pointRadius: 5,
                pointBackgroundColor: '#000e24',
                pointBorderColor: '#0090ff',
                pointBorderWidth: 2.5,
                pointHoverRadius: 8,
                pointHoverBackgroundColor: '#0090ff',
                pointHoverBorderColor: 'rgba(255,255,255,0.35)',
                pointHoverBorderWidth: 2
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            aspectRatio: 2.6,
            plugins: {
                legend: { display: false },
                tooltip: {
                    backgroundColor: 'rgba(0,8,28,0.92)',
                    borderColor: 'rgba(0,140,255,0.28)',
                    borderWidth: 1,
                    titleColor: 'rgba(255,255,255,0.38)',
                    bodyColor: '#60b8ff',
                    bodyFont: { family: 'Outfit', size: 14, weight: '600' },
                    padding: 12,
                    cornerRadius: 12,
                    callbacks: {
                        label: v => '  ' + Number(v.raw).toLocaleString('vi-VN') + ' ₫'
                    }
                }
            },
            scales: {
                x: {
                    grid: { display: false },
                    border: { display: false },
                    ticks: { color: 'rgba(255,255,255,0.22)', font: { family:'Outfit', size: 11 } }
                },
                y: {
                    grid: { color: 'rgba(255,255,255,0.04)', lineWidth: 0.5 },
                    border: { display: false },
                    ticks: {
                        color: 'rgba(255,255,255,0.22)',
                        font: { family:'Outfit', size: 11 },
                        maxTicksLimit: 5,
                        callback: v => Number(v).toLocaleString('vi-VN')
                    }
                }
            }
        }
    });
})();
</script>

</body>
</html>
