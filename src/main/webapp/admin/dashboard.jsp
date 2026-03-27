<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="menu.jsp" %>
<%@ page import="java.sql.*, java.text.SimpleDateFormat, java.util.*, util.DBConnection" %>

<%
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    int    tongSanPham   = 0;
    int    tongDonHang   = 0;
    int    tongKhachHang = 0;
    long   doanhThu      = 0;
    int    donChoXuLy    = 0;
    int    maSoHopLe     = 0;

    long[] doanhThuThang = new long[6];
    int[]  donHangThang  = new int[6];
    String[] labelThang  = new String[6];

    List<Map<String,String>> dsDonGanDay = new ArrayList<>();
    List<Map<String,String>> topSanPham  = new ArrayList<>();

    SimpleDateFormat sdfDisplay = new SimpleDateFormat("dd/MM/yy HH:mm");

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

        // 3. Tổng khách hàng
        ps = conn.prepareStatement("SELECT COUNT(*) FROM taikhoan_khach");
        rs = ps.executeQuery();
        if(rs.next()) tongKhachHang = rs.getInt(1);

        // 4. Doanh thu (đơn đã giao)
        ps = conn.prepareStatement("SELECT IFNULL(SUM(tongtien),0) FROM donhang WHERE trangthai='dagiao'");
        rs = ps.executeQuery();
        if(rs.next()) doanhThu = rs.getLong(1);

        // 5. Đơn chờ duyệt
        ps = conn.prepareStatement("SELECT COUNT(*) FROM donhang WHERE trangthai='choduyet'");
        rs = ps.executeQuery();
        if(rs.next()) donChoXuLy = rs.getInt(1);

        // 6. Mã giảm giá còn hiệu lực
        ps = conn.prepareStatement("SELECT COUNT(*) FROM magiamgia WHERE trang_thai=1 AND ngay_het_han>NOW()");
        rs = ps.executeQuery();
        if(rs.next()) maSoHopLe = rs.getInt(1);

        // 7. Biểu đồ 6 tháng gần nhất
        Calendar cal = Calendar.getInstance();
        for(int i = 5; i >= 0; i--){
            Calendar tmp = (Calendar) cal.clone();
            tmp.add(Calendar.MONTH, -i);
            int idx = 5 - i;
            labelThang[idx] = "T." + (tmp.get(Calendar.MONTH)+1) + "/"
                            + String.valueOf(tmp.get(Calendar.YEAR)).substring(2);
        }
        String sqlStats =
            "SELECT YEAR(ngaydat) y, MONTH(ngaydat) m, " +
            "SUM(tongtien) dt, COUNT(*) sl " +
            "FROM donhang " +
            "WHERE ngaydat >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) " +
            "GROUP BY YEAR(ngaydat), MONTH(ngaydat) ORDER BY y, m";
        ps = conn.prepareStatement(sqlStats);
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

        // 8. Đơn hàng gần đây (10 đơn)
        String sqlRecent =
            "SELECT d.id, d.hoten, d.sdt, d.tongtien, d.trangthai, d.ngaydat, " +
            "COALESCE(t.username, t.email, d.hoten, 'Khách vãng lai') AS tenkhach " +
            "FROM donhang d " +
            "LEFT JOIN taikhoan_khach t ON d.khachhang_id = t.id " +
            "ORDER BY d.ngaydat DESC LIMIT 10";
        ps = conn.prepareStatement(sqlRecent);
        rs = ps.executeQuery();
        while(rs.next()){
            Map<String,String> row = new LinkedHashMap<>();
            row.put("id",       String.valueOf(rs.getInt("id")));
            row.put("tenkhach", rs.getString("tenkhach") != null ? rs.getString("tenkhach") : "—");
            row.put("sdt",      rs.getString("sdt")      != null ? rs.getString("sdt")      : "—");
            Timestamp ts2 = rs.getTimestamp("ngaydat");
            row.put("ngaydat",  ts2 != null ? sdfDisplay.format(ts2) : "—");
            row.put("tongtien", String.format("%,d", rs.getLong("tongtien")));
            row.put("trangthai",rs.getString("trangthai") != null ? rs.getString("trangthai") : "choduyet");
            dsDonGanDay.add(row);
        }

        // 9. Top 5 sản phẩm bán chạy
        String sqlTop =
            "SELECT sp.id, sp.tensp, sp.hinhanh, sp.gia, " +
            "SUM(ct.soluong) AS tongban, " +
            "COALESCE(dm.tendanhmuc,'—') AS tendanhmuc " +
            "FROM chitietdonhang ct " +
            "JOIN sanpham sp ON ct.sanpham_id = sp.id " +
            "LEFT JOIN danhmuc dm ON sp.danhmuc_id = dm.id " +
            "GROUP BY sp.id, sp.tensp, sp.hinhanh, sp.gia, dm.tendanhmuc " +
            "ORDER BY tongban DESC LIMIT 5";
        ps = conn.prepareStatement(sqlTop);
        rs = ps.executeQuery();
        while(rs.next()){
            Map<String,String> sp = new LinkedHashMap<>();
            sp.put("tensp",   rs.getString("tensp"));
            sp.put("hinhanh", rs.getString("hinhanh") != null ? rs.getString("hinhanh") : "");
            sp.put("gia",     String.format("%,d", rs.getLong("gia")));
            sp.put("tongban", String.valueOf(rs.getInt("tongban")));
            sp.put("danhmuc", rs.getString("tendanhmuc"));
            topSanPham.add(sp);
        }

    } catch(Exception e){
        e.printStackTrace();
    } finally {
        try{ if(rs   != null) rs.close();   }catch(Exception ignored){}
        try{ if(ps   != null) ps.close();   }catch(Exception ignored){}
        try{ if(conn != null) conn.close(); }catch(Exception ignored){}
    }

    // Chuỗi JS cho biểu đồ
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
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<style>
@import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800;900&display=swap');

