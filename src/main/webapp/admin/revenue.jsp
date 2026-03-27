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
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Báo cáo Doanh thu</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --c:     #00f0ff;
            --cp:    #bd00ff;
            --cg:    #00ff96;
            --bg:    #07090d;
            --sidebar-w: 280px;
        }

        body {
            background: var(--bg);
            background-image:
                radial-gradient(ellipse 60% 50% at 10% 0%,  rgba(0,240,255,0.07) 0%, transparent 70%),
                radial-gradient(ellipse 50% 60% at 90% 100%, rgba(189,0,255,0.06) 0%, transparent 70%);
            font-family: 'Plus Jakarta Sans', sans-serif;
            color: #fff;
            min-height: 100vh;
        }

        /* ─── AMBIENT BLOBS ─── */
        .blob {
            position: fixed;
            border-radius: 50%;
            filter: blur(90px);
            pointer-events: none;
            z-index: 0;
            animation: drift 14s ease-in-out infinite alternate;
        }
        .blob1 { width:500px; height:500px; background:rgba(0,240,255,0.06);  top:-120px;   left:-120px;   animation-delay:0s; }
        .blob2 { width:400px; height:400px; background:rgba(189,0,255,0.05); bottom:0;      right:-80px;   animation-delay:-5s; }
        .blob3 { width:280px; height:280px; background:rgba(0,240,255,0.04); bottom:200px;  left:300px;    animation-delay:-9s; }
        @keyframes drift {
            from { transform: translate(0,0) scale(1); }
            to   { transform: translate(30px,20px) scale(1.08); }
        }

        /* ─── LAYOUT ─── */
        .dashboard {
            position: relative;
            z-index: 1;
            margin-left: var(--sidebar-w);
            padding: 44px 40px;
            display: flex;
            flex-direction: column;
            gap: 24px;
        }

        /* ─── PAGE TITLE ─── */
        .page-title {
            font-size: 28px;
            font-weight: 300;
            letter-spacing: -0.5px;
            margin-bottom: 8px;
        }
        .page-title b {
            font-weight: 700;
            color: var(--c);
            text-shadow: 0 0 22px rgba(0,240,255,0.55);
        }

        /* ─── LIQUID GLASS BASE ─── */
        .lg {
            background: linear-gradient(
                135deg,
                rgba(255,255,255,0.07) 0%,
                rgba(255,255,255,0.02) 60%,
                rgba(255,255,255,0.04) 100%
            );
            backdrop-filter: blur(36px) saturate(180%) brightness(1.08);
            -webkit-backdrop-filter: blur(36px) saturate(180%) brightness(1.08);
            border-radius: 28px;
            border: 1px solid rgba(255,255,255,0.13);
            box-shadow:
                inset 0  1px 0   rgba(255,255,255,0.20),
                inset 0 -1px 0   rgba(255,255,255,0.04),
                inset  1px 0 0   rgba(255,255,255,0.08),
                inset -1px 0 0   rgba(255,255,255,0.03),
                0  20px 60px rgba(0,0,0,0.45),
                0   4px 16px rgba(0,0,0,0.30);
            position: relative;
            overflow: hidden;
            transition: transform 0.45s cubic-bezier(0.175,0.885,0.32,1.275),
                        box-shadow 0.45s ease;
        }

        /* Specular top-left highlight */
        .lg::before {
            content: '';
            position: absolute; inset: 0;
            background: linear-gradient(155deg,
                rgba(255,255,255,0.16) 0%,
                rgba(255,255,255,0.04) 30%,
                transparent 55%);
            border-radius: inherit;
            pointer-events: none;
            z-index: 0;
        }

        /* Refraction glow bottom */
        .lg::after {
            content: '';
            position: absolute; bottom: 0; left: 0; right: 0; height: 38%;
            background: linear-gradient(to top, rgba(0,240,255,0.035), transparent);
            border-radius: 0 0 28px 28px;
            pointer-events: none;
            z-index: 0;
        }

        .lg > * { position: relative; z-index: 1; }

        /* Cyan-accent variant */
        .lg.accent-cyan {
            border-color: rgba(0,240,255,0.22);
            box-shadow:
                inset 0  1px 0   rgba(255,255,255,0.22),
                inset 0 -1px 0   rgba(255,255,255,0.04),
                0  20px 60px rgba(0,0,0,0.45),
                0   0   0  1px rgba(0,240,255,0.10),
                0   0  35px rgba(0,240,255,0.05);
        }
        .lg.accent-cyan::after {
            background: linear-gradient(to top, rgba(0,240,255,0.06), transparent);
        }

        /* Purple-accent variant */
        .lg.accent-purple {
            border-color: rgba(189,0,255,0.22);
            box-shadow:
                inset 0  1px 0   rgba(255,255,255,0.22),
                inset 0 -1px 0   rgba(255,255,255,0.04),
                0  20px 60px rgba(0,0,0,0.45),
                0   0   0  1px rgba(189,0,255,0.10),
                0   0  35px rgba(189,0,255,0.05);
        }
        .lg.accent-purple::after {
            background: linear-gradient(to top, rgba(189,0,255,0.05), transparent);
        }

        /* ─── STAT CARDS ─── */
        .stats { display: grid; grid-template-columns: repeat(3,1fr); gap: 20px; }

        .stat { padding: 28px 30px; }

        .stat-label {
            font-size: 11px;
            color: rgba(255,255,255,0.42);
            text-transform: uppercase;
            letter-spacing: 1.3px;
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 14px;
        }
        .stat-icon {
            width: 30px; height: 30px;
            border-radius: 9px;
            display: flex; align-items: center; justify-content: center;
            font-size: 13px;
        }
        .stat-icon.ci { background: rgba(0,240,255,0.12);  color: var(--c);  }
        .stat-icon.pi { background: rgba(189,0,255,0.12); color: var(--cp); }
        .stat-icon.gi { background: rgba(0,255,150,0.10);  color: var(--cg); }

        .stat-val {
            font-size: 27px;
            font-weight: 700;
            letter-spacing: -1px;
            line-height: 1;
        }
        .stat-val.cv { color: #fff;        text-shadow: 0 0 28px rgba(0,240,255,0.30); }
        .stat-val.pv { color: var(--cp);   text-shadow: 0 0 28px rgba(189,0,255,0.35); }
        .stat-val.gv { color: var(--cg);   text-shadow: 0 0 28px rgba(0,255,150,0.30); }

        .stat-sub {
            font-size: 12px;
            color: rgba(255,255,255,0.28);
            margin-top: 8px;
        }

        /* ─── MAIN ROW ─── */
        .main-row { display: grid; grid-template-columns: 1fr 1.65fr; gap: 20px; }

        /* ─── BOX HEADER ─── */
        .box-head {
            font-size: 13px;
            font-weight: 600;
            color: rgba(255,255,255,0.88);
            letter-spacing: 0.2px;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .box-head .dot {
            width: 7px; height: 7px;
            border-radius: 50%;
            flex-shrink: 0;
        }
        .dot-c  { background: var(--c);  box-shadow: 0 0 10px var(--c);  }
        .dot-p  { background: var(--cp); box-shadow: 0 0 10px var(--cp); }

        /* ─── CHART BOX ─── */
        .chart-box { padding: 28px; }
        #revenueChart { width: 100% !important; height: 190px !important; }

        /* ─── TABLE BOX ─── */
        .table-box { padding: 28px; }

        table { width: 100%; border-collapse: collapse; }
        thead th {
            font-size: 10px;
            color: rgba(255,255,255,0.28);
            text-transform: uppercase;
            letter-spacing: 1.1px;
            padding: 0 10px 12px;
            text-align: left;
            font-weight: 500;
        }
        tbody tr { transition: background 0.18s; }
        tbody tr:hover td { background: rgba(255,255,255,0.04); }
        tbody td {
            padding: 10px 10px;
            font-size: 13px;
            color: rgba(255,255,255,0.78);
            border-top: 1px solid rgba(255,255,255,0.05);
        }
        .order-id  { color: var(--c); font-weight: 600; font-size: 12px; }
        .order-amt { font-weight: 700; color: #fff; white-space: nowrap; }
        .order-date{ font-size: 11px; color: rgba(255,255,255,0.33); white-space: nowrap; }
        .badge {
            display: inline-block;
            padding: 3px 9px;
            border-radius: 20px;
            font-size: 10px;
            font-weight: 600;
            white-space: nowrap;
        }
        .badge.ok   { background: rgba(0,255,150,0.10); color: var(--cg); border: 1px solid rgba(0,255,150,0.22); }
        .badge.pend { background: rgba(250,180,0,0.10); color: #fab400;   border: 1px solid rgba(250,180,0,0.22); }
        .badge.err  { background: rgba(255,60,60,0.10); color: #ff6060;   border: 1px solid rgba(255,60,60,0.22); }

        /* ─── RESPONSIVE ─── */
        @media (max-width: 1100px) {
            .dashboard { margin-left: 0; padding: 28px 20px; }
            .stats { grid-template-columns: 1fr; }
            .main-row { grid-template-columns: 1fr; }
        }
        @media (max-width: 640px) {
            .stats { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

<!-- Ambient blobs -->
<div class="blob blob1"></div>
<div class="blob blob2"></div>
<div class="blob blob3"></div>

<div class="dashboard">

    <div class="page-title">Báo cáo <b>Doanh thu</b></div>

    <!-- ── STATS ROW ── -->
    <div class="stats">

        <div class="lg stat accent-cyan">
            <div class="stat-label">
                <div class="stat-icon ci"><i class="fas fa-calendar-day"></i></div>
                Hôm nay
            </div>
            <div class="stat-val cv"><%=String.format("%,.0f", homnay)%> đ</div>
            <div class="stat-sub">Cập nhật theo thời gian thực</div>
        </div>

        <div class="lg stat accent-purple">
            <div class="stat-label">
                <div class="stat-icon pi"><i class="fas fa-calendar-alt"></i></div>
                Tháng này
            </div>
            <div class="stat-val pv"><%=String.format("%,.0f", thangnay)%> đ</div>
            <div class="stat-sub">Tháng hiện tại</div>
        </div>

        <div class="lg stat">
            <div class="stat-label">
                <div class="stat-icon gi"><i class="fas fa-chart-line"></i></div>
                Năm nay
            </div>
            <div class="stat-val gv"><%=String.format("%,.0f", namnay)%> đ</div>
            <div class="stat-sub">Tổng lũy kế <%= java.util.Calendar.getInstance().get(java.util.Calendar.YEAR) %></div>
        </div>

    </div>

    <!-- ── MAIN ROW ── -->
    <div class="main-row">

        <!-- Chart -->
        <div class="lg chart-box">
            <div class="box-head"><span class="dot dot-c"></span>Xu hướng 6 tháng</div>
            <canvas id="revenueChart"></canvas>
        </div>

        <!-- Table -->
        <div class="lg table-box">
            <div class="box-head"><span class="dot dot-p"></span>Đơn hàng mới nhất</div>
            <table>
                <thead>
                    <tr>
                        <th>Mã đơn</th>
                        <th>Khách hàng</th>
                        <th>Ngày đặt</th>
                        <th>Tổng tiền</th>
                        <th>Trạng thái</th>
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
                        while(rs.next()){
                            String tt = rs.getString("trangthai");
                            String badgeCls = "ok";
                            String badgeTxt = "Hoàn thành";
                            if(tt != null){
                                if(tt.toLowerCase().contains("ch")) { badgeCls="pend"; badgeTxt="Chờ xử lý"; }
                                else if(tt.toLowerCase().contains("hu")) { badgeCls="err"; badgeTxt="Đã huỷ"; }
                            }
                %>
                    <tr>
                        <td class="order-id">#DH<%=rs.getInt("id")%></td>
                        <td><%=rs.getString("ten")%></td>
                        <td class="order-date">
                            <%
                                java.sql.Timestamp ts = rs.getTimestamp("ngaydat");
                                if(ts != null){
                                    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("dd/MM HH:mm");
                                    out.print(sdf.format(ts));
                                }
                            %>
                        </td>
                        <td class="order-amt"><%=String.format("%,.0f", rs.getDouble("tongtien"))%> đ</td>
                        <td><span class="badge <%=badgeCls%>"><%=badgeTxt%></span></td>
                    </tr>
                <%
                        }
                    } catch(Exception e) {
                        out.println("<tr><td colspan='5' style='color:rgba(255,60,60,0.8);padding:16px'>Lỗi: " + e.getMessage() + "</td></tr>");
                    } finally {
                        if(conn != null) try{ conn.close(); }catch(Exception ignored){}
                    }
                %>
                </tbody>
            </table>
        </div>

    </div>
</div>

<!-- Chart.js -->
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
<script>
(function(){
    const ctx = document.getElementById('revenueChart').getContext('2d');

    const gradFill = ctx.createLinearGradient(0, 0, 0, 190);
    gradFill.addColorStop(0, 'rgba(0,240,255,0.20)');
    gradFill.addColorStop(1, 'rgba(0,240,255,0.00)');

    new Chart(ctx, {
        type: 'line',
        data: {
            labels: ['T1','T2','T3','T4','T5','T6'],
            datasets: [{
                label: 'Doanh thu',
                data: [
                    <%=chartData[0]%>,
                    <%=chartData[1]%>,
                    <%=chartData[2]%>,
                    <%=chartData[3]%>,
                    <%=chartData[4]%>,
                    <%=chartData[5]%>
                ],
                borderColor: '#00f0ff',
                backgroundColor: gradFill,
                borderWidth: 2.5,
                tension: 0.45,
                fill: true,
                pointRadius: 5,
                pointBackgroundColor: '#00f0ff',
                pointBorderColor: 'rgba(0,0,0,0.5)',
                pointBorderWidth: 1.5,
                pointHoverRadius: 7,
                pointHoverBackgroundColor: '#fff',
                pointHoverBorderColor: '#00f0ff',
                pointHoverBorderWidth: 2
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: {
                    backgroundColor: 'rgba(7,9,13,0.88)',
                    borderColor: 'rgba(0,240,255,0.30)',
                    borderWidth: 1,
                    titleColor: 'rgba(255,255,255,0.50)',
                    bodyColor: '#00f0ff',
                    bodyFont: { weight: '700', size: 15 },
                    padding: 12,
                    cornerRadius: 12,
                    callbacks: {
                        label: function(v){ return '  ' + Number(v.raw).toLocaleString('vi-VN') + ' đ'; }
                    }
                }
            },
            scales: {
                x: {
                    grid: { display: false },
                    ticks: { color: 'rgba(255,255,255,0.25)', font: { size: 11 } },
                    border: { display: false }
                },
                y: {
                    grid: { color: 'rgba(255,255,255,0.05)', lineWidth: 0.5 },
                    ticks: {
                        color: 'rgba(255,255,255,0.25)',
                        font: { size: 11 },
                        callback: function(v){ return Number(v).toLocaleString('vi-VN'); }
                    },
                    border: { display: false }
                }
            }
        }
    });

    /* ── Liquid glass tilt on hover ── */
    document.querySelectorAll('.lg').forEach(function(card){
        card.addEventListener('mousemove', function(e){
            var r = card.getBoundingClientRect();
            var x = (e.clientX - r.left) / r.width  - 0.5;
            var y = (e.clientY - r.top)  / r.height - 0.5;
            card.style.transform = 'perspective(900px) rotateY('+( x*6)+'deg) rotateX('+(-y*6)+'deg) translateY(-5px)';
            card.style.transition = 'transform 0.06s linear';
            card.style.boxShadow = [
                'inset 0 1px 0 rgba(255,255,255,0.24)',
                'inset 0 -1px 0 rgba(255,255,255,0.04)',
                'inset '+(-x*8)+'px '+(-y*8)+'px 24px rgba(255,255,255,0.03)',
                '0 28px 70px rgba(0,0,0,0.55)',
                '0 0 40px rgba(0,240,255,0.04)'
            ].join(',');
        });
        card.addEventListener('mouseleave', function(){
            card.style.transform = 'perspective(900px) rotateY(0) rotateX(0) translateY(0)';
            card.style.transition = 'transform 0.5s cubic-bezier(0.175,0.885,0.32,1.275), box-shadow 0.5s ease';
            card.style.boxShadow = '';
        });
    });
})();
</script>

</body>
</html>
