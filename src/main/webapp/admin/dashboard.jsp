<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection, java.sql.PreparedStatement, java.sql.ResultSet, java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList, java.util.Calendar, java.util.LinkedHashMap, java.util.List, java.util.Locale, java.util.Map" %>
<%@ page import="util.DBConnection" %>
<%@ include file="menu.jsp" %>


<%
    /* ── khai báo ngày tiếng Việt ── */
  Locale viLocale = Locale.forLanguageTag("vi-VN");
    SimpleDateFormat sdfNgay = new SimpleDateFormat("EEEE, dd/MM/yyyy", viLocale);
    String ngayHomNay = sdfNgay.format(new java.util.Date());

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    int    tongSanPham   = 0;
    int    tongDonHang   = 0;
    int    tongKhachHang = 0;
    long   doanhThu      = 0;
    int    donChoXuLy    = 0;
    int    maSoHopLe     = 0;

    long[]   doanhThuThang = new long[6];
    int[]    donHangThang  = new int[6];
    String[] labelThang    = new String[6];

    List<Map<String,String>> dsDonGanDay = new ArrayList<Map<String,String>>();
    List<Map<String,String>> topSanPham  = new ArrayList<Map<String,String>>();

    SimpleDateFormat sdfDisplay = new SimpleDateFormat("dd/MM/yy HH:mm");

    try {
        conn = DBConnection.getConnection();

        ps = conn.prepareStatement("SELECT COUNT(*) FROM sanpham");
        rs = ps.executeQuery(); if(rs.next()) tongSanPham = rs.getInt(1); rs.close();

        ps = conn.prepareStatement("SELECT COUNT(*) FROM donhang");
        rs = ps.executeQuery(); if(rs.next()) tongDonHang = rs.getInt(1); rs.close();

        ps = conn.prepareStatement("SELECT COUNT(*) FROM taikhoan_khach");
        rs = ps.executeQuery(); if(rs.next()) tongKhachHang = rs.getInt(1); rs.close();

        ps = conn.prepareStatement("SELECT IFNULL(SUM(tongtien),0) FROM donhang WHERE trangthai='dagiao'");
        rs = ps.executeQuery(); if(rs.next()) doanhThu = rs.getLong(1); rs.close();

        ps = conn.prepareStatement("SELECT COUNT(*) FROM donhang WHERE trangthai='choduyet'");
        rs = ps.executeQuery(); if(rs.next()) donChoXuLy = rs.getInt(1); rs.close();

        ps = conn.prepareStatement("SELECT COUNT(*) FROM magiamgia WHERE trang_thai=1 AND ngay_het_han>NOW()");
        rs = ps.executeQuery(); if(rs.next()) maSoHopLe = rs.getInt(1); rs.close();

        Calendar cal = Calendar.getInstance();
        for(int i = 5; i >= 0; i--){
            Calendar tmp = (Calendar) cal.clone();
            tmp.add(Calendar.MONTH, -i);
            int idx = 5 - i;
            labelThang[idx] = "T." + (tmp.get(Calendar.MONTH)+1) + "/"
                            + String.valueOf(tmp.get(Calendar.YEAR)).substring(2);
        }

        ps = conn.prepareStatement(
            "SELECT YEAR(ngaydat) y, MONTH(ngaydat) m, SUM(tongtien) dt, COUNT(*) sl " +
            "FROM donhang WHERE ngaydat >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) " +
            "GROUP BY YEAR(ngaydat), MONTH(ngaydat) ORDER BY y, m");
        rs = ps.executeQuery();
        while(rs.next()){
            int yr = rs.getInt("y"), mo = rs.getInt("m");
            for(int i = 0; i < 6; i++){
                Calendar tmp = (Calendar) cal.clone();
                tmp.add(Calendar.MONTH, -(5-i));
                if(tmp.get(Calendar.YEAR)==yr && (tmp.get(Calendar.MONTH)+1)==mo){
                    doanhThuThang[i] = rs.getLong("dt");
                    donHangThang[i]  = rs.getInt("sl");
                    break;
                }
            }
        }
        rs.close();

        ps = conn.prepareStatement(
            "SELECT d.id, d.hoten, d.sdt, d.tongtien, d.trangthai, d.ngaydat, " +
            "COALESCE(t.username, t.email, d.hoten, 'Khach vang lai') AS tenkhach " +
            "FROM donhang d LEFT JOIN taikhoan_khach t ON d.khachhang_id = t.id " +
            "ORDER BY d.ngaydat DESC LIMIT 10");
        rs = ps.executeQuery();
        while(rs.next()){
            Map<String,String> row = new LinkedHashMap<String,String>();
            row.put("id",        String.valueOf(rs.getInt("id")));
            row.put("tenkhach",  rs.getString("tenkhach") != null ? rs.getString("tenkhach") : "—");
            row.put("sdt",       rs.getString("sdt")      != null ? rs.getString("sdt")      : "—");
            Timestamp ts2 = rs.getTimestamp("ngaydat");
            row.put("ngaydat",   ts2 != null ? sdfDisplay.format(ts2) : "—");
            row.put("tongtien",  String.format("%,d", rs.getLong("tongtien")));
            row.put("trangthai", rs.getString("trangthai") != null ? rs.getString("trangthai") : "choduyet");
            dsDonGanDay.add(row);
        }
        rs.close();

        ps = conn.prepareStatement(
            "SELECT sp.id, sp.tensp, sp.hinhanh, sp.gia, " +
            "SUM(ct.soluong) AS tongban, COALESCE(dm.tendanhmuc,'—') AS tendanhmuc " +
            "FROM chitietdonhang ct JOIN sanpham sp ON ct.sanpham_id=sp.id " +
            "LEFT JOIN danhmuc dm ON sp.danhmuc_id=dm.id " +
            "GROUP BY sp.id,sp.tensp,sp.hinhanh,sp.gia,dm.tendanhmuc " +
            "ORDER BY tongban DESC LIMIT 5");
        rs = ps.executeQuery();
        while(rs.next()){
            Map<String,String> sp = new LinkedHashMap<String,String>();
            sp.put("tensp",   rs.getString("tensp"));
            sp.put("hinhanh", rs.getString("hinhanh") != null ? rs.getString("hinhanh") : "");
            sp.put("gia",     String.format("%,d", rs.getLong("gia")));
            sp.put("tongban", String.valueOf(rs.getInt("tongban")));
            sp.put("danhmuc", rs.getString("tendanhmuc"));
            topSanPham.add(sp);
        }
        rs.close();

    } catch(Exception e){
        e.printStackTrace();
    } finally {
        try{ if(ps   != null) ps.close();   }catch(Exception ignored){}
        try{ if(conn != null) conn.close(); }catch(Exception ignored){}
    }

    StringBuilder jsRev = new StringBuilder("[");
    StringBuilder jsOrd = new StringBuilder("[");
    StringBuilder jsLbl = new StringBuilder("[");
    for(int i = 0; i < 6; i++){
        jsRev.append(doanhThuThang[i]).append(i<5?",":"");
        jsOrd.append(donHangThang[i]).append(i<5?",":"");
        jsLbl.append("'").append(labelThang[i]).append("'").append(i<5?",":"");
    }
    jsRev.append("]"); jsOrd.append("]"); jsLbl.append("]");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Tổng Quan Hệ Thống</title>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600&display=swap" rel="stylesheet">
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
    padding: 36px 40px 64px;
    position: relative; z-index: 1;
}