:root{
    --cyan:#00f0ff; --purple:#ad00ff; --red:#ff0055;
    --orange:#ff7e5f; --green:#00ff88; --gold:#ffd700;
    --bg:#061f25;
    --gbg:rgba(255,255,255,0.03);
    --gbord:rgba(255,255,255,0.08);
    --glight:rgba(255,255,255,0.35);
}
*{ margin:0; padding:0; box-sizing:border-box;
   scrollbar-width:none!important; -webkit-tap-highlight-color:transparent; }
*::-webkit-scrollbar{ display:none!important; }

body{
    background:var(--bg);
    font-family:'Plus Jakarta Sans',sans-serif;
    color:#fff; min-height:100vh; overflow-x:hidden;
}
body::before{
    content:''; position:fixed; top:-20%; right:-15%;
    width:650px; height:650px;
    background:radial-gradient(circle,rgba(0,240,255,0.07) 0%,transparent 65%);
    pointer-events:none; z-index:0;
    animation:orb 9s ease-in-out infinite alternate;
}
body::after{
    content:''; position:fixed; bottom:-20%; left:-10%;
    width:550px; height:550px;
    background:radial-gradient(circle,rgba(173,0,255,0.06) 0%,transparent 65%);
    pointer-events:none; z-index:0;
    animation:orb 12s ease-in-out infinite alternate-reverse;
}
@keyframes orb{
    from{ transform:translate(0,0) scale(1); }
    to  { transform:translate(25px,20px) scale(1.08); }
}

.content{
    margin-left:280px; padding:45px 45px 80px;
    min-height:100vh; position:relative; z-index:1;
}

/* ── GLASS BASE ── */
.glass{
    background:var(--gbg);
    backdrop-filter:blur(22px); -webkit-backdrop-filter:blur(22px);
    border:1px solid var(--gbord);
    border-top:1px solid var(--glight);
    border-left:1px solid var(--glight);
    box-shadow:0 20px 50px rgba(0,0,0,0.3),
               inset 0 0 20px rgba(255,255,255,0.04);
}

