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
.tk-s{background:rgba(8,28,16,.92);border:1.5px solid rgba(52,199,89,.5);color:#ccffe0;}
.tk-s .tdot{background:#34c759;box-shadow:0 0 8px rgba(52,199,89,.85);}
.tk-e{background:rgba(28,8,8,.92);border:1.5px solid rgba(255,59,48,.5);color:#ffd4d4;}
.tk-e .tdot{background:#ff5f57;box-shadow:0 0 8px rgba(255,59,48,.85);}
.tk-i{background:rgba(4,18,28,.92);border:1.5px solid rgba(0,240,255,.38);color:#cdf4ff;}
.tk-i .tdot{background:#00f0ff;box-shadow:0 0 8px rgba(0,240,255,.75);}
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
.item-card.removing{
    opacity:0;transform:translateX(40px) scale(.96);
    transition:all .3s ease-in;pointer-events:none;
}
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

/* ════ EMPTY CART ════ */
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

/* ════ CHECKOUT BUTTON ════ */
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
.success-box h2{font-size:24px;font-weight:800;color:#fff;margin-bottom:12px;letter-spacing:.3px;}
.success-box .sub{color:rgba(255,255,255,.45);font-size:14px;line-height:1.7;margin-bottom:28px;}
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

/* ════ BANK POPUP MODAL - RE-DESIGN (HORIZONTAL) ════ */
#bank-modal {
    display: none;
    position: fixed; inset: 0; z-index: 99997;
    background: rgba(6, 17, 21, 0.85);
    backdrop-filter: blur(15px);
    align-items: center; justify-content: center;
    padding: 40px; /* Tạo khoảng cách an toàn với 4 lề màn hình */
}

#bank-modal.show { display: flex; animation: fadeIn .35s ease; }

.bank-modal-box {
    position: relative;
    max-width: 850px; /* Tăng chiều rộng để tạo hình chữ nhật ngang */
    width: 100%;
    background: linear-gradient(155deg, rgba(4, 20, 30, 0.98) 0%, rgba(2, 14, 22, 0.96) 100%);
    border: 1px solid rgba(0, 240, 255, 0.25);
    border-radius: 32px;
    padding: 45px;
    box-shadow: 0 50px 100px rgba(0,0,0,0.9), inset 0 1px 0 rgba(255,255,255,0.05);
    
    /* Layout chia 2 cột trên PC */
    display: grid;
    grid-template-columns: 1.2fr 1fr; 
    gap: 40px;
    align-items: start;
    animation: popIn .45s cubic-bezier(.175, .885, .32, 1.275);
}

/* Nút đóng lăng kính */
.bank-modal-close {
    position: absolute; top: 20px; right: 20px;
    width: 38px; height: 38px; border-radius: 50%;
    background: rgba(255, 255, 255, 0.05); border: 1px solid var(--border);
    color: #fff; cursor: pointer; display: flex; align-items: center; justify-content: center;
    transition: all .3s; z-index: 10;
}
.bank-modal-close:hover { background: var(--red); transform: rotate(90deg); }

/* Cột trái: Thông tin */
.bank-modal-left { display: flex; flex-direction: column; }

.bank-modal-header { text-align: left; margin-bottom: 25px; }
.bank-modal-header h3 { font-size: 24px; font-weight: 800; color: var(--primary); margin-bottom: 5px; }

.bank-details-list { margin-top: 10px; }
.brow {
    display: flex; justify-content: space-between; align-items: center;
    padding: 15px 0; border-bottom: 1px solid rgba(255,255,255,0.05);
}

.bank-amount {
    margin: 25px 0; padding: 20px;
    background: rgba(0,240,255,0.05); border: 1px solid rgba(0,240,255,0.15);
    border-radius: 20px; text-align: center;
}
.bank-amount .val { font-size: 32px; font-weight: 900; color: var(--primary); }

/* Cột phải: QR & Button */
.bank-modal-right {
    display: flex; flex-direction: column; gap: 20px;
    height: 100%; justify-content: center;
}

.qr-box {
    flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center;
    background: rgba(255,255,255,0.03); border-radius: 20px;
    border: 2px dashed rgba(0,240,255,0.15); padding: 30px;
}
.qr-box i { font-size: 50px; color: var(--primary); opacity: 0.2; margin-bottom: 15px; }

/* Responsive cho điện thoại: quay về 1 cột */
@media (max-width: 850px) {
    .bank-modal-box { 
        grid-template-columns: 1fr; 
        max-width: 450px; 
        padding: 30px;
        max-height: 90vh;
        overflow-y: auto;
    }
    #bank-modal { padding: 20px; }
}
/* ════ FIX CSS BUTTONS ════ */

/* Nút Sao chép (Pill Style) */
.copy-btn {
    background: rgba(0, 240, 255, 0.1);
    border: 1px solid rgba(0, 240, 255, 0.3);
    color: #00f0ff;
    padding: 4px 12px;
    border-radius: 8px;
    font-size: 10px;
    font-weight: 800;
    cursor: pointer;
    margin-left: 10px;
    text-transform: uppercase;
    transition: all 0.2s ease;
    display: inline-flex;
    align-items: center;
}

.copy-btn:hover {
    background: #00f0ff;
    color: #000;
    box-shadow: 0 0 15px rgba(0, 240, 255, 0.4);
    transform: translateY(-1px);
}

/* Nút Đã chuyển khoản xong (Neon Full) */
.btn-bank-confirm {
    width: 100%;
    padding: 16px;
    margin-top: 15px;
    background: #00f0ff; /* Màu Cyan đặc trưng */
    color: #001a2c;      /* Chữ tối cho nổi */
    border: none;
    border-radius: 12px;
    font-weight: 900;
    font-size: 13px;
    text-transform: uppercase;
    letter-spacing: 1px;
    cursor: pointer;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 10px;
    transition: all 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}

.btn-bank-confirm:hover {
    background: #ffffff;
    transform: scale(1.02);
    box-shadow: 0 0 25px rgba(0, 240, 255, 0.5);
}

.btn-bank-confirm:active {
    transform: scale(0.98);
}
.copy-btn:active {
    transform: scale(0.95); /* Nhấn vào thì thu nhỏ lại xíu rồi nảy ra */
    background: rgba(0, 240, 255, 0.2); /* Giữ nguyên tông màu */
}
</style>
</head>
<body>

<!-- ════ TOAST CONTAINER ════ -->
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

<!-- ════ BANK TRANSFER POPUP MODAL ════ -->
<div id="bank-modal">
    <div class="bank-modal-box">
        <button type="button" class="bank-modal-close" onclick="closeBankModal()">
            <i class="fas fa-times"></i>
        </button>

        <div class="bank-modal-left">
            <div class="bank-modal-header">
                <h3>Thông tin chuyển khoản</h3>
                <p>VENNSHOP · THANH TOÁN AN TOÀN</p>
            </div>

            <div class="bank-details-list">
                <div class="brow">
                    <span class="blbl">Ngân hàng</span>
                    <span class="bval">Vietcombank (VCB)</span>
                </div>
                <div class="brow">
                    <span class="blbl">Số tài khoản</span>
                    <span class="bval">
                        <span id="stk">1234567890</span>
                        <button type="button" class="copy-btn" onclick="doCopy('stk',this)">SAO CHÉP</button>
                    </span>
                </div>
                <div class="brow">
                    <span class="blbl">Chủ tài khoản</span>
                    <span class="bval">VENN SHOP</span>
                </div>
                <div class="brow">
                    <span class="blbl">Nội dung CK</span>
                    <span class="bval">
                        <span id="ck-val">VENN [Số điện thoại]</span>
                        <button type="button" class="copy-btn" onclick="doCopy('ck-val',this)">SAO CHÉP</button>
                    </span>
                </div>
                <div class="bank-amount">
                    <div class="lbl">SỐ TIỀN CẦN CHUYỂN</div>
                    <div class="val" id="modal-total-display">—</div>
                </div>
            </div>
        </div>

        <div class="bank-modal-right">
            <div class="qr-box">
                <i class="fas fa-qrcode"></i>
                <p style="opacity: 0.5; font-size: 13px;">Quét mã QR để thanh toán nhanh</p>
            </div>

            <button type="button" class="btn-bank-confirm" onclick="confirmBankTransfer()">
                <i class="fas fa-check-circle" style="margin-right:8px;"></i> ĐÃ CHUYỂN KHOẢN XONG
            </button>
            <p class="btn-bank-note" style="text-align: center; font-size: 11px; opacity: 0.3;">
                Hệ thống sẽ kiểm tra sau khi bạn nhấn xác nhận
            </p>
        </div>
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
                		    "SELECT gh.*, sp.tensp, " +
                		    "COALESCE(spct.hinhanh_bien_the, sp.hinhanh) AS hinhanh, " +
                		    // ✅ Chỗ này quan trọng: Tính giá sau khi giảm ngay tại đây
                		    "(COALESCE(spct.gia, sp.gia) * (100 - COALESCE(spct.giamgia, 0)) / 100) AS gia_thuc_te, " +
                		    "sz.ten_size, m.ten_mau " +
                		    "FROM giohang gh " +
                		    "JOIN sanpham sp ON gh.sanpham_id = sp.id " +
                		    "LEFT JOIN sanpham_chitiet spct ON spct.sanpham_id = gh.sanpham_id " +
                		    "AND spct.mau_id = gh.mau_id " +
                		    "AND spct.size_id = gh.size_id " +
                		    "LEFT JOIN size sz ON gh.size_id = sz.id " +
                		    "LEFT JOIN mau m ON gh.mau_id = m.id " +
                		    "WHERE gh.khachhang_id = ?";
                    PreparedStatement ps = conn.prepareStatement(sql);
                    ps.setInt(1, customerID);
                    ResultSet rs = ps.executeQuery();
                    while (rs.next()) {
                        count++;
                        // ✅ Đổi từ "gia" thành "gia_thuc_te" đã tính ở SQL trên
                        double price   = rs.getDouble("gia_thuc_te"); 
                        int    qty     = rs.getInt("soluong");
                        double itemSum = price * qty;
                        total += itemSum;
                        String imgFile = rs.getString("hinhanh");  // đã lấy đúng từ COALESCE rồi
                        boolean hasImg = (imgFile != null && !imgFile.trim().isEmpty());
                        String imgSt   = hasImg ? "background-image:url('images/" + imgFile.trim() + "');" : "";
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
                    <img width="72" height="72"
     style="opacity:.55;margin-bottom:18px;filter:drop-shadow(0 0 12px rgba(0,240,255,.2));"
     src="data:image/svg+xml,%3Csvg viewBox='0 0 120 120' fill='none' xmlns='http://www.w3.org/2000/svg'%3E%3Cpath d='M20 38h80l-10 52H30L20 38z' fill='rgba(0%2C240%2C255%2C0.08)' stroke='%2300f0ff' stroke-width='2.5' stroke-linejoin='round'/%3E%3Cpath d='M38 38C38 26 45 18 60 18s22 8 22 20' stroke='%2300f0ff' stroke-width='2.5' stroke-linecap='round' fill='none'/%3E%3Ccircle cx='40' cy='96' r='5' fill='none' stroke='%2300f0ff' stroke-width='2'/%3E%3Ccircle cx='80' cy='96' r='5' fill='none' stroke='%2300f0ff' stroke-width='2'/%3E%3Cline x1='35' y1='55' x2='85' y2='55' stroke='rgba(0%2C240%2C255%2C0.3)' stroke-width='1.5' stroke-dasharray='4 3'/%3E%3Cline x1='37' y1='68' x2='83' y2='68' stroke='rgba(0%2C240%2C255%2C0.2)' stroke-width='1.5' stroke-dasharray='4 3'/%3E%3Cline x1='60' y1='44' x2='60' y2='56' stroke='rgba(0%2C240%2C255%2C0.5)' stroke-width='2' stroke-linecap='round'/%3E%3Cline x1='54' y1='50' x2='66' y2='50' stroke='rgba(0%2C240%2C255%2C0.5)' stroke-width='2' stroke-linecap='round'/%3E%3C/svg%3E"
     alt="">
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
    
    <input type="text" id="fullname" name="fullname" class="inp" placeholder="Họ và tên người nhận *">
    <input type="text" id="phone" name="phone" class="inp" placeholder="Số điện thoại nhận hàng *">

    <select id="province" name="province" class="inp" style="cursor:pointer; margin-bottom: 10px;">
        <option value="">Chọn Tỉnh / Thành phố *</option>
    </select>
    
    <select id="ward" name="ward" class="inp" style="cursor:pointer; margin-bottom: 10px;">
        <option value="">Chọn Phường / Xã / Thị trấn *</option>
    </select>

    <textarea id="address" name="address" class="inp" placeholder="Số nhà, tên đường... *" rows="2" style="resize:none;"></textarea>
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
    <span id="ship-fee-display" style="font-weight:700;">0đ</span>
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
                    <span style="display:block;">
                        <span style="display:block;font-weight:700;">Thanh toán khi nhận hàng (COD)</span>
                        <span style="display:block;font-size:11px;color:rgba(255,255,255,.35);margin-top:2px;">Trả tiền mặt khi nhận hàng</span>
                    </span>
                </label>

                <label class="pay-opt" id="lbl-bank" onclick="selPay('bank',this)">
                    <input type="radio" name="pay-method" value="bank">
                    <span style="display:block;">
                        <span style="display:block;font-weight:700;">Chuyển khoản ngân hàng</span>
                        <span style="display:block;font-size:11px;color:rgba(255,255,255,.35);margin-top:2px;">Thanh toán qua tài khoản ngân hàng</span>
                    </span>
                </label>

                <button type="button" id="btn-co" class="btn-checkout" onclick="doCheckout()">
                    <i class="fas fa-lock" style="margin-right:8px;font-size:11px;"></i>XÁC NHẬN THANH TOÁN
                </button>
                <input type="hidden" id="ship-fee-input" name="shipFee" value="0">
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
var gTotal     = <%= total %>;
var gDiscount  = 0;
var gCount     = <%= count %>;
var gShipFee   = 0;
var _tid       = 0;
var _curToast  = null;
var gPayMethod = 'cod';

/* ════ FORMAT SỐ ════ */
function fmt(n) {
    return Math.round(n).toLocaleString('vi-VN') + 'đ';
}

/* ════ RENDER — tính toán & cập nhật toàn bộ UI ════ */
function render() {
    var pSel  = document.getElementById('province');
    var pCode = pSel ? pSel.value : "";

    // Tính phí ship
    gShipFee = 0;
    if (gTotal > 0 && pCode !== "") {
        gShipFee = (pCode === "40") ? 20000 : 35000;
    }
    // Freeship đơn >= 1.000.000đ
    if (gTotal >= 1000000) gShipFee = 0;

    var fin = Math.max(0, gTotal - gDiscount + gShipFee);

    // Cập nhật giao diện
    var subEl  = document.getElementById('subtotal');
    var totEl  = document.getElementById('total-display');
    var shipEl = document.getElementById('ship-fee-display');

    if (subEl)  subEl.innerText  = fmt(gTotal);
    if (totEl)  totEl.innerText  = fmt(fin);

    if (shipEl) {
        if (gTotal === 0 || pCode === "") {
            shipEl.innerText   = '0đ';
            shipEl.style.color = '#fff';
        } else if (gShipFee === 0) {
            shipEl.innerText   = 'Miễn phí';
            shipEl.style.color = 'var(--green)';
        } else {
            shipEl.innerText   = fmt(gShipFee);
            shipEl.style.color = '#fff';
        }
    }

    // Cập nhật input ẩn gửi lên Servlet
    var shipInp = document.getElementById('ship-fee-input');
    var disInp  = document.getElementById('discount-amount-input');
    if (shipInp) shipInp.value = gShipFee;
    if (disInp)  disInp.value  = gDiscount;
}

/* ════ RECALC — tính lại gTotal từ các item rồi gọi render ════ */
function recalc() {
    var sum  = 0;
    var els  = document.querySelectorAll('[id^="price-"]');
    for (var i = 0; i < els.length; i++) {
        var v = parseFloat(els[i].innerText.replace(/[^\d]/g, ''));
        if (!isNaN(v)) sum += v;
    }
    gTotal = sum;

    // Cập nhật số đếm sản phẩm
    var cntEl = document.getElementById('cnt-display');
    if (cntEl) cntEl.innerText = gCount;

    // Reset discount nếu giỏ trống
    if (gCount === 0) {
        gDiscount = 0;
        var dEl = document.getElementById('dis-val');
        if (dEl) { dEl.innerText = '—'; dEl.style.color = ''; }
    }

    render();
}

/* ════ LOAD ADDRESS API ════ */
document.addEventListener("DOMContentLoaded", function () {
    // Cập nhật trạng thái giỏ hàng
    var statusEl = document.getElementById('cart-status');
    if (statusEl) {
        statusEl.innerText = gCount === 0
            ? 'GIỎ HÀNG TRỐNG'
            : 'BẠN CÓ ' + gCount + ' SẢN PHẨM TRONG GIỎ HÀNG';
    }

    // Tải tỉnh/thành phố
    var pSel = document.getElementById('province');
    var wSel = document.getElementById('ward');

    if (pSel) {
        fetch('https://provinces.open-api.vn/api/p/')
            .then(function (res) { return res.json(); })
            .then(function (data) {
                data.forEach(function (p) {
                    pSel.add(new Option(p.name, p.code));
                });
            })
            .catch(function (err) { console.error("Lỗi tải tỉnh thành:", err); });

        pSel.onchange = function () {
            if (!wSel) return;
            wSel.length = 1;
            wSel.options[0].text = "Đang tải danh sách xã...";

            if (this.value !== "") {
                var code = this.value;
                fetch('https://provinces.open-api.vn/api/p/' + code + '?depth=3')
                    .then(function (res) { return res.json(); })
                    .then(function (data) {
                        wSel.options[0].text = "Chọn Phường / Xã / Thị trấn *";
                        if (data.districts) {
                            data.districts.forEach(function (d) {
                                if (d.wards) {
                                    d.wards.forEach(function (w) {
                                        wSel.add(new Option(w.name + " (" + d.name + ")", w.code));
                                    });
                                }
                            });
                        }
                    })
                    .catch(function (err) { console.error("Lỗi tải xã:", err); });
            } else {
                wSel.options[0].text = "Chọn Phường / Xã / Thị trấn *";
            }

            render(); // Tính lại phí ship khi đổi tỉnh
        };
    }

    render(); // Render lần đầu
});

/* ════ TOAST ════ */
function showMsg(msg, type, ms) {
    if (!type) type = 'info';
    if (!ms)   ms   = 4000;
    if (_curToast) {
        var old = _curToast;
        clearTimeout(old._auto);
        old.classList.remove('in');
        old.classList.add('out');
        setTimeout(function () { if (old.parentNode) old.parentNode.removeChild(old); }, 260);
    }
    var id = 't' + (++_tid);
    var el = document.createElement('div');
    el.id  = id;
    el.className = 'tk tk-' + type.charAt(0);
    el.innerHTML =
        '<span class="tdot"></span>' +
        '<span class="tmsg">' + msg + '</span>' +
        '<span class="tx">&times;</span>';
    el.onclick = function () { closeMsg(id); };
    document.getElementById('tc').appendChild(el);
    _curToast = el;
    requestAnimationFrame(function () {
        requestAnimationFrame(function () { el.classList.add('in'); });
    });
    el._auto = setTimeout(function () { closeMsg(id); }, ms);
}

function closeMsg(id) {
    var el = document.getElementById(id);
    if (!el) return;
    clearTimeout(el._auto);
    if (_curToast === el) _curToast = null;
    el.classList.remove('in');
    el.classList.add('out');
    setTimeout(function () { if (el.parentNode) el.parentNode.removeChild(el); }, 300);
}

/* ════ QTY CHANGE ════ */
function changeQty(id, action, unitPrice) {
    var qEl = document.getElementById('qty-'   + id);
    var pEl = document.getElementById('price-' + id);
    var dB  = document.getElementById('dec-'   + id);
    var iB  = document.getElementById('inc-'   + id);
    var cur = parseInt(qEl.innerText, 10);
    if (action === 'dec' && cur <= 1) return;
    var nxt = action === 'inc' ? cur + 1 : cur - 1;

    qEl.innerText = nxt;
    qEl.classList.remove('fl');
    void qEl.offsetWidth;
    qEl.classList.add('fl');
    pEl.innerText = fmt(unitPrice * nxt);
    recalc();

    dB.classList.add('busy');
    iB.classList.add('busy');
    var xhr = new XMLHttpRequest();
    xhr.open('GET', 'UpdateCartQtyServlet?id=' + id + '&action=' + action, true);
    xhr.timeout = 8000;
    xhr.onreadystatechange = function () {
        if (xhr.readyState !== 4) return;
        dB.classList.remove('busy');
        iB.classList.remove('busy');
        if (xhr.status >= 400) {
            qEl.innerText = cur;
            pEl.innerText = fmt(unitPrice * cur);
            recalc();
            showMsg('Không thể cập nhật số lượng.', 'error');
        }
    };
    xhr.ontimeout = function () {
        dB.classList.remove('busy');
        iB.classList.remove('busy');
        qEl.innerText = cur;
        pEl.innerText = fmt(unitPrice * cur);
        recalc();
        showMsg('Hết thời gian chờ.', 'error');
    };
    xhr.send();
}

/* ════ REMOVE ════ */
function doRemove(id, btn) {
    var card = document.getElementById('card-' + id);
    if (!card) return;
    card.classList.add('removing');
    var xhr = new XMLHttpRequest();
    xhr.open('GET', 'RemoveCartItemServlet?id=' + id, true);
    xhr.onreadystatechange = function () {
        if (xhr.readyState !== 4) return;
        setTimeout(function () {
            if (card.parentNode) card.parentNode.removeChild(card);
            gCount--;
            recalc();

            var cntEl = document.getElementById('cnt-display');
            if (cntEl) cntEl.innerText = gCount;

            var statusEl = document.getElementById('cart-status');
            if (statusEl) {
                statusEl.innerText = gCount === 0
                    ? 'GIỎ HÀNG TRỐNG'
                    : 'BẠN CÓ ' + gCount + ' SẢN PHẨM';
            }

            if (gCount === 0) {
                var ci = document.getElementById('cart-items');
                ci.innerHTML =
                    '<div class="empty-cart" id="empty-state">' +
                    '<svg viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">' +
                    '<path d="M20 38h80l-10 52H30L20 38z" fill="rgba(0,240,255,0.08)" stroke="#00f0ff" stroke-width="2.5" stroke-linejoin="round"/>' +
                    '<path d="M38 38C38 26 45 18 60 18s22 8 22 20" stroke="#00f0ff" stroke-width="2.5" stroke-linecap="round" fill="none"/>' +
                    '<circle cx="40" cy="96" r="5" fill="none" stroke="#00f0ff" stroke-width="2"/>' +
                    '<circle cx="80" cy="96" r="5" fill="none" stroke="#00f0ff" stroke-width="2"/>' +
                    '</svg>' +
                    '<p>Giỏ hàng của bạn đang trống</p>' +
                    '<a href="index.jsp">Tiếp tục mua sắm</a>' +
                    '</div>';
            }
        }, 320);
    };
    xhr.onerror = function () {
        card.classList.remove('removing');
        showMsg('Không thể xóa. Thử lại.', 'error');
    };
    xhr.send();
}

/* ════ PAY TOGGLE ════ */
function selPay(method, lbl) {
    gPayMethod = method;
    var all = document.querySelectorAll('.pay-opt');
    for (var i = 0; i < all.length; i++) all[i].classList.remove('sel');
    lbl.classList.add('sel');
}

/* ════ COPY ════ */
function doCopy(elId, btn) {
    var txt = document.getElementById(elId).innerText;
    function done() {
        showMsg('Đã sao chép: ' + txt, 'success', 2000);
    }
    if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(txt).then(done).catch(function () {
            showMsg('Không thể sao chép.', 'error');
        });
    } else {
        var ta = document.createElement('textarea');
        ta.value = txt;
        ta.style.position = 'fixed';
        ta.style.opacity  = '0';
        document.body.appendChild(ta);
        ta.select();
        document.execCommand('copy');
        document.body.removeChild(ta);
        done();
    }
}

/* ════ BANK MODAL ════ */
function openBankModal() {
    var fin = Math.max(0, gTotal - gDiscount + gShipFee);
    document.getElementById('modal-total-display').innerText = fmt(fin);
    document.getElementById('bank-modal').classList.add('show');
    document.body.style.overflow = 'hidden';
}
function closeBankModal() {
    document.getElementById('bank-modal').classList.remove('show');
    document.body.style.overflow = '';
}
function confirmBankTransfer() {
    closeBankModal();
    document.getElementById('success-overlay').classList.add('show');
    setTimeout(function () {
        document.getElementById('checkout-form').submit();
    }, 2400);
}
document.getElementById('bank-modal').addEventListener('click', function (e) {
    if (e.target === this) closeBankModal();
});

/* ════ PROMO ════ */
var PROMOS = {
<%
    try (Connection conn = DBConnection.getConnection()) {
        String sql = "SELECT ma_code, phan_tram_giam FROM magiamgia WHERE ngay_het_han > NOW() AND trang_thai = 1";
        Statement st = conn.createStatement();
        ResultSet rs = st.executeQuery(sql);
        while (rs.next()) {
%>
    '<%= rs.getString("ma_code") %>': {
        pct: <%= rs.getDouble("phan_tram_giam") %>,
        lbl: 'Giảm <%= (int)(rs.getDouble("phan_tram_giam") * 100) %>%'
    },
<%
        }
    } catch (Exception e) { }
%>
};

function applyPromo() {
    var code = document.getElementById('promo-input').value.trim().toUpperCase();
    var dEl  = document.getElementById('dis-val');
    if (!code) { showMsg('Nhập mã giảm giá trước.', 'info'); return; }
    if (PROMOS[code]) {
        gDiscount         = gTotal * PROMOS[code].pct;
        dEl.innerText     = '-' + fmt(gDiscount);
        dEl.style.color   = 'var(--green)';
        render();
        showMsg('Áp dụng thành công: ' + PROMOS[code].lbl, 'success');
    } else {
        gDiscount       = 0;
        dEl.innerText   = '—';
        dEl.style.color = '';
        render();
        showMsg('Mã "' + code + '" không hợp lệ hoặc đã hết hạn.', 'error');
    }
}
document.getElementById('promo-input').addEventListener('keydown', function (e) {
    if (e.key === 'Enter') { e.preventDefault(); applyPromo(); }
});

/* ════ PHONE → NỘI DUNG CK ════ */
document.getElementById('phone').addEventListener('input', function () {
    var ck = document.getElementById('ck-val');
    if (ck) ck.innerText = 'VENN ' + (this.value || '[Số điện thoại]');
});

/* ════ CHECKOUT ════ */
function doCheckout() {
    if (gCount === 0) {
        showMsg('Giỏ hàng trống. Thêm sản phẩm trước khi thanh toán.', 'info');
        return;
    }
    var fn = document.getElementById('fullname');
    var ph = document.getElementById('phone');
    var ad = document.getElementById('address');
    var pv = document.getElementById('province');
    var wd = document.getElementById('ward');

    fn.classList.remove('err', 'ok');
    ph.classList.remove('err', 'ok');
    ad.classList.remove('err', 'ok');

    var errs = [];

    if (fn.value.trim().length < 2) {
        fn.classList.add('err');
        errs.push('Họ và tên phải có ít nhất 2 ký tự');
    } else fn.classList.add('ok');

    if (!/^(0|\+84)(3|5|7|8|9)[0-9]{8}$/.test(ph.value.replace(/\s/g, ''))) {
        ph.classList.add('err');
        errs.push('Số điện thoại không đúng định dạng (VD: 0901234567)');
    } else ph.classList.add('ok');

    if (!pv || pv.value === '') {
        errs.push('Vui lòng chọn Tỉnh / Thành phố');
    }

    if (!wd || wd.value === '') {
        errs.push('Vui lòng chọn Phường / Xã / Thị trấn');
    }

    if (ad.value.trim().length < 10) {
        ad.classList.add('err');
        errs.push('Địa chỉ cần chi tiết hơn (tối thiểu 10 ký tự)');
    } else ad.classList.add('ok');

    if (errs.length > 0) {
        showMsg(errs[0], 'error', 5000);
        var fe = document.querySelector('.inp.err');
        if (fe) fe.scrollIntoView({ behavior: 'smooth', block: 'center' });
        return;
    }

    // Đảm bảo input ẩn đúng trước khi submit
    render();

    if (gPayMethod === 'bank') {
        openBankModal();
        return;
    }

    // COD
    var btn = document.getElementById('btn-co');
    btn.innerHTML = '<span class="ld"></span>ĐANG XỬ LÝ...';
    btn.disabled  = true;

    setTimeout(function () {
        document.getElementById('success-overlay').classList.add('show');
        setTimeout(function () {
            document.getElementById('checkout-form').submit();
        }, 2400);
    }, 600);
}
</script>
</body>
</html>