/* PAGE HEADER */
.page-header { margin-bottom: 30px; }
.page-title  { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub    { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* GLASS BASE */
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

/* STAT GRID */
.stat-grid {
    display: grid;
    grid-template-columns: repeat(6, 1fr);
    gap: 16px;
    margin-bottom: 24px;
}
.stat-card {
    padding: 22px 20px;
    border-radius: 20px;
    transition: transform 0.25s, background 0.25s, border-color 0.25s, box-shadow 0.25s;
    cursor: default;
}
.stat-card:hover { transform: translateY(-6px); background: rgba(255,255,255,0.08); }

.stat-icon {
    width: 40px; height: 40px; border-radius: 12px;
    display: flex; align-items: center; justify-content: center;
    font-size: 18px; margin-bottom: 14px;
    transition: transform 0.3s;
}
.stat-card:hover .stat-icon { transform: scale(1.1) rotate(-4deg); }

.c-blue   .stat-icon { background:rgba(0,120,255,0.14);  border:1px solid rgba(0,140,255,0.28); }
.c-indigo .stat-icon { background:rgba(80,60,220,0.14);  border:1px solid rgba(100,80,240,0.28); }
.c-sky    .stat-icon { background:rgba(0,160,255,0.13);  border:1px solid rgba(0,180,255,0.25); }
.c-teal   .stat-icon { background:rgba(0,180,160,0.13);  border:1px solid rgba(0,200,180,0.25); }
.c-green  .stat-icon { background:rgba(30,180,80,0.13);  border:1px solid rgba(40,200,90,0.25); }
.c-amber  .stat-icon { background:rgba(220,160,0,0.13);  border:1px solid rgba(240,180,0,0.25); }

.stat-label { font-size: 10px; font-weight: 500; text-transform: uppercase;
              letter-spacing: 0.09em; color: rgba(255,255,255,0.36); margin-bottom: 6px; }

.stat-val { font-size: 26px; font-weight: 600; line-height: 1; }
.c-blue   .stat-val { color: #60b0ff; }
.c-indigo .stat-val { color: #a090ff; }
.c-sky    .stat-val { color: #5ce0ff; }
.c-teal   .stat-val { color: #40d8c0; }
.c-green  .stat-val { color: #60e090; }
.c-amber  .stat-val { color: #ffcc40; }

.stat-sub { font-size: 11px; color: rgba(255,255,255,0.28); margin-top: 8px; }

.c-blue:hover   { border-color:rgba(0,140,255,0.30);  box-shadow:0 16px 40px rgba(0,100,255,0.14); }
.c-indigo:hover { border-color:rgba(100,80,240,0.30); box-shadow:0 16px 40px rgba(80,60,220,0.14); }
.c-sky:hover    { border-color:rgba(0,180,255,0.28);  box-shadow:0 16px 40px rgba(0,160,255,0.14); }
.c-teal:hover   { border-color:rgba(0,200,180,0.28);  box-shadow:0 16px 40px rgba(0,180,160,0.14); }
.c-green:hover  { border-color:rgba(40,200,90,0.28);  box-shadow:0 16px 40px rgba(30,180,80,0.14); }
.c-amber:hover  { border-color:rgba(240,180,0,0.28);  box-shadow:0 16px 40px rgba(220,160,0,0.14); }

/* CHARTS ROW */
.charts-row {
    display: grid; grid-template-columns: 1.7fr 1fr;
    gap: 18px; margin-bottom: 22px;
}
.chart-box { padding: 26px 24px; }

.section-header {
    display: flex; align-items: center; justify-content: space-between;
    margin-bottom: 20px;
}
.section-title {
    font-size: 11px; font-weight: 500;
    text-transform: uppercase; letter-spacing: 0.09em;
    color: rgba(255,255,255,0.36);
    border-left: 3px solid rgba(0,140,255,0.55);
    padding-left: 10px;
}
.section-badge {
    font-size: 11px; padding: 4px 12px; border-radius: 999px;
    background: rgba(0,100,200,0.18);
    border: 1px solid rgba(0,120,255,0.22);
    color: #90c8ff;
}

/* BOTTOM ROW */
.bottom-row {
    display: grid; grid-template-columns: 1.65fr 1fr;
    gap: 18px;
}
.table-box { padding: 26px 24px; }
.top-box   { padding: 26px 24px; }

/* TABLE */
table { width: 100%; border-collapse: collapse; }
thead tr {
    background: rgba(255,255,255,0.06);
    border-bottom: 1px solid rgba(255,255,255,0.08);
}
th {
    padding: 12px 18px; font-size: 10px; font-weight: 500;
    letter-spacing: 0.09em; text-transform: uppercase;
    color: rgba(255,255,255,0.32); text-align: left;
}
td {
    padding: 13px 18px; font-size: 13px;
    color: rgba(255,255,255,0.78);
    border-bottom: 1px solid rgba(255,255,255,0.05);
    vertical-align: middle;
}
tbody tr { transition: background 0.15s; }
tbody tr:hover { background: rgba(255,255,255,0.04); }
tbody tr:last-child td { border-bottom: none; }

.oid    { color: #60b0ff; font-weight: 600; font-size: 12px; }
.oname  { font-weight: 500; color: #fff; font-size: 13px; }
.osub   { color: rgba(255,255,255,0.35); font-size: 11px; margin-top: 2px; }
.odate  { color: rgba(255,255,255,0.38); font-size: 11px; }
.oprice { font-weight: 600; color: #90c8ff; font-size: 13px; }

/* STATUS BADGE */
.badge {
    display: inline-flex; align-items: center; gap: 5px;
    padding: 4px 11px; border-radius: 999px;
    font-size: 10px; font-weight: 600;
    text-transform: uppercase; letter-spacing: 0.06em; white-space: nowrap;
}
.b-wait   { background:rgba(255,200,0,0.10);  color:#ffcc40; border:1px solid rgba(255,200,0,0.22);  }
.b-ship   { background:rgba(0,140,255,0.12);  color:#60b0ff; border:1px solid rgba(0,140,255,0.25);  }
.b-done   { background:rgba(30,200,100,0.12); color:#60e090; border:1px solid rgba(30,200,100,0.25); }
.b-cancel { background:rgba(255,60,60,0.10);  color:#ff7070; border:1px solid rgba(255,80,80,0.22);  }

/* TOP SAN PHAM */
.top-item {
    display: flex; align-items: center; gap: 12px;
    padding: 11px 12px; border-radius: 14px;
    border: 1px solid rgba(255,255,255,0.06);
    background: rgba(255,255,255,0.025);
    transition: all 0.22s; margin-bottom: 8px; cursor: default;
}
.top-item:last-child { margin-bottom: 0; }
.top-item:hover {
    background: rgba(0,120,255,0.07);
    border-color: rgba(0,140,255,0.20);
    transform: translateX(4px);
}
.t-rank {
    width: 24px; height: 24px; border-radius: 8px; flex-shrink: 0;
    display: flex; align-items: center; justify-content: center;
    font-size: 11px; font-weight: 700;
}
.r1 { background:linear-gradient(135deg,#ffd700,#e08000); color:#000; }
.r2 { background:linear-gradient(135deg,#c0c0c0,#909090); color:#000; }
.r3 { background:linear-gradient(135deg,#cd7f32,#8b4000); color:#fff; }
.r4,.r5 { background:rgba(255,255,255,0.07); color:rgba(255,255,255,0.38); }

.t-img {
    width: 40px; height: 40px; border-radius: 10px;
    object-fit: cover; flex-shrink: 0;
    border: 1px solid rgba(255,255,255,0.10);
}
.t-img-ph {
    width: 40px; height: 40px; border-radius: 10px; flex-shrink: 0;
    background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.08);
    display: flex; align-items: center; justify-content: center;
    color: rgba(255,255,255,0.20); font-size: 14px;
}
.t-info      { flex: 1; min-width: 0; }
.t-name      { font-size: 12px; font-weight: 500; color: #fff; white-space: nowrap;
               overflow: hidden; text-overflow: ellipsis; margin-bottom: 2px; }
.t-cat       { font-size: 10px; color: rgba(255,255,255,0.32); }
.t-sold      { font-size: 14px; font-weight: 600; color: #60b0ff; text-align: right; flex-shrink: 0; }
.t-sold span { display: block; font-size: 10px; font-weight: 400; color: rgba(255,255,255,0.28); }

/* EMPTY */
.empty-state { text-align: center; padding: 40px 20px; color: rgba(255,255,255,0.26); }
.empty-state .ei { font-size: 32px; margin-bottom: 10px; opacity: 0.4; }
.empty-state p   { font-size: 13px; }

/* RESPONSIVE */
@media(max-width:1400px){ .stat-grid{ grid-template-columns:repeat(3,1fr); } }
@media(max-width:1100px){
    .charts-row,.bottom-row{ grid-template-columns:1fr; }
    .content{ margin-left:0; padding:20px 18px 56px; }
}
@media(max-width:640px){ .stat-grid{ grid-template-columns:repeat(2,1fr); } }

/* FADE IN */
@keyframes fadeUp{ from{opacity:0;transform:translateY(22px)} to{opacity:1;transform:translateY(0)} }
.stat-card:nth-child(1){animation:fadeUp .45s .04s ease both}
.stat-card:nth-child(2){animation:fadeUp .45s .08s ease both}
.stat-card:nth-child(3){animation:fadeUp .45s .12s ease both}
.stat-card:nth-child(4){animation:fadeUp .45s .16s ease both}
.stat-card:nth-child(5){animation:fadeUp .45s .20s ease both}
.stat-card:nth-child(6){animation:fadeUp .45s .24s ease both}
.chart-box { animation:fadeUp .45s .32s ease both; }
.table-box,.top-box { animation:fadeUp .45s .42s ease both; }
</style>
</head>

<body>
<div class="prism-accent"></div>

<div class="content">

    <!-- PAGE HEADER -->
    <div class="page-header">
        <div class="page-title">Tong quan he thong</div>
        <div class="page-sub">Xin chao, Admin &nbsp;&middot;&nbsp; <%=ngayHomNay%></div>
    </div>

    <!-- 6 STAT CARDS -->
    <div class="stat-grid">

        <div class="stat-card glass-card c-blue">
            <div class="stat-icon">📦</div>
            <div class="stat-label">San pham</div>
            <div class="stat-val"><%=tongSanPham%></div>
            <div class="stat-sub">Dang kinh doanh</div>
        </div>

        <div class="stat-card glass-card c-indigo">
            <div class="stat-icon">🛍️</div>
            <div class="stat-label">Tong don hang</div>
            <div class="stat-val"><%=tongDonHang%></div>
            <div class="stat-sub">Tat ca trang thai</div>
        </div>

        <div class="stat-card glass-card c-sky">
            <div class="stat-icon">👥</div>
            <div class="stat-label">Khach hang</div>
            <div class="stat-val"><%=tongKhachHang%></div>
            <div class="stat-sub">Da dang ky</div>
        </div>

        <div class="stat-card glass-card c-teal">
            <div class="stat-icon">💰</div>
            <div class="stat-label">Doanh thu</div>
            <div class="stat-val" style="font-size:18px;"><%=String.format("%,d",doanhThu)%> d</div>
            <div class="stat-sub">Chi don da giao</div>
        </div>

        <div class="stat-card glass-card c-green">
            <div class="stat-icon">⏳</div>
            <div class="stat-label">Cho duyet</div>
            <div class="stat-val"><%=donChoXuLy%></div>
            <div class="stat-sub">Can xu ly ngay</div>
        </div>

        <div class="stat-card glass-card c-amber">
            <div class="stat-icon">🏷️</div>
            <div class="stat-label">Ma giam gia</div>
            <div class="stat-val"><%=maSoHopLe%></div>
            <div class="stat-sub">Con hieu luc</div>
        </div>

    </div>

    <!-- BIEU DO -->
    <div class="charts-row">
        <div class="chart-box glass-card">
            <div class="section-header">
                <div class="section-title">Doanh thu theo thang</div>
                <span class="section-badge">6 thang gan nhat</span>
            </div>
            <canvas id="revenueChart" height="105"></canvas>
        </div>
        <div class="chart-box glass-card">
            <div class="section-header">
                <div class="section-title">So luong don hang</div>
                <span class="section-badge">6 thang</span>
            </div>
            <canvas id="orderChart" height="105"></canvas>
        </div>
    </div>

    <!-- HANG DUOI -->
    <div class="bottom-row">

        <div class="table-box glass-card">
            <div class="section-header" style="margin-bottom:18px;">
                <div class="section-title">Don hang gan day</div>
                <span class="section-badge">10 don moi nhat</span>
            </div>
            <table>
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Khach hang</th>
                        <th>Ngay dat</th>
                        <th>Tong tien</th>
                        <th>Trang thai</th>
                    </tr>
                </thead>
                <tbody>
                <%
                if(dsDonGanDay.isEmpty()){
                %>
                <tr><td colspan="5">
                    <div class="empty-state">
                        <div class="ei">&#9672;</div>
                        <p>Chua co don hang nao</p>
                    </div>
                </td></tr>
                <%
                } else {
                    for(Map<String,String> row : dsDonGanDay){
                        String tt = row.get("trangthai");
                        String bCls, bLbl;
                        if("dangiao".equals(tt))     { bCls="b-ship";   bLbl="Dang giao"; }
                        else if("dagiao".equals(tt)) { bCls="b-done";   bLbl="Da giao";   }
                        else if("huy".equals(tt))    { bCls="b-cancel"; bLbl="Da huy";    }
                        else                         { bCls="b-wait";   bLbl="Cho duyet"; }
                %>
                <tr>
                    <td><span class="oid">#<%=row.get("id")%></span></td>
                    <td>
                        <div class="oname"><%=row.get("tenkhach")%></div>
                        <div class="osub"><%=row.get("sdt")%></div>
                    </td>
                    <td><span class="odate"><%=row.get("ngaydat")%></span></td>
                    <td><span class="oprice"><%=row.get("tongtien")%> d</span></td>
                    <td><span class="badge <%=bCls%>"><%=bLbl%></span></td>
                </tr>
                <%  } } %>
                </tbody>
            </table>
        </div>

        <div class="top-box glass-card">
            <div class="section-header" style="margin-bottom:18px;">
                <div class="section-title">Top san pham ban chay</div>
            </div>
            <%
            if(topSanPham.isEmpty()){
            %>
            <div class="empty-state">
                <div class="ei">&#9672;</div>
                <p>Chua co du lieu ban hang</p>
            </div>
            <%
            } else {
                int rank = 1;
                for(Map<String,String> sp : topSanPham){
                    String rc = rank==1?"r1":rank==2?"r2":rank==3?"r3":"r4";
                    String img = sp.get("hinhanh");
            %>
            <div class="top-item">
                <div class="t-rank <%=rc%>"><%=rank%></div>
                <%if(img!=null&&!img.isEmpty()){%>
                    <img class="t-img"
                         src="<%=request.getContextPath()%>/images/<%=img%>"
                         alt="<%=sp.get("tensp")%>"
                         onerror="this.style.display='none';this.nextElementSibling.style.display='flex'">
                    <div class="t-img-ph" style="display:none">&#9672;</div>
                <%}else{%>
                    <div class="t-img-ph">&#9672;</div>
                <%}%>
                <div class="t-info">
                    <div class="t-name"><%=sp.get("tensp")%></div>
                    <div class="t-cat"><%=sp.get("danhmuc")%> &middot; <%=sp.get("gia")%>d</div>
                </div>
                <div class="t-sold">
                    <%=sp.get("tongban")%>
                    <span>da ban</span>
                </div>
            </div>
            <%      rank++; } } %>
        </div>

    </div>

</div><!-- /.content -->

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
var dataRevenue = <%=jsRev%>;
var dataOrders  = <%=jsOrd%>;
var labels      = <%=jsLbl%>;

var baseOpts = {
    responsive: true,
    plugins: {
        legend: { display: false },
        tooltip: {
            backgroundColor: 'rgba(0,10,30,0.92)',
            borderColor: 'rgba(0,140,255,0.35)', borderWidth: 1,
            titleColor: '#90c8ff', bodyColor: 'rgba(255,255,255,0.75)',
            padding: 12, cornerRadius: 10,
            callbacks: {
                label: function(ctx) {
                    return ' ' + Number(ctx.raw).toLocaleString('vi-VN') +
                           (ctx.chart.canvas.id === 'revenueChart' ? ' d' : ' don');
                }
            }
        }
    },
    scales: {
        x: {
            grid: { display: false },
            ticks: { color: 'rgba(255,255,255,0.35)', font: { family: 'Outfit', size: 11 } }
        },
        y: {
            grid: { color: 'rgba(255,255,255,0.05)' },
            ticks: { color: 'rgba(255,255,255,0.35)', font: { family: 'Outfit', size: 11 } }
        }
    }
};

new Chart(document.getElementById('revenueChart'), {
    type: 'line',
    data: {
        labels: labels,
        datasets: [{
            data: dataRevenue,
            borderColor: '#60b0ff',
            backgroundColor: function(ctx) {
                var g = ctx.chart.ctx.createLinearGradient(0, 0, 0, 240);
                g.addColorStop(0, 'rgba(0,120,255,0.28)');
                g.addColorStop(1, 'rgba(0,120,255,0.01)');
                return g;
            },
            borderWidth: 2.5, tension: 0.42, fill: true,
            pointBackgroundColor: '#60b0ff',
            pointBorderColor: '#000d1f', pointBorderWidth: 2,
            pointRadius: 4, pointHoverRadius: 7,
            pointHoverBackgroundColor: '#fff',
            pointHoverBorderColor: '#60b0ff', pointHoverBorderWidth: 2
        }]
    },
    options: baseOpts
});

new Chart(document.getElementById('orderChart'), {
    type: 'bar',
    data: {
        labels: labels,
        datasets: [{
            data: dataOrders,
            backgroundColor: function(ctx) {
                var g = ctx.chart.ctx.createLinearGradient(0, 0, 0, 200);
                g.addColorStop(0, 'rgba(0,140,255,0.80)');
                g.addColorStop(1, 'rgba(0,60,200,0.40)');
                return g;
            },
            borderRadius: 8, borderSkipped: false,
            hoverBackgroundColor: 'rgba(0,160,255,0.90)'
        }]
    },
    options: baseOpts
});
</script>

</body>
</html>
