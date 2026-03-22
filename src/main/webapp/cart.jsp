<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*, util.DBConnection" %>
<%
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");
    Integer customerID = (Integer) session.getAttribute("customerID");
    if (customerID == null) { response.sendRedirect("login.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Gio hang - VENNSHOP</title>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<style>
:root{
    --primary:#00f0ff;
    --bg-dark:#061115;
    --glass:rgba(20,30,35,0.92);
    --border:rgba(255,255,255,0.08);
    --border-h:rgba(0,240,255,0.35);
    --red:#ff3b30;
    --green:#34c759;
}
*{margin:0;padding:0;box-sizing:border-box;}
html{scrollbar-width:none;}
html::-webkit-scrollbar{display:none;}
body{
    background:var(--bg-dark);
    font-family:'Segoe UI',Tahoma,sans-serif;
    color:#fff;min-height:100vh;
    display:flex;justify-content:center;align-items:flex-start;
    padding:60px 20px 80px;
    background-image:
        radial-gradient(ellipse at 30% 20%,rgba(0,240,255,.04) 0%,transparent 60%),
        radial-gradient(circle at 70% 80%,rgba(0,100,120,.06) 0%,#061115 70%);
}

/* ════ TOAST — pill style ════ */
#tc{
    position:fixed;top:24px;right:24px;
    z-index:99999;pointer-events:none;
    display:flex;flex-direction:column;align-items:flex-end;gap:8px;
}
.tk{
    display:inline-flex;align-items:center;gap:10px;
    padding:12px 20px 12px 14px;
    border-radius:100px;
    font-size:14px;font-weight:600;line-height:1;
    white-space:nowrap;
    pointer-events:all;cursor:pointer;
    backdrop-filter:blur(24px) saturate(160%);
    -webkit-backdrop-filter:blur(24px) saturate(160%);
    box-shadow:0 6px 28px rgba(0,0,0,.65),inset 0 1px 0 rgba(255,255,255,.1);
    transform:translateY(-16px) scale(.93);opacity:0;
    transition:transform .38s cubic-bezier(.22,1,.36,1),opacity .32s ease;
}
.tk.in {transform:translateY(0) scale(1);opacity:1;}
.tk.out{transform:translateY(-12px) scale(.94);opacity:0;
        transition:transform .26s ease-in,opacity .22s ease-in;}

/* xanh lá — đúng */
.tk-s{background:rgba(8,28,16,.92);border:1.5px solid rgba(52,199,89,.5);color:#ccffe0;}
.tk-s .tdot{background:#34c759;box-shadow:0 0 8px rgba(52,199,89,.85);}

/* đỏ — sai */
.tk-e{background:rgba(28,8,8,.92);border:1.5px solid rgba(255,59,48,.5);color:#ffd4d4;}
.tk-e .tdot{background:#ff5f57;box-shadow:0 0 8px rgba(255,59,48,.85);}

/* cyan — info */
.tk-i{background:rgba(4,18,28,.92);border:1.5px solid rgba(0,240,255,.38);color:#cdf4ff;}
.tk-i .tdot{background:#00f0ff;box-shadow:0 0 8px rgba(0,240,255,.75);}

/* chấm màu glowing bên trái */
.tdot{width:8px;height:8px;border-radius:50%;flex-shrink:0;}
.tmsg{flex:1;}
.tx{font-size:13px;opacity:.28;margin-left:6px;flex-shrink:0;transition:opacity .2s;}
.tk:hover .tx{opacity:.65;}

/* ════ MAIN GLASS CARD ════ */
.master-glass{
    position:relative;max-width:980px;width:100%;
    padding:50px 45px 45px;
    background:var(--glass);backdrop-filter:blur(40px);
    border-radius:35px;border:1px solid var(--border);
    box-shadow:0 40px 120px rgba(0,0,0,.85),inset 0 1px 0 rgba(255,255,255,.05);
}
.btn-back{
    position:absolute;top:28px;left:28px;
    width:42px;height:42px;
    background:rgba(255,255,255,.04);
    border:1px solid var(--border);border-radius:50%;
    display:flex;align-items:center;justify-content:center;
    color:#fff;text-decoration:none;font-size:13px;
    transition:all .35s cubic-bezier(.175,.885,.32,1.275);
}
.btn-back:hover{background:var(--primary);color:#000;transform:scale(1.1) rotate(-10deg);border-color:var(--primary);}

.header-center{text-align:center;margin-bottom:45px;}
.header-center h1{font-size:26px;font-weight:800;letter-spacing:1px;}
.header-center p{color:var(--primary);font-size:11px;font-weight:700;letter-spacing:2.5px;margin-top:10px;opacity:.85;}

/* ════ LAYOUT ════ */
.cart-content{display:grid;grid-template-columns:1fr 330px;gap:35px;align-items:start;}

/* ════ ITEM CARD ════ */
.item-card{
    background:rgba(255,255,255,.02);
    border:1px solid var(--border);border-radius:22px;
    padding:20px;display:grid;
    grid-template-columns:80px 1fr auto;
    gap:20px;margin-bottom:14px;align-items:center;
    transition:all .35s cubic-bezier(.175,.885,.32,1.275);
}
.item-card:hover{
    background:rgba(0,240,255,.03);border-color:var(--border-h);
    transform:translateX(6px);box-shadow:0 10px 40px rgba(0,0,0,.35);
}
/* remove animation */
.item-card.removing{
    opacity:0;transform:translateX(40px) scale(.96);
    transition:all .3s ease-in;pointer-events:none;
}

/* image via background-image — tránh onerror loop */
.img-box{
    width:80px;height:100px;border-radius:14px;
    background-color:rgba(0,0,0,.45);
    border:1px solid var(--border);
    background-size:cover;background-position:center;background-repeat:no-repeat;
    display:flex;align-items:center;justify-content:center;
    transition:all .35s cubic-bezier(.175,.885,.32,1.275);
    flex-shrink:0;
}
.img-box .ifa{font-size:26px;opacity:.18;}
.img-box.has-img .ifa{display:none;}
.item-card:hover .img-box{transform:scale(1.04);border-color:rgba(0,240,255,.25);}

.item-name{font-size:16px;font-weight:700;color:#fff;line-height:1.3;margin-bottom:5px;}
.item-meta{color:rgba(255,255,255,.35);font-size:12px;margin-bottom:12px;}
.item-price{color:var(--primary);font-weight:900;font-size:17px;margin-bottom:14px;white-space:nowrap;}

/* ════ QTY ════ */
.qty-grp{
    display:flex;background:rgba(0,0,0,.45);
    border-radius:10px;border:1px solid var(--border);
    width:fit-content;overflow:hidden;
}
.qty-btn{
    background:none;border:none;color:#fff;
    padding:0 14px;height:36px;cursor:pointer;
    font-size:14px;font-weight:700;
    display:flex;align-items:center;justify-content:center;
    user-select:none;transition:background .15s,color .15s;
}
.qty-btn:hover{background:var(--primary);color:#000;}
.qty-btn:active{background:#00c8d4;}
.qty-btn.busy{pointer-events:none;opacity:.35;}
.qty-val{
    width:38px;text-align:center;line-height:36px;
    font-weight:800;color:var(--primary);font-size:15px;
    border-left:1px solid var(--border);border-right:1px solid var(--border);
}
.qty-val.fl{animation:qfl .28s ease;}
@keyframes qfl{0%{color:#fff;transform:scale(1.3);}100%{color:var(--primary);transform:scale(1);}}

/* ════ REMOVE BTN ════ */
.btn-remove{
    background:rgba(255,59,48,.08);color:var(--red);
    border:1px solid rgba(255,59,48,.22);
    padding:9px 14px;border-radius:10px;
    font-size:11px;font-weight:800;cursor:pointer;
    transition:all .28s;text-decoration:none;
    display:inline-block;letter-spacing:.5px;
}
.btn-remove:hover{background:var(--red);color:#fff;transform:scale(1.07);box-shadow:0 0 18px rgba(255,59,48,.35);}

/* ════ EMPTY CART — không khung, icon SVG lớn, chữ xanh plain ════ */
.empty-cart{
    text-align:center;
    padding:30px 40px 20px;
    display:flex;flex-direction:column;align-items:center;justify-content:center;
    min-height:180px;
}
.empty-cart svg{
    width:72px;height:72px;
    opacity:.55;
    margin-bottom:18px;
    filter:drop-shadow(0 0 12px rgba(0,240,255,.2));
}
.empty-cart p{
    opacity:.4;margin-bottom:14px;
    font-size:14px;letter-spacing:.3px;
}
.empty-cart a{
    color:var(--primary);text-decoration:none;
    font-weight:700;font-size:13px;
    letter-spacing:.5px;
    transition:opacity .2s;
}
.empty-cart a:hover{opacity:.7;}

/* ════ SECTION TITLE ════ */
.stitle{
    font-size:11px;color:var(--primary);
    margin:28px 0 14px;font-weight:800;letter-spacing:2px;text-transform:uppercase;
    display:flex;align-items:center;gap:10px;
}
.stitle::after{content:'';flex:1;height:1px;background:var(--border);}

/* ════ INPUTS ════ */
.inp{
    width:100%;background:rgba(0,0,0,.3);
    border:1px solid var(--border);border-radius:14px;
    padding:14px 16px;color:#fff;margin-bottom:10px;
    outline:none;font-family:inherit;font-size:14px;
    transition:border-color .25s,box-shadow .25s,background .25s;
}
.inp::placeholder{color:rgba(255,255,255,.22);}
.inp:focus{border-color:var(--primary);box-shadow:0 0 0 3px rgba(0,240,255,.08);background:rgba(0,240,255,.02);}
.inp.err{border-color:rgba(255,59,48,.6);box-shadow:0 0 0 3px rgba(255,59,48,.08);animation:shake .38s ease;}
.inp.ok{border-color:rgba(52,199,89,.5);}
@keyframes shake{0%,100%{transform:translateX(0)}25%{transform:translateX(-5px)}75%{transform:translateX(5px)}}

/* ════ SUMMARY ════ */
.summary-card{
    background:rgba(0,0,0,.25);border-radius:28px;
    padding:28px;border:1px solid var(--border);position:sticky;top:24px;
}
.summary-card h3{font-size:17px;font-weight:800;padding-bottom:18px;border-bottom:1px solid var(--border);margin-bottom:22px;}
.srow{display:flex;justify-content:space-between;margin-bottom:14px;color:rgba(255,255,255,.5);font-size:14px;}
.srow.tot{
    border-top:1px solid var(--border);padding-top:18px;margin-top:8px;
    color:var(--primary);font-size:15px;font-weight:900;
}
.srow.tot span:last-child{font-size:22px;}

/* ════ PROMO ════ */
.promo-wrap{
    display:flex;border-radius:12px;overflow:hidden;
    border:1px solid var(--border);margin:16px 0 22px;transition:border-color .25s;
}
.promo-wrap:focus-within{border-color:var(--primary);}
.promo-inp{
    margin-bottom:0!important;border:none!important;
    border-radius:0!important;flex:1;
    padding:12px 14px;background:rgba(0,0,0,.3);
    box-shadow:none!important;transform:none!important;
}
/* shimmer identique checkout */
.btn-promo{
    position:relative;overflow:hidden;
    background:var(--primary);border:none;color:#000;
    padding:0 20px;font-weight:800;font-size:12px;
    letter-spacing:1px;cursor:pointer;white-space:nowrap;flex-shrink:0;
    transition:background .25s,box-shadow .25s,transform .18s;
}
.btn-promo::before{
    content:'';position:absolute;top:0;left:-100%;width:100%;height:100%;
    background:linear-gradient(90deg,transparent,rgba(255,255,255,.32),transparent);
    transition:left .45s ease;
}
.btn-promo:hover::before{left:100%;}
.btn-promo:hover{background:#fff;box-shadow:0 6px 20px rgba(0,240,255,.3);transform:scale(1.03);}
.btn-promo:active{transform:scale(.97);}

/* ════ PAY OPTIONS ════ */
.pay-opt{
    display:flex;align-items:center;gap:14px;
    padding:15px 18px;
    background:rgba(255,255,255,.02);
    border:1px solid var(--border);border-radius:16px;
    margin-bottom:10px;cursor:pointer;font-size:14px;
    transition:all .3s cubic-bezier(.175,.885,.32,1.275);
}
.pay-opt:hover{background:rgba(0,240,255,.04);border-color:var(--border-h);transform:translateX(5px);}
.pay-opt.sel{background:rgba(0,240,255,.06);border-color:rgba(0,240,255,.35);}
.pay-opt input{accent-color:var(--primary);width:17px;height:17px;flex-shrink:0;cursor:pointer;}

/* ════ BANK DETAIL ════ */
.bank-detail{
    display:none;margin-top:14px;
    background:rgba(0,0,0,.3);
    border:1px solid rgba(0,240,255,.15);border-radius:18px;padding:20px;
}
.bank-detail.show{display:block;animation:fdwn .3s ease;}
@keyframes fdwn{from{opacity:0;transform:translateY(-8px)}to{opacity:1;transform:translateY(0)}}
.brow{display:flex;justify-content:space-between;align-items:center;padding:10px 0;border-bottom:1px solid var(--border);font-size:13px;}
.brow:last-child{border-bottom:none;padding-bottom:0;}
.blbl{color:rgba(255,255,255,.4);}
.bval{color:#fff;font-weight:700;display:flex;align-items:center;gap:8px;}
.copy-btn{
    background:rgba(0,240,255,.1);border:1px solid rgba(0,240,255,.2);
    color:var(--primary);padding:3px 10px;border-radius:6px;
    font-size:10px;cursor:pointer;font-weight:700;transition:.2s;
}
.copy-btn:hover{background:var(--primary);color:#000;}
.qr-box{
    text-align:center;margin-top:15px;padding:20px;
    background:rgba(255,255,255,.02);border-radius:14px;
    border:1px dashed rgba(255,255,255,.08);
}
.qr-box i{font-size:40px;opacity:.15;display:block;margin-bottom:8px;}
.qr-box p{font-size:11px;opacity:.35;line-height:1.5;}

/* ════ CHECKOUT BUTTON — shimmer ════ */
.btn-checkout{
    width:100%;padding:17px;margin-top:24px;
    background:var(--primary);color:#000;border:none;border-radius:14px;
    font-weight:900;text-transform:uppercase;letter-spacing:1.5px;font-size:13px;
    cursor:pointer;position:relative;overflow:hidden;
    transition:background .25s,box-shadow .25s,transform .18s;
}
.btn-checkout::before{
    content:'';position:absolute;top:0;left:-100%;width:100%;height:100%;
    background:linear-gradient(90deg,transparent,rgba(255,255,255,.3),transparent);
    transition:left .5s ease;
}
.btn-checkout:hover::before{left:100%;}
.btn-checkout:hover{background:#fff;box-shadow:0 10px 35px rgba(0,240,255,.35);transform:scale(1.02);}
.btn-checkout:active{transform:scale(.98);}
.btn-checkout:disabled{opacity:.5;cursor:not-allowed;transform:none;pointer-events:none;}

/* spinner — CHỈ trong checkout btn */
.ld{
    display:inline-block;width:13px;height:13px;
    border:2px solid rgba(0,0,0,.2);border-top-color:#000;
    border-radius:50%;animation:ldspin .7s linear infinite;
    vertical-align:middle;margin-right:7px;
}
@keyframes ldspin{to{transform:rotate(360deg);}}

/* ════ SUCCESS OVERLAY ════ */
#success-overlay{
    display:none;
    position:fixed;inset:0;z-index:99998;
    background:rgba(6,17,21,.85);
    backdrop-filter:blur(16px);
    align-items:center;justify-content:center;
}
#success-overlay.show{display:flex;animation:fadeIn .4s ease;}
@keyframes fadeIn{from{opacity:0}to{opacity:1}}
.success-box{
    text-align:center;padding:60px 65px;
    background:linear-gradient(160deg,rgba(10,36,20,.97) 0%,rgba(4,20,12,.94) 100%);
    border:1px solid rgba(52,199,89,.35);border-radius:36px;
    box-shadow:0 40px 100px rgba(0,0,0,.85),0 0 80px rgba(52,199,89,.06),inset 0 1px 0 rgba(255,255,255,.06);
    max-width:440px;width:90%;
    animation:popIn .5s cubic-bezier(.175,.885,.32,1.275);
}
@keyframes popIn{from{transform:scale(.82);opacity:0}to{transform:scale(1);opacity:1}}

/* vòng tròn check với ring pulse */
.success-ring{
    position:relative;width:88px;height:88px;margin:0 auto 28px;
}
.success-ring::before{
    content:'';position:absolute;inset:-8px;border-radius:50%;
    border:2px solid rgba(52,199,89,.25);
    animation:ringPulse 1.8s ease-out .6s infinite;
}
@keyframes ringPulse{
    0%  {transform:scale(1);opacity:.6;}
    100%{transform:scale(1.4);opacity:0;}
}
.success-check{
    width:88px;height:88px;border-radius:50%;
    background:radial-gradient(circle,rgba(52,199,89,.18) 0%,rgba(52,199,89,.06) 100%);
    border:2px solid rgba(52,199,89,.55);
    display:flex;align-items:center;justify-content:center;
    animation:checkPop .55s .25s cubic-bezier(.175,.885,.32,1.275) both;
}
@keyframes checkPop{from{transform:scale(0);opacity:0}to{transform:scale(1);opacity:1}}
.success-check i{font-size:36px;color:#34c759;filter:drop-shadow(0 0 10px rgba(52,199,89,.6));}

.success-box h2{
    font-size:24px;font-weight:800;
    color:#fff;margin-bottom:12px;letter-spacing:.3px;
}
.success-box .sub{
    color:rgba(255,255,255,.45);font-size:14px;line-height:1.7;margin-bottom:28px;
}
/* pill trạng thái */
.success-pill{
    display:inline-flex;align-items:center;gap:8px;
    background:rgba(52,199,89,.1);border:1px solid rgba(52,199,89,.3);
    color:#7effa0;font-size:12px;font-weight:700;letter-spacing:.8px;
    padding:8px 18px;border-radius:100px;
}
.success-pill::before{
    content:'';width:6px;height:6px;border-radius:50%;
    background:#34c759;box-shadow:0 0 8px rgba(52,199,89,.9);
    animation:blink 1.2s ease infinite;
}
@keyframes blink{0%,100%{opacity:1}50%{opacity:.3;}}

.secure{text-align:center;margin-top:12px;font-size:11px;color:rgba(255,255,255,.18);}

@media(max-width:768px){
    .master-glass{padding:30px 18px;}
    .cart-content{grid-template-columns:1fr;}
    .item-card{grid-template-columns:68px 1fr auto;gap:14px;}
}
</style>
</head>
<body>

<!-- ════ TOAST CONTAINER (chỉ 1 cái tại 1 thời điểm) ════ -->
<div id="tc"></div>

<!-- ════ SUCCESS OVERLAY ════ -->
<div id="success-overlay">
    <div class="success-box">
        <div class="success-ring">
            <div class="success-check"><i class="fas fa-check"></i></div>
        </div>
        <h2>Đặt hàng thành công!</h2>
        <p class="sub">Đơn hàng của bạn đã được ghi nhận.<br>Chúng tôi sẽ liên hệ xác nhận sớm nhất.</p>
        <div class="success-pill">ĐANG CHỜ DUYỆT</div>
    </div>
</div>

<div class="master-glass">
    <a href="index.jsp" class="btn-back"><i class="fas fa-chevron-left"></i></a>

    <div class="header-center">
        <h1>Giỏ Hàng Của Bạn</h1>
        <p id="cart-status">ĐANG TẢI...</p>
    </div>

    <form id="checkout-form" action="CheckoutServlet" method="POST" class="cart-content" novalidate>

        <%-- ═══ LEFT ═══ --%>
        <div class="left-col">
            <div id="cart-items">
            <%
                double total = 0;
                int count = 0;
                try (Connection conn = DBConnection.getConnection()) {
                    String sql =
                        "SELECT gh.*, sp.tensp, sp.hinhanh, sp.gia, sz.ten_size, m.ten_mau " +
                        "FROM giohang gh " +
                        "JOIN sanpham sp ON gh.sanpham_id = sp.id " +
                        "LEFT JOIN size sz ON gh.size_id = sz.id " +
                        "LEFT JOIN mau m ON gh.mau_id = m.id " +
                        "WHERE gh.khachhang_id = ?";
                    PreparedStatement ps = conn.prepareStatement(sql);
                    ps.setInt(1, customerID);
                    ResultSet rs = ps.executeQuery();
                    while (rs.next()) {
                        count++;
                        double price   = rs.getDouble("gia");
                        int    qty     = rs.getInt("soluong");
                        double itemSum = price * qty;
                        total += itemSum;
                        String imgFile = rs.getString("hinhanh");
                        boolean hasImg = (imgFile != null && !imgFile.trim().isEmpty());
                        String  imgSt  = hasImg ? "background-image:url('images/" + imgFile.trim() + "');" : "";
                        String  imgCls = hasImg ? " has-img" : "";
            %>
                <div class="item-card" id="card-<%= rs.getInt("id") %>">
                    <div class="img-box<%= imgCls %>" style="<%= imgSt %>">
                        <i class="fas fa-image ifa"></i>
                    </div>
                    <div>
                        <div class="item-name"><%= rs.getString("tensp") %></div>
                        <div class="item-meta">
                            <%= rs.getString("ten_size") != null ? rs.getString("ten_size") : "—" %>
                            &nbsp;/&nbsp;
                            <%= rs.getString("ten_mau")  != null ? rs.getString("ten_mau")  : "—" %>
                        </div>
                        <div class="qty-grp">
                            <button type="button" class="qty-btn" id="dec-<%= rs.getInt("id") %>"
                                    onclick="changeQty(<%= rs.getInt("id") %>,'dec',<%= price %>)">
                                <i class="fas fa-minus" style="font-size:10px;"></i>
                            </button>
                            <div class="qty-val" id="qty-<%= rs.getInt("id") %>"><%= qty %></div>
                            <button type="button" class="qty-btn" id="inc-<%= rs.getInt("id") %>"
                                    onclick="changeQty(<%= rs.getInt("id") %>,'inc',<%= price %>)">
                                <i class="fas fa-plus" style="font-size:10px;"></i>
                            </button>
                        </div>
                    </div>
                    <div style="text-align:right;display:flex;flex-direction:column;align-items:flex-end;gap:12px;">
                        <div class="item-price" id="price-<%= rs.getInt("id") %>">
                            <%= String.format("%,.0f", itemSum) %>đ
                        </div>
                        <%-- XOÁ NGAY — không hỏi, gọi AJAX --%>
                        <button type="button" class="btn-remove"
                                onclick="doRemove(<%= rs.getInt("id") %>, this)">
                            <i class="fas fa-trash-alt" style="margin-right:5px;"></i>XÓA
                        </button>
                    </div>
                </div>
            <%
                    }
                    if (count == 0) {
            %>
                <div class="empty-cart" id="empty-state">
                    <!-- Icon SVG giỏ hàng đẹp, lớn -->
                    <svg viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">
                        <!-- body giỏ -->
                        <path d="M20 38h80l-10 52H30L20 38z"
                              fill="rgba(0,240,255,0.08)" stroke="#00f0ff" stroke-width="2.5"
                              stroke-linejoin="round"/>
                        <!-- tay cầm -->
                        <path d="M38 38C38 26 45 18 60 18s22 8 22 20"
                              stroke="#00f0ff" stroke-width="2.5" stroke-linecap="round" fill="none"/>
                        <!-- bánh xe trái -->
                        <circle cx="40" cy="96" r="5" fill="none" stroke="#00f0ff" stroke-width="2"/>
                        <!-- bánh xe phải -->
                        <circle cx="80" cy="96" r="5" fill="none" stroke="#00f0ff" stroke-width="2"/>
                        <!-- đường gạch ngang trong giỏ -->
                        <line x1="35" y1="55" x2="85" y2="55" stroke="rgba(0,240,255,0.3)" stroke-width="1.5" stroke-dasharray="4 3"/>
                        <line x1="37" y1="68" x2="83" y2="68" stroke="rgba(0,240,255,0.2)" stroke-width="1.5" stroke-dasharray="4 3"/>
                        <!-- dấu + ở giữa (gợi ý thêm hàng) -->
                        <line x1="60" y1="44" x2="60" y2="56" stroke="rgba(0,240,255,0.5)" stroke-width="2" stroke-linecap="round"/>
                        <line x1="54" y1="50" x2="66" y2="50" stroke="rgba(0,240,255,0.5)" stroke-width="2" stroke-linecap="round"/>
                    </svg>
                    <p>Giỏ hàng của bạn đang trống</p>
                    <a href="index.jsp">Tiếp tục mua sắm</a>
                </div>
            <%
                    }
                } catch (Exception e) { e.printStackTrace(); }
            %>
            </div>

            <%-- SHIPPING --%>
            <div id="shipping-section">
                <div class="stitle"><i class="fas fa-map-marker-alt"></i>Thông tin giao hàng</div>
                <input  type="text" id="fullname" name="fullname" class="inp"
                        placeholder="Họ và tên người nhận *" autocomplete="name" oninput="liveChk(this,2)">
                <input  type="text" id="phone"    name="phone"    class="inp"
                        placeholder="Số điện thoại nhận hàng *" autocomplete="tel" maxlength="11" oninput="livePh(this)">
                <textarea           id="address"  name="address"  class="inp"
                        placeholder="Địa chỉ giao hàng chi tiết *" rows="3" style="resize:none;" oninput="liveChk(this,10)"></textarea>
                <textarea           name="note"                   class="inp"
                        placeholder="Ghi chú đơn hàng (không bắt buộc)" rows="2" style="resize:none;"></textarea>
            </div>
        </div>

        <%-- ═══ RIGHT ═══ --%>
        <div class="right-col" id="right-col">
            <div class="summary-card">
                <h3><i class="fas fa-receipt" style="color:var(--primary);margin-right:10px;"></i>Tóm tắt đơn hàng</h3>

                <div class="srow">
                    <span>Tạm tính (<span id="cnt-display"><%= count %></span> sản phẩm)</span>
                    <span style="color:#fff;font-weight:700;" id="subtotal"><%= String.format("%,.0f", total) %>đ</span>
                </div>
                <div class="srow">
                    <span>Phí giao hàng</span>
                    <span style="color:var(--green);font-weight:700;">Miễn phí</span>
                </div>
                <div class="srow">
                    <span>Giảm giá</span>
                    <span id="dis-val" style="color:var(--green);">—</span>
                </div>

                <div class="promo-wrap">
                    <input type="text" id="promo-input" name="promo"
                           class="inp promo-inp" placeholder="Nhập mã giảm giá">
                    <button type="button" class="btn-promo" onclick="applyPromo()">ÁP DỤNG</button>
                </div>

                <div class="srow tot">
                    <span>TỔNG CỘNG</span>
                    <span id="total-display"><%= String.format("%,.0f", total) %>đ</span>
                </div>

                <div class="stitle" style="margin-top:24px;">
                    <i class="fas fa-credit-card"></i>Phương thức thanh toán
                </div>

                <label class="pay-opt sel" id="lbl-cod" onclick="selPay('cod',this)">
                    <input type="radio" name="pay-method" value="cod" checked>
                    <div>
                        <div style="font-weight:700;">Thanh toán khi nhận hàng (COD)</div>
                        <div style="font-size:11px;color:rgba(255,255,255,.35);margin-top:2px;">Trả tiền mặt khi nhận hàng</div>
                    </div>
                </label>

                <label class="pay-opt" id="lbl-bank" onclick="selPay('bank',this)">
                    <input type="radio" name="pay-method" value="bank">
                    <div>
                        <div style="font-weight:700;">Chuyển khoản ngân hàng</div>
                        <div style="font-size:11px;color:rgba(255,255,255,.35);margin-top:2px;">Thanh toán qua tài khoản ngân hàng</div>
                    </div>
                </label>

                <div class="bank-detail" id="bank-detail">
                    <div class="brow"><span class="blbl">Ngân hàng</span><span class="bval">Vietcombank (VCB)</span></div>
                    <div class="brow">
                        <span class="blbl">Số tài khoản</span>
                        <span class="bval">
                            <span id="stk">1234567890</span>
                            <button type="button" class="copy-btn" onclick="doCopy('stk',this)">SAO CHÉP</button>
                        </span>
                    </div>
                    <div class="brow"><span class="blbl">Chủ tài khoản</span><span class="bval">VENN SHOP</span></div>
                    <div class="brow">
                        <span class="blbl">Nội dung CK</span>
                        <span class="bval">
                            <span id="ck-val">VENN [Số điện thoại]</span>
                            <button type="button" class="copy-btn" onclick="doCopy('ck-val',this)">SAO CHÉP</button>
                        </span>
                    </div>
                    <div class="qr-box">
                        <i class="fas fa-qrcode"></i>
                        <p>QR Code thanh toán sẽ hiển thị tại đây<br>sau khi xác nhận đơn hàng</p>
                    </div>
                </div>

                <button type="button" id="btn-co" class="btn-checkout" onclick="doCheckout()">
                    <i class="fas fa-lock" style="margin-right:8px;font-size:11px;"></i>XÁC NHẬN THANH TOÁN
                </button>
                    <input type="hidden" id="discount-amount-input" name="discountAmount" value="0">
                <div class="secure">
                    <i class="fas fa-shield-alt" style="margin-right:5px;"></i>Thanh toán được bảo mật &amp; mã hóa
                </div>
            </div>
        </div>
    </form>
</div>

<script>
/* ════ STATE ════ */
var gTotal    = <%= total %>;
var gDiscount = 0;
var gCount    = <%= count %>;
var _tid      = 0;
var _curToast = null;   /* chỉ 1 toast tại 1 thời điểm */

/* ════ CART STATUS ════ */
(function(){
    document.getElementById('cart-status').innerText =
        gCount === 0 ? 'GIỎ HÀNG TRỐNG' : 'BẠN CÓ ' + gCount + ' SẢN PHẨM TRONG GIỎ HAN';
})();

/* ════ TOAST — pill, thay thế cái cũ ngay ════ */
function showMsg(msg, type, ms) {
    if (!type) type = 'info';
    if (!ms)   ms   = 4000;
    if (_curToast) {
        var old = _curToast;
        clearTimeout(old._auto);
        old.classList.remove('in');
        old.classList.add('out');
        setTimeout(function(){ if(old.parentNode) old.parentNode.removeChild(old); }, 260);
    }
    var id = 't' + (++_tid);
    var el = document.createElement('div');
    el.id  = id;
    el.className = 'tk tk-' + type.charAt(0);
    el.innerHTML =
        '<span class="tdot"></span>' +
        '<span class="tmsg">' + msg + '</span>' +
        '<span class="tx">&times;</span>';
    el.onclick = function(){ closeMsg(id); };
    document.getElementById('tc').appendChild(el);
    _curToast = el;
    requestAnimationFrame(function(){
        requestAnimationFrame(function(){ el.classList.add('in'); });
    });
    el._auto = setTimeout(function(){ closeMsg(id); }, ms);
}
function closeMsg(id) {
    var el = document.getElementById(id);
    if (!el) return;
    clearTimeout(el._auto);
    if (_curToast === el) _curToast = null;
    el.classList.remove('in');
    el.classList.add('out');
    setTimeout(function(){ if(el.parentNode) el.parentNode.removeChild(el); }, 300);
}

/* ════ QTY CHANGE — không toast, không reload ════ */
function changeQty(id, action, unitPrice) {
    var qEl = document.getElementById('qty-'   + id);
    var pEl = document.getElementById('price-' + id);
    var dB  = document.getElementById('dec-'   + id);
    var iB  = document.getElementById('inc-'   + id);
    var cur = parseInt(qEl.innerText, 10);
    if (action === 'dec' && cur <= 1) return;
    var nxt = action === 'inc' ? cur + 1 : cur - 1;
    qEl.innerText = nxt;
    qEl.classList.remove('fl'); void qEl.offsetWidth; qEl.classList.add('fl');
    pEl.innerText = fmt(unitPrice * nxt);
    recalc();
    dB.classList.add('busy'); iB.classList.add('busy');
    var xhr = new XMLHttpRequest();
    xhr.open('GET','UpdateCartQtyServlet?id='+id+'&action='+action,true);
    xhr.timeout = 8000;
    xhr.onreadystatechange = function(){
        if(xhr.readyState !== 4) return;
        dB.classList.remove('busy'); iB.classList.remove('busy');
        if(xhr.status >= 400){
            qEl.innerText = cur; pEl.innerText = fmt(unitPrice*cur); recalc();
        }
    };
    xhr.ontimeout = function(){
        dB.classList.remove('busy'); iB.classList.remove('busy');
        qEl.innerText = cur; pEl.innerText = fmt(unitPrice*cur); recalc();
    };
    xhr.send();
}

/* ════ REMOVE — xoá ngay, không hỏi ════ */
function doRemove(id, btn) {
    var card = document.getElementById('card-' + id);
    if (!card) return;
    card.classList.add('removing');
    var xhr = new XMLHttpRequest();
    xhr.open('GET','RemoveCartItemServlet?id='+id,true);
    xhr.onreadystatechange = function(){
        if(xhr.readyState !== 4) return;
        setTimeout(function(){
            if(card.parentNode) card.parentNode.removeChild(card);
            recalc();
            if(gCount === 0) {
                gDiscount = 0;
                document.getElementById('dis-val').innerText = '—';
                document.getElementById('discount-amount-input').value = 0;
            }
            gCount--;
            var cntEl = document.getElementById('cnt-display');
            if(cntEl) cntEl.innerText = gCount;
            document.getElementById('cart-status').innerText =
                gCount === 0 ? 'GIỎ HÀNG TRỐNG' : 'BẠN CÓ ' + gCount + ' SẢN PHẨM';
            if(gCount === 0){
                var ci = document.getElementById('cart-items');
                ci.innerHTML =
                    '<div class="empty-cart" id="empty-state">' +
                    '<svg viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">' +
                    '<path d="M20 38h80l-10 52H30L20 38z" fill="rgba(0,240,255,0.08)" stroke="#00f0ff" stroke-width="2.5" stroke-linejoin="round"/>' +
                    '<path d="M38 38C38 26 45 18 60 18s22 8 22 20" stroke="#00f0ff" stroke-width="2.5" stroke-linecap="round" fill="none"/>' +
                    '<circle cx="40" cy="96" r="5" fill="none" stroke="#00f0ff" stroke-width="2"/>' +
                    '<circle cx="80" cy="96" r="5" fill="none" stroke="#00f0ff" stroke-width="2"/>' +
                    '<line x1="35" y1="55" x2="85" y2="55" stroke="rgba(0,240,255,0.3)" stroke-width="1.5" stroke-dasharray="4 3"/>' +
                    '<line x1="37" y1="68" x2="83" y2="68" stroke="rgba(0,240,255,0.2)" stroke-width="1.5" stroke-dasharray="4 3"/>' +
                    '<line x1="60" y1="44" x2="60" y2="56" stroke="rgba(0,240,255,0.5)" stroke-width="2" stroke-linecap="round"/>' +
                    '<line x1="54" y1="50" x2="66" y2="50" stroke="rgba(0,240,255,0.5)" stroke-width="2" stroke-linecap="round"/>' +
                    '</svg>' +
                    '<p>Giỏ hàng của bạn đang trống</p>' +
                    '<a href="index.jsp">Tiếp tục mua sắm</a>' +
                    '</div>';
            }
        }, 320);
    };
    xhr.onerror = function(){
        card.classList.remove('removing');
        showMsg('Không thể xóa. Thử lại.','error');
    };
    xhr.send();
}

/* ════ RECALC ════ */
function recalc(){
    var sum=0;
    var els=document.querySelectorAll('[id^="price-"]');
    for(var i=0;i<els.length;i++){
        var v=parseFloat(els[i].innerText.replace(/[^\d]/g,''));
        if(!isNaN(v)) sum+=v;
    }
    gTotal=sum; render();
}
function render(){
    var fin=Math.max(0,gTotal-gDiscount);
    var s=document.getElementById('subtotal');
    var t=document.getElementById('total-display');
    if(s) s.innerText=fmt(gTotal);
    if(t) t.innerText=fmt(fin);
    var dInput = document.getElementById('discount-amount-input');
    if(dInput) dInput.value = gDiscount;
}
function fmt(n){ return Math.round(n).toLocaleString('vi-VN')+'đ'; }

/* ════ PAY TOGGLE ════ */
function selPay(method,lbl){
    var all=document.querySelectorAll('.pay-opt');
    for(var i=0;i<all.length;i++) all[i].classList.remove('sel');
    lbl.classList.add('sel');
    var bd=document.getElementById('bank-detail');
    if(method==='bank') bd.classList.add('show');
    else bd.classList.remove('show');
}

/* ════ COPY ════ */
function doCopy(elId,btn){
    var txt=document.getElementById(elId).innerText;
    var orig=btn.innerText;
    function done(){
        btn.innerText='ĐÃ SAO CHÉP';
        btn.style.background='var(--primary)';btn.style.color='#000';
        showMsg('Đã sao chép: '+txt,'success',2000);
        setTimeout(function(){btn.innerText=orig;btn.style.background='';btn.style.color='';},2000);
    }
    if(navigator.clipboard&&navigator.clipboard.writeText){
        navigator.clipboard.writeText(txt).then(done).catch(function(){ showMsg('Không thể sao chép.','error'); });
    } else {
        var ta=document.createElement('textarea');
        ta.value=txt;ta.style.position='fixed';ta.style.opacity='0';
        document.body.appendChild(ta);ta.select();document.execCommand('copy');
        document.body.removeChild(ta);done();
    }
}

/* ════ PROMOS TỰ ĐỘNG LẤY TỪ DATABASE ════ */
var PROMOS = {
<%
    // Đoạn này dùng Java để in mã từ DB ra thành đối tượng JavaScript
    try (Connection conn = DBConnection.getConnection()) {
        String sql = "SELECT ma_code, phan_tram_giam FROM magiamgia WHERE ngay_het_han > NOW() AND trang_thai = 1";
        Statement st = conn.createStatement();
        ResultSet rs = st.executeQuery(sql);
        while(rs.next()){
%>
    '<%= rs.getString("ma_code") %>': {
        pct: <%= rs.getDouble("phan_tram_giam") %>, 
        lbl: 'Giảm <%= (int)(rs.getDouble("phan_tram_giam") * 100) %>%'
    },
<%
        }
    } catch(Exception e) { 
        // Nếu lỗi DB thì để trống hoặc log ra
    }
%>
};
function applyPromo(){
    var code=document.getElementById('promo-input').value.trim().toUpperCase();
    var dEl=document.getElementById('dis-val');
    if(!code){showMsg('Nhập mã giảm giá trước.','info');return;}
    if(PROMOS[code]){
        gDiscount=gTotal*PROMOS[code].pct;
        dEl.innerText='-'+fmt(gDiscount);dEl.style.color='var(--green)';
        render(); showMsg('Áp dụng thành công: '+PROMOS[code].lbl,'success');
    } else {
        gDiscount=0;dEl.innerText='—';render();
        showMsg('Mã "'+code+'" không hợp lệ hoặc đã hết hạn.','error');
    }
}
document.getElementById('promo-input').addEventListener('keydown',function(e){
    if(e.key==='Enter'){e.preventDefault();applyPromo();}
});

/* ════ LIVE VALIDATE ════ */
function liveChk(el,min){
    if(el.value.trim().length>=min){el.classList.remove('err');el.classList.add('ok');}
    else el.classList.remove('ok');
}
function livePh(el){
    if(/^(0|\+84)(3|5|7|8|9)[0-9]{8}$/.test(el.value.replace(/\s/g,''))){
        el.classList.remove('err');el.classList.add('ok');
    } else el.classList.remove('ok');
}
document.getElementById('phone').addEventListener('input',function(){
    var ck=document.getElementById('ck-val');
    if(ck) ck.innerText='VENN '+(this.value||'[Số điện thoại]');
});

/* ════ CHECKOUT ════ */
function doCheckout(){
    if(gCount===0){
        showMsg('Giỏ hàng trống. Thêm sản phẩm trước khi thanh toán.','info');
        return;
    }
    var fn=document.getElementById('fullname');
    var ph=document.getElementById('phone');
    var ad=document.getElementById('address');
    var errs=[];
    fn.classList.remove('err','ok');ph.classList.remove('err','ok');ad.classList.remove('err','ok');
    if(fn.value.trim().length<2){
        fn.classList.add('err');
        errs.push('Họ và tên phải có ít nhất 2 ký tự');
    } else fn.classList.add('ok');
    if(!/^(0|\+84)(3|5|7|8|9)[0-9]{8}$/.test(ph.value.replace(/\s/g,''))){
        ph.classList.add('err');
        errs.push('Số điện thoại không đúng định dạng (VD: 0901234567)');
    } else ph.classList.add('ok');
    if(ad.value.trim().length<10){
        ad.classList.add('err');
        errs.push('Địa chỉ cần chi tiết hơn (tối thiểu 10 ký tự)');
    } else ad.classList.add('ok');

    if(errs.length>0){
        showMsg(errs[0],'error',5000);
        var fe=document.querySelector('.inp.err');
        if(fe) fe.scrollIntoView({behavior:'smooth',block:'center'});
        return;
    }

    var btn=document.getElementById('btn-co');
    btn.innerHTML='<span class="ld"></span>ĐANG XỬ LÝ...';
    btn.disabled=true;

    setTimeout(function(){
        document.getElementById('success-overlay').classList.add('show');
        setTimeout(function(){
            document.getElementById('checkout-form').submit();
        },2400);
    },600);
}
</script>
</body>
</html>
