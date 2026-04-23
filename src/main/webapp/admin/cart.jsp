<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<% 
    request.setCharacterEncoding("UTF-8"); 
    response.setCharacterEncoding("UTF-8"); 
%>
<%@ page import="java.sql.*,util.DBConnection"%>

<jsp:include page="menu.jsp"/>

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

/* ── LAYOUT ── */
.content {
    margin-left: 260px;
    padding: 36px 40px;
    position: relative; z-index: 1;
}

.page-header { margin-bottom: 28px; }
.page-title  { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub    { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* ── TABLE CARD ── */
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
    overflow: hidden;
}

table { width: 100%; border-collapse: collapse; }
thead tr {
    background: rgba(255,255,255,0.06);
    border-bottom: 1px solid rgba(255,255,255,0.08);
}
th {
    padding: 13px 18px;
    font-size: 11px; font-weight: 500;
    letter-spacing: 0.08em; text-transform: uppercase;
    color: rgba(255,255,255,0.36);
    text-align: left;
}
th.center { text-align: center; }
td {
    padding: 14px 18px;
    font-size: 13px;
    color: rgba(255,255,255,0.78);
    border-bottom: 1px solid rgba(255,255,255,0.05);
    vertical-align: middle;
}
tr:last-child td { border-bottom: none; }
tbody tr { transition: background 0.15s; }
tbody tr:hover { background: rgba(255,255,255,0.04); }

.id-cell   { color: rgba(255,255,255,0.28); font-size: 12px; }
.name-cell { font-weight: 500; color: #fff; }
.user-cell { font-weight: 600; color: #60b0ff; }
.qty-cell  { font-weight: 600; color: #a8ffcd; font-size: 15px; text-align: center; }
.date-cell { font-size: 11px; color: rgba(255,255,255,0.38); }
.center-cell { text-align: center; }

/* ── PILLS ── */
.pill {
    display: inline-block;
    padding: 3px 11px; border-radius: 20px;
    font-size: 11px; font-weight: 600;
}
.pill-size  { background: rgba(0,120,255,0.12); color: #70b8ff; border: 1px solid rgba(0,120,255,0.22); }
.pill-color { background: rgba(255,100,200,0.10); color: #ff90d8; border: 1px solid rgba(255,100,200,0.22); }
.pill-date  { background: rgba(255,255,255,0.05); color: rgba(255,255,255,0.38); border: 1px solid rgba(255,255,255,0.09); }

/* ── ROW BUTTONS ── */
.actions { display: flex; justify-content: center; gap: 7px; }
.btn-row {
    width: 34px; height: 34px; border-radius: 10px;
    display: flex; align-items: center; justify-content: center;
    cursor: pointer; font-size: 14px; transition: all 0.2s;
    border: none;
}
.btn-row-remind {
    background: rgba(0,120,255,0.14);
    border: 1px solid rgba(0,120,255,0.28) !important;
    color: #60b0ff;
    font-size: 30px;
}
.btn-row-remind:hover { background: rgba(0,120,255,0.28); transform: scale(1.1); }
.btn-row-delete {
    background: rgba(255,60,60,0.12);
    border: 1px solid rgba(255,80,80,0.22) !important;
    color: #ff7070;
    font-size: 14px;
}
.btn-row-delete:hover { background: rgba(255,60,60,0.26); transform: scale(1.1); }

/* ── TOAST ── */
.toast {
    position: fixed; top: 28px; right: 28px;
    padding: 14px 22px; border-radius: 16px;
    backdrop-filter: blur(24px); z-index: 9999;
    font-size: 13px; font-weight: 500;
    display: none; align-items: center; gap: 10px;
    min-width: 260px;
    animation: slideInToast 0.35s ease;
    font-family: 'Outfit', sans-serif;
}
.toast.success {
    background: rgba(0,220,140,0.12);
    border: 1px solid rgba(0,220,140,0.30);
    color: #40e0a0;
    box-shadow: 0 0 28px rgba(0,200,120,0.14);
}
.toast.error {
    background: rgba(255,60,60,0.12);
    border: 1px solid rgba(255,80,80,0.28);
    color: #ff7070;
    box-shadow: 0 0 28px rgba(255,60,60,0.14);
}
@keyframes slideInToast {
    from { transform: translateX(110%); opacity: 0; }
    to   { transform: translateX(0);    opacity: 1; }
}

/* ── CONFIRM POPUP ── */
.popup {
    position: fixed; inset: 0;
    background: rgba(0,8,24,0.72);
    backdrop-filter: blur(8px);
    -webkit-backdrop-filter: blur(8px);
    z-index: 200;
    display: none;
    align-items: center; justify-content: center;
}
.popup-box {
    width: 420px;
    background: rgba(0,10,30,0.78);
    backdrop-filter: blur(40px) saturate(180%);
    -webkit-backdrop-filter: blur(40px) saturate(180%);
    border: 1px solid rgba(0,120,255,0.20);
    border-radius: 24px;
    padding: 34px;
    box-shadow:
        inset 0 1px 0 rgba(0,160,255,0.20),
        0 40px 80px rgba(0,0,0,0.55);
    text-align: center;
    position: relative; overflow: hidden;
}
.popup-box::before {
    content: '';
    position: absolute; top: -80px; right: -80px;
    width: 200px; height: 200px;
    background: radial-gradient(circle, rgba(0,100,255,0.18) 0%, transparent 70%);
    pointer-events: none;
}
.confirm-icon {
    width: 68px; height: 68px; border-radius: 50%; margin: 0 auto 18px;
    background: rgba(255,60,60,0.10); border: 2px solid rgba(255,80,80,0.35);
    display: flex; align-items: center; justify-content: center;
    font-size: 26px; color: #ff7070;
    animation: pulseRed 2s ease infinite;
}
@keyframes pulseRed {
    0%,100% { box-shadow: 0 0 18px rgba(255,60,60,0.18); }
    50%     { box-shadow: 0 0 36px rgba(255,60,60,0.45); }
}
.confirm-title { font-size: 17px; font-weight: 600; color: #fff; margin-bottom: 8px; }
.confirm-sub   { font-size: 13px; color: rgba(255,255,255,0.42); line-height: 1.6; margin-bottom: 24px; }
.confirm-id    { color: #ff7070; font-weight: 700; }
.confirm-btns  { display: flex; gap: 10px; }
.btn-confirm-cancel {
    flex: 1; padding: 11px; border-radius: 14px;
    background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.10);
    color: rgba(255,255,255,0.5); font-size: 13.5px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif; transition: all 0.2s;
}
.btn-confirm-cancel:hover { background: rgba(255,255,255,0.12); color: #fff; }
.btn-confirm-delete {
    flex: 1; padding: 11px; border-radius: 14px;
    background: linear-gradient(135deg, rgba(255,60,60,0.35), rgba(200,20,20,0.28));
    border: 1px solid rgba(255,80,80,0.28);
    color: #fff; font-size: 13.5px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif; transition: all 0.2s;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.12), 0 4px 18px rgba(255,40,40,0.18);
}
.btn-confirm-delete:hover { background: linear-gradient(135deg, rgba(255,80,80,0.52), rgba(220,30,30,0.42)); transform: translateY(-1px); }

/* Empty */
.empty-cell { text-align: center; padding: 50px 20px; color: rgba(255,255,255,0.28); font-size: 14px; }
</style>

<!-- TOAST -->
<div class="toast" id="toastBox">
    <span id="toastIcon"></span>
    <span id="toastMsg"></span>
</div>

<!-- CONFIRM POPUP -->
<div class="popup" id="confirmPopup">
    <div class="popup-box">
        <div class="confirm-icon">✕</div>
        <div class="confirm-title">Xóa khỏi giỏ hàng</div>
        <div class="confirm-sub">
            Bạn có chắc muốn xóa mục này<br>khỏi giỏ hàng hệ thống?
        </div>
        <div class="confirm-btns">
            <button class="btn-confirm-cancel" onclick="closeConfirm()">Hủy bỏ</button>
            <button class="btn-confirm-delete" id="confirmDeleteBtn">✕ Xóa</button>
        </div>
    </div>
</div>

<div class="prism-accent"></div>

<div class="content">

    <!-- PAGE HEADER -->
    <div class="page-header">
        <div class="page-title">Giỏ hàng hệ thống</div>
        <div class="page-sub">Theo dõi sản phẩm khách đang lưu trong giỏ</div>
    </div>

    <!-- TABLE -->
    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th>Khách hàng</th>
                    <th>Sản phẩm</th>
                    <th class="center">Ngày thêm</th>
                    <th class="center">Size</th>
                    <th class="center">Màu sắc</th>
                    <th class="center">Số lượng</th>
                    <th class="center" style="width:120px;">Hành động</th>
                </tr>
            </thead>
            <tbody>
                <%
                    Connection conn = null;
                    try {
                        conn = DBConnection.getConnection();
                        String sql = "SELECT g.id, g.khachhang_id, g.sanpham_id, t.username, s.tensp, " +
                                     "sz.ten_size, m.ten_mau, g.soluong, g.created_at " +
                                     "FROM giohang g " +
                                     "JOIN taikhoan_khach t ON g.khachhang_id = t.id " +
                                     "JOIN sanpham s ON g.sanpham_id = s.id " +
                                     "JOIN size sz ON g.size_id = sz.id " +
                                     "JOIN mau m ON g.mau_id = m.id " +
                                     "ORDER BY g.created_at DESC";
                        ResultSet rs = conn.prepareStatement(sql).executeQuery();
                        boolean hasData = false;
                        while(rs.next()){
                            hasData = true;
                            java.sql.Timestamp ts = rs.getTimestamp("created_at");
                            String ngayThem = "Vừa xong";
                            if(ts != null) {
                                ngayThem = new java.text.SimpleDateFormat("dd/MM/yyyy").format(ts);
                            }
                %>
                <tr>
                    <td class="user-cell"><%=rs.getString("username")%></td>
                    <td class="name-cell"><%=rs.getString("tensp")%></td>
                    <td class="center-cell"><span class="pill pill-date"><%=ngayThem%></span></td>
                    <td class="center-cell"><span class="pill pill-size"><%=rs.getString("ten_size")%></span></td>
                    <td class="center-cell"><span class="pill pill-color"><%=rs.getString("ten_mau")%></span></td>
                    <td class="qty-cell"><%=rs.getInt("soluong")%></td>
                    <td>
                        <div class="actions">
                            <button class="btn-row btn-row-remind" title="Nhắc nhở khách"
                                    onclick="sendReminder(
    <%=rs.getInt("khachhang_id")%>, 
    <%=rs.getInt("sanpham_id")%>, 
    '<%=rs.getString("tensp").replace("'","\\'")%>'
)">
                                ✉
                            </button>
                            <button class="btn-row btn-row-delete" title="Xóa khỏi giỏ"
                                    onclick="askDelete(<%=rs.getInt("id")%>, this)">
                                ✕
                            </button>
                        </div>
                    </td>
                </tr>
                <%
                        }
                        if(!hasData){
                %>
                <tr><td colspan="7" class="empty-cell">Chưa có khách nào thêm hàng vào giỏ</td></tr>
                <%
                        }
                    } catch(Exception e) {
                        out.print("<tr><td colspan='7' style='color:#ff7070;padding:20px;text-align:center;'>Lỗi hệ thống: " + e.getMessage() + "</td></tr>");
                    } finally {
                        if(conn != null) try{ conn.close(); }catch(Exception ignored){}
                    }
                %>
            </tbody>
        </table>
    </div>

</div><!-- /.content -->

<script>
/* ── TOAST ── */
function showToast(msg, type){
    var box = document.getElementById('toastBox');
    var ico = document.getElementById('toastIcon');
    var txt = document.getElementById('toastMsg');
    box.className = 'toast ' + type;
    ico.textContent = type === 'success' ? '✓' : '✕';
    txt.textContent = msg;
    box.style.display = 'flex';
    setTimeout(function(){ box.style.display = 'none'; }, 3200);
}

/* ── CONFIRM POPUP ── */
var _pendingDeleteId   = null;
var _pendingDeleteRow  = null;

function askDelete(id, btn){
    _pendingDeleteId  = id;
    _pendingDeleteRow = btn.closest('tr');
    document.getElementById('confirmPopup').style.display = 'flex';
}
function closeConfirm(){
    document.getElementById('confirmPopup').style.display = 'none';
    _pendingDeleteId = null; _pendingDeleteRow = null;
}
document.getElementById('confirmDeleteBtn').onclick = function(){
    if(_pendingDeleteId === null) return;
    closeConfirm();
    fetch('../DeleteCartServlet?id=' + _pendingDeleteId, { method: 'POST' })
    .then(function(){
        showToast('Đã xóa mục khỏi giỏ hàng!', 'success');
        if(_pendingDeleteRow){
            _pendingDeleteRow.style.transition = 'opacity 0.35s, transform 0.35s';
            _pendingDeleteRow.style.opacity = '0';
            _pendingDeleteRow.style.transform = 'translateX(20px)';
            setTimeout(function(){ _pendingDeleteRow.remove(); }, 380);
        }
    })
    .catch(function(){ showToast('Không thể xóa mục này!', 'error'); });
};

/* Close popup on backdrop click */
document.getElementById('confirmPopup').addEventListener('click', function(e){
    if(e.target === this) closeConfirm();
});

/* ── SEND REMINDER ── */
function sendReminder(customerId, productId, productName){
    var params = new URLSearchParams();

    params.append('customerId', customerId);
    params.append('productId', productId); // 🔥 thêm dòng này
    params.append('content', 'Ní ơi! Món [' + productName + '] vẫn đang đợi ní trong giỏ hàng đó. 🔥');

    fetch('../NotifyServlet', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: params.toString()
    })
    .then(function(r){ return r.json(); })
    .then(function(d){
        if(d.status === 'success') {
            showToast('Đã gửi nhắc nhở!', 'success');
        } else {
            showToast('Lỗi: ' + d.message, 'error');
        }
    })
    .catch(function(){
        showToast('Không thể gửi!', 'error');
    });
}
</script>