/* ── PAGE HEADER ── */
.page-header{ display:flex; align-items:center; gap:18px; margin-bottom:40px; }
.ph-icon{
    width:54px; height:54px; border-radius:17px; flex-shrink:0;
    background:rgba(0,240,255,0.1); border:1px solid rgba(0,240,255,0.4);
    display:flex; align-items:center; justify-content:center;
    font-size:22px; color:var(--cyan);
    box-shadow:0 0 20px rgba(0,240,255,0.2);
}
.ph-text h2{
    font-size:25px; font-weight:900; text-transform:uppercase; letter-spacing:2px;
    background:linear-gradient(to right,#fff 30%,var(--cyan));
    background-clip:text; -webkit-background-clip:text; -webkit-text-fill-color:transparent;
    border-left:5px solid var(--cyan); padding-left:15px;
}
.ph-text p{ font-size:12px; color:rgba(255,255,255,0.38); padding-left:20px; margin-top:4px; }

/* ── STAT GRID ── */
.stat-grid{
    display:grid; grid-template-columns:repeat(6,1fr);
    gap:18px; margin-bottom:30px;
}
.stat-card{
    padding:24px 20px; border-radius:22px;
    position:relative; overflow:hidden; cursor:default;
    transition:all 0.4s cubic-bezier(0.175,0.885,0.32,1.275);
}
.stat-card::before{
    content:''; position:absolute; top:0; left:-150%;
    width:50%; height:100%;
    background:linear-gradient(to right,transparent,rgba(255,255,255,0.07),transparent);
    transform:skewX(-20deg); transition:0.65s; pointer-events:none;
}
.stat-card:hover::before{ left:160%; }
.stat-card:hover{ transform:translateY(-9px); background:rgba(255,255,255,0.07); }

/* hover glow per color */
.card-cyan:hover  { border-color:var(--cyan);   box-shadow:0 18px 40px rgba(0,240,255,0.18); }
.card-purple:hover{ border-color:var(--purple);  box-shadow:0 18px 40px rgba(173,0,255,0.18); }
.card-red:hover   { border-color:var(--red);     box-shadow:0 18px 40px rgba(255,0,85,0.18);  }
.card-orange:hover{ border-color:var(--orange);  box-shadow:0 18px 40px rgba(255,126,95,0.18);}
.card-green:hover { border-color:var(--green);   box-shadow:0 18px 40px rgba(0,255,136,0.18); }
.card-gold:hover  { border-color:var(--gold);    box-shadow:0 18px 40px rgba(255,215,0,0.18); }

.si{
    width:44px; height:44px; border-radius:13px;
    display:flex; align-items:center; justify-content:center;
    font-size:18px; margin-bottom:14px; transition:transform 0.4s;
}
.stat-card:hover .si{ transform:scale(1.12) rotate(-5deg); }
.si-cyan  { background:rgba(0,240,255,0.12);  color:var(--cyan);   border:1px solid rgba(0,240,255,0.3);   }
.si-purple{ background:rgba(173,0,255,0.12);  color:var(--purple); border:1px solid rgba(173,0,255,0.3);   }
.si-red   { background:rgba(255,0,85,0.12);   color:var(--red);    border:1px solid rgba(255,0,85,0.3);    }
.si-orange{ background:rgba(255,126,95,0.12); color:var(--orange); border:1px solid rgba(255,126,95,0.3);  }
.si-green { background:rgba(0,255,136,0.12);  color:var(--green);  border:1px solid rgba(0,255,136,0.3);   }
.si-gold  { background:rgba(255,215,0,0.12);  color:var(--gold);   border:1px solid rgba(255,215,0,0.3);   }

.s-lbl{ font-size:10px; font-weight:600; text-transform:uppercase;
        letter-spacing:1.6px; color:rgba(255,255,255,0.4); margin-bottom:7px; }
.s-val{ font-size:28px; font-weight:900; line-height:1; }
.s-val.v-cyan  { color:var(--cyan);   text-shadow:0 0 12px rgba(0,240,255,0.4); }
.s-val.v-purple{ color:var(--purple); text-shadow:0 0 12px rgba(173,0,255,0.4); }
.s-val.v-red   { color:var(--red);    text-shadow:0 0 12px rgba(255,0,85,0.4);  }
.s-val.v-orange{ color:var(--orange); text-shadow:0 0 12px rgba(255,126,95,0.4);}
.s-val.v-green { color:var(--green);  text-shadow:0 0 12px rgba(0,255,136,0.4); }
.s-val.v-gold  { color:var(--gold);   text-shadow:0 0 12px rgba(255,215,0,0.4); }
.s-sub{ margin-top:9px; font-size:10px; color:rgba(255,255,255,0.28); font-weight:500; }

/* ── CHARTS ROW ── */
.charts-row{
    display:grid; grid-template-columns:1.65fr 1fr;
    gap:20px; margin-bottom:28px;
}
.chart-box{
    padding:28px 26px; border-radius:22px;
    transition:all 0.4s ease;
}
.chart-box:hover{
    border-color:rgba(0,240,255,0.22);
    box-shadow:0 25px 55px rgba(0,0,0,0.3),0 0 22px rgba(0,240,255,0.07);
}
.bh{ display:flex; align-items:center; justify-content:space-between; margin-bottom:22px; }
.bt{ font-size:12px; font-weight:800; text-transform:uppercase; letter-spacing:2px;
     color:var(--cyan); border-left:4px solid var(--cyan); padding-left:11px; }
.bb{ font-size:10px; font-weight:700; padding:4px 13px; border-radius:50px;
     background:rgba(0,240,255,0.08); color:var(--cyan);
     border:1px solid rgba(0,240,255,0.2); text-transform:uppercase; letter-spacing:1px; }

/* ── BOTTOM ROW ── */
.bottom-row{ display:grid; grid-template-columns:1.6fr 1fr; gap:20px; }

/* ── TABLE ── */
.table-box{ padding:28px 26px; border-radius:22px; }
.sec-title{
    font-size:12px; font-weight:800; text-transform:uppercase;
    letter-spacing:2px; color:var(--cyan);
    border-left:4px solid var(--cyan); padding-left:11px; margin-bottom:20px;
}
table{ width:100%; border-collapse:collapse; }
thead th{
    font-size:10px; font-weight:700; text-transform:uppercase; letter-spacing:1.6px;
    color:rgba(255,255,255,0.32); padding:0 14px 13px;
    text-align:left; border-bottom:1px solid rgba(255,255,255,0.06);
}
tbody tr{ transition:all 0.22s ease; }
tbody tr:hover{
    background:rgba(0,240,255,0.045);
    box-shadow:inset 0 0 0 1px rgba(0,240,255,0.11);
}
tbody td{
    padding:12px 14px; font-size:12px;
    color:rgba(255,255,255,0.82);
    border-bottom:1px solid rgba(255,255,255,0.04);
    font-weight:500; vertical-align:middle;
}
tbody tr:last-child td{ border-bottom:none; }

.oid{ color:var(--cyan); font-weight:800; font-size:12px; }
.oname{ font-weight:600; font-size:13px; }
.osub{ color:rgba(255,255,255,0.38); font-size:11px; margin-top:1px; }
.odate{ color:rgba(255,255,255,0.38); font-size:11px; }
.oprice{ font-weight:800; color:#fff; font-size:13px; }

.badge{
    display:inline-flex; align-items:center; gap:5px;
    padding:4px 11px; border-radius:50px;
    font-size:10px; font-weight:800;
    text-transform:uppercase; letter-spacing:0.7px; white-space:nowrap;
}
.b-wait { background:rgba(255,215,0,0.12);  color:var(--gold);   border:1px solid rgba(255,215,0,0.28);   }
.b-ship { background:rgba(0,240,255,0.12);   color:var(--cyan);   border:1px solid rgba(0,240,255,0.28);   }
.b-done { background:rgba(0,255,136,0.12);   color:var(--green);  border:1px solid rgba(0,255,136,0.28);   }
.b-cancel{ background:rgba(255,0,85,0.12);   color:var(--red);    border:1px solid rgba(255,0,85,0.28);    }

/* ── TOP SẢN PHẨM ── */
.top-box{ padding:28px 26px; border-radius:22px; }
.top-item{
    display:flex; align-items:center; gap:13px;
    padding:11px 13px; border-radius:13px;
    border:1px solid rgba(255,255,255,0.05);
    background:rgba(255,255,255,0.02);
    transition:all 0.28s ease; margin-bottom:9px; cursor:default;
}
.top-item:last-child{ margin-bottom:0; }
.top-item:hover{
    background:rgba(0,240,255,0.055);
    border-color:rgba(0,240,255,0.18);
    transform:translateX(4px);
}
.t-rank{
    width:26px; height:26px; border-radius:9px; flex-shrink:0;
    display:flex; align-items:center; justify-content:center;
    font-size:11px; font-weight:900;
}
.r1{ background:linear-gradient(135deg,#ffd700,#ff8c00); color:#000; }
.r2{ background:linear-gradient(135deg,#c0c0c0,#909090); color:#000; }
.r3{ background:linear-gradient(135deg,#cd7f32,#8b4000); color:#fff; }
.r4,.r5{ background:rgba(255,255,255,0.08); color:rgba(255,255,255,0.45); }

.t-img{
    width:42px; height:42px; border-radius:11px;
    object-fit:cover; flex-shrink:0;
    border:1px solid rgba(255,255,255,0.1);
}
.t-img-ph{
    width:42px; height:42px; border-radius:11px; flex-shrink:0;
    background:rgba(255,255,255,0.05); border:1px solid rgba(255,255,255,0.1);
    display:flex; align-items:center; justify-content:center;
    color:rgba(255,255,255,0.18); font-size:15px;
}
.t-info{ flex:1; min-width:0; }
.t-name{
    font-size:12px; font-weight:700;
    white-space:nowrap; overflow:hidden; text-overflow:ellipsis; margin-bottom:2px;
}
.t-cat{ font-size:10px; color:rgba(255,255,255,0.32); }
.t-sold{ font-size:13px; font-weight:900; color:var(--cyan); text-align:right; flex-shrink:0; }
.t-sold span{ display:block; font-size:10px; font-weight:500; color:rgba(255,255,255,0.28); }

/* ── EMPTY ── */
.empty{
    text-align:center; padding:38px 20px;
    color:rgba(255,255,255,0.22);
}
.empty i{ font-size:30px; display:block; margin-bottom:11px; }
.empty p{ font-size:12px; }

/* ── RESPONSIVE ── */
@media(max-width:1400px){ .stat-grid{ grid-template-columns:repeat(3,1fr); } }
@media(max-width:1100px){
    .charts-row,.bottom-row{ grid-template-columns:1fr; }
    .content{ margin-left:0; padding:20px 18px 60px; }
}
@media(max-width:640px){ .stat-grid{ grid-template-columns:repeat(2,1fr); } }

/* ── ANIMATIONS ── */
@keyframes fadeUp{
    from{ opacity:0; transform:translateY(26px); }
    to  { opacity:1; transform:translateY(0); }
}
.stat-card { animation:fadeUp .5s ease both; }
.stat-card:nth-child(1){ animation-delay:.04s; }
.stat-card:nth-child(2){ animation-delay:.09s; }
.stat-card:nth-child(3){ animation-delay:.14s; }
.stat-card:nth-child(4){ animation-delay:.19s; }
.stat-card:nth-child(5){ animation-delay:.24s; }
.stat-card:nth-child(6){ animation-delay:.29s; }
.chart-box  { animation:fadeUp .5s .37s ease both; }
.table-box,
.top-box    { animation:fadeUp .5s .47s ease both; }
</style>

<div class="content">

    <!-- HEADER -->
    <div class="page-header">
        <div class="ph-icon"><i class="fas fa-chart-line"></i></div>
        <div class="ph-text">
            <h2>Tổng quan hệ thống</h2>
            <p>Xin chào, Admin &nbsp;·&nbsp;
               <%=new java.text.SimpleDateFormat("EEEE, dd/MM/yyyy", java.util.Locale.of("vi","VN")).format(new java.util.Date())%>
            </p>
        </div>
    </div>

    <!-- 6 STAT CARDS -->
    <div class="stat-grid">

        <div class="stat-card glass card-cyan">
            <div class="si si-cyan"><i class="fas fa-boxes"></i></div>
            <div class="s-lbl">Sản phẩm</div>
            <div class="s-val v-cyan"><%=tongSanPham%></div>
            <div class="s-sub">Đang kinh doanh</div>
        </div>

        <div class="stat-card glass card-purple">
            <div class="si si-purple"><i class="fas fa-shopping-bag"></i></div>
            <div class="s-lbl">Tổng đơn hàng</div>
            <div class="s-val v-purple"><%=tongDonHang%></div>
            <div class="s-sub">Tất cả trạng thái</div>
        </div>

        <div class="stat-card glass card-red">
            <div class="si si-red"><i class="fas fa-users"></i></div>
            <div class="s-lbl">Khách hàng</div>
            <div class="s-val v-red"><%=tongKhachHang%></div>
            <div class="s-sub">Đã đăng ký</div>
        </div>

        <div class="stat-card glass card-orange">
            <div class="si si-orange"><i class="fas fa-wallet"></i></div>
            <div class="s-lbl">Doanh thu</div>
            <div class="s-val v-orange" style="font-size:20px;">
                <%=String.format("%,d",doanhThu)%> đ
            </div>
            <div class="s-sub">Chỉ đơn đã giao</div>
        </div>

        <div class="stat-card glass card-green">
            <div class="si si-green"><i class="fas fa-hourglass-half"></i></div>
            <div class="s-lbl">Chờ duyệt</div>
            <div class="s-val v-green"><%=donChoXuLy%></div>
            <div class="s-sub">Cần xử lý ngay</div>
        </div>

        <div class="stat-card glass card-gold">
            <div class="si si-gold"><i class="fas fa-tag"></i></div>
            <div class="s-lbl">Mã giảm giá</div>
            <div class="s-val v-gold"><%=maSoHopLe%></div>
            <div class="s-sub">Còn hiệu lực</div>
        </div>

    </div>

    <!-- BIỂU ĐỒ -->
    <div class="charts-row">
        <div class="chart-box glass">
            <div class="bh">
                <div class="bt">Doanh thu theo tháng</div>
                <span class="bb">6 tháng gần nhất</span>
            </div>
            <canvas id="revenueChart" height="115"></canvas>
        </div>
        <div class="chart-box glass">
            <div class="bh">
                <div class="bt">Số lượng đơn</div>
                <span class="bb">6 tháng</span>
            </div>
            <canvas id="orderChart" height="115"></canvas>
        </div>
    </div>

    <!-- HÀNG DƯỚI -->
    <div class="bottom-row">

        <!-- Bảng đơn hàng -->
        <div class="table-box glass">
            <div class="sec-title">Đơn hàng gần đây</div>
            <table>
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Khách hàng</th>
                        <th>Ngày đặt</th>
                        <th>Tổng tiền</th>
                        <th>Trạng thái</th>
                    </tr>
                </thead>
                <tbody>
                <%
                if(dsDonGanDay.isEmpty()){
                %>
                    <tr><td colspan="5">
                        <div class="empty">
                            <i class="fas fa-inbox"></i><p>Chưa có đơn hàng nào</p>
                        </div>
                    </td></tr>
                <%
                } else {
                    for(Map<String,String> row : dsDonGanDay){
                        String tt = row.get("trangthai");
                        String bCls,bIco,bLbl;
                        if("dangiao".equals(tt))      { bCls="b-ship";   bIco="fa-truck";         bLbl="Đang giao"; }
                        else if("dagiao".equals(tt))  { bCls="b-done";   bIco="fa-check-circle";  bLbl="Đã giao";   }
                        else if("huy".equals(tt))     { bCls="b-cancel"; bIco="fa-times-circle";  bLbl="Đã hủy";    }
                        else                          { bCls="b-wait";   bIco="fa-hourglass-half";bLbl="Chờ duyệt"; }
                %>
                    <tr>
                        <td><span class="oid">#<%=row.get("id")%></span></td>
                        <td>
                            <div class="oname"><%=row.get("tenkhach")%></div>
                            <div class="osub"><%=row.get("sdt")%></div>
                        </td>
                        <td><span class="odate"><%=row.get("ngaydat")%></span></td>
                        <td><span class="oprice"><%=row.get("tongtien")%> đ</span></td>
                        <td>
                            <span class="badge <%=bCls%>">
                                <i class="fas <%=bIco%>"></i><%=bLbl%>
                            </span>
                        </td>
                    </tr>
                <%  } } %>
                </tbody>
            </table>
        </div>

        <!-- Top sản phẩm -->
        <div class="top-box glass">
            <div class="sec-title">Top sản phẩm bán chạy</div>
            <%
            if(topSanPham.isEmpty()){
            %>
                <div class="empty">
                    <i class="fas fa-star"></i><p>Chưa có dữ liệu bán hàng</p>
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
                        <img class="t-img" src="<%=img%>" alt=""
                             onerror="this.style.display='none';this.nextElementSibling.style.display='flex'">
                        <div class="t-img-ph" style="display:none"><i class="fas fa-image"></i></div>
                    <%}else{%>
                        <div class="t-img-ph"><i class="fas fa-image"></i></div>
                    <%}%>
                    <div class="t-info">
                        <div class="t-name"><%=sp.get("tensp")%></div>
                        <div class="t-cat"><%=sp.get("danhmuc")%> · <%=sp.get("gia")%>đ</div>
                    </div>
                    <div class="t-sold">
                        <%=sp.get("tongban")%>
                        <span>đã bán</span>
                    </div>
                </div>
            <%      rank++;
                }
            } %>
        </div>

    </div><!-- /bottom-row -->

</div><!-- /content -->

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
const dataRevenue = <%=jsRev%>;
const dataOrders  = <%=jsOrd%>;
const labels      = <%=jsLbl%>;

const baseOpts = {
    responsive:true,
    plugins:{
        legend:{ display:false },
        tooltip:{
            backgroundColor:'rgba(6,31,37,0.95)',
            borderColor:'#00f0ff', borderWidth:1,
            titleColor:'#00f0ff', bodyColor:'rgba(255,255,255,0.8)',
            padding:14, cornerRadius:12,
            callbacks:{
                label: ctx => ' ' + Number(ctx.raw).toLocaleString('vi-VN') +
                              (ctx.chart.canvas.id==='revenueChart' ? ' đ' : ' đơn')
            }
        }
    },
    scales:{
        x:{ grid:{display:false},
            ticks:{color:'rgba(255,255,255,0.38)',font:{family:'Plus Jakarta Sans',size:11}} },
        y:{ grid:{color:'rgba(255,255,255,0.05)'},
            ticks:{color:'rgba(255,255,255,0.38)',font:{family:'Plus Jakarta Sans',size:11}} }
    }
};

/* Line — doanh thu */
new Chart(document.getElementById('revenueChart'),{
    type:'line',
    data:{
        labels,
        datasets:[{
            data:dataRevenue,
            borderColor:'#00f0ff',
            backgroundColor: ctx=>{
                const g=ctx.chart.ctx.createLinearGradient(0,0,0,260);
                g.addColorStop(0,'rgba(0,240,255,0.28)');
                g.addColorStop(1,'rgba(0,240,255,0.01)');
                return g;
            },
            borderWidth:3, tension:0.45, fill:true,
            pointBackgroundColor:'#00f0ff',
            pointBorderColor:'#061f25', pointBorderWidth:2,
            pointRadius:5, pointHoverRadius:8,
            pointHoverBackgroundColor:'#fff',
            pointHoverBorderColor:'#00f0ff', pointHoverBorderWidth:3
        }]
    },
    options:baseOpts
});

/* Bar — số đơn */
new Chart(document.getElementById('orderChart'),{
    type:'bar',
    data:{
        labels,
        datasets:[{
            data:dataOrders,
            backgroundColor: ctx=>{
                const g=ctx.chart.ctx.createLinearGradient(0,0,0,200);
                g.addColorStop(0,'rgba(173,0,255,0.85)');
                g.addColorStop(1,'rgba(0,240,255,0.45)');
                return g;
            },
            borderRadius:9, borderSkipped:false,
            hoverBackgroundColor:'#ad00ff'
        }]
    },
    options:baseOpts
});
</script>
