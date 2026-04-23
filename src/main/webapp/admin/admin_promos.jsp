<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*, util.DBConnection" %>
<%
    // Bảo mật: Chỉ Admin mới được vào trang này
    String role = (String)session.getAttribute("role");
    if(role == null || !role.trim().toLowerCase().equals("admin")){
        response.sendRedirect("dashboard.jsp?error=denied");
        return;
    }
%>

<jsp:include page="menu.jsp"/>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Hệ thống Voucher — VennShop</title>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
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

/* Top accent */
.prism-accent {
    position: fixed; top: 0; left: 260px; right: 0; height: 1px;
    background: linear-gradient(90deg, transparent, rgba(0,140,255,0.5),
                rgba(30,100,255,0.38), rgba(0,180,255,0.28), transparent);
    z-index: 2; pointer-events: none;
}

/* ============================================================
   MAIN CONTENT
   ============================================================ */
.content {
    margin-left: 260px;
    padding: 36px 40px;
    position: relative;
    z-index: 1;
}

/* ============================================================
   PAGE HEADER
   ============================================================ */
.page-header {
    margin-bottom: 28px;
}
.page-title { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub   { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* ============================================================
   TOOLBAR
   ============================================================ */
.toolbar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 16px;
    margin-bottom: 24px;
    flex-wrap: wrap;
}

/* ============================================================
   GLASS INPUT + BUTTON
   ============================================================ */
.glass-input {
    padding: 10px 18px;
    border-radius: 999px;
    background: rgba(255,255,255,0.06);
    border: 1px solid rgba(255,255,255,0.12);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    color: #e8f0fe;
    font-size: 13.5px;
    font-family: 'Outfit', sans-serif;
    outline: none;
    transition: all 0.2s;
    min-width: 180px;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.08);
}
.glass-input::placeholder { color: rgba(255,255,255,0.3); }
.glass-input:focus {
    background: rgba(255,255,255,0.10);
    border-color: rgba(0,140,255,0.45);
    box-shadow: 0 0 0 3px rgba(0,120,255,0.12), inset 0 1px 0 rgba(255,255,255,0.10);
}

.glass-btn {
    padding: 10px 22px;
    border-radius: 999px;
    border: 1px solid rgba(255,255,255,0.14);
    background: rgba(255,255,255,0.07);
    backdrop-filter: blur(16px);
    -webkit-backdrop-filter: blur(16px);
    color: #fff;
    font-size: 13.5px;
    font-weight: 500;
    font-family: 'Outfit', sans-serif;
    cursor: pointer;
    transition: all 0.2s;
    white-space: nowrap;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.12), 0 4px 16px rgba(0,0,0,0.2);
    text-decoration: none;
    display: inline-flex; align-items: center; gap: 6px;
}
.glass-btn:hover { transform: translateY(-1px); background: rgba(255,255,255,0.12); }

.btn-add {
    background: linear-gradient(135deg, rgba(0,120,255,0.35), rgba(0,60,200,0.28)) !important;
    border-color: rgba(0,140,255,0.28) !important;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.16), 0 4px 20px rgba(0,80,255,0.2) !important;
}
.btn-add:hover { background: linear-gradient(135deg, rgba(0,140,255,0.50), rgba(0,80,220,0.40)) !important; }

.btn-edit {
    background: rgba(0,120,255,0.14) !important;
    border-color: rgba(0,120,255,0.28) !important;
    color: #60b0ff !important;
    padding: 7px 16px !important;
    font-size: 12.5px !important;
}
.btn-edit:hover { background: rgba(0,120,255,0.28) !important; }

.btn-delete {
    background: rgba(255,60,60,0.12) !important;
    border-color: rgba(255,80,80,0.22) !important;
    color: #ff7070 !important;
    padding: 7px 16px !important;
    font-size: 12.5px !important;
}
.btn-delete:hover { background: rgba(255,60,60,0.26) !important; }

.form-inline { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }

/* ============================================================
   GLASS TABLE CARD
   ============================================================ */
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
    padding: 14px 20px;
    font-size: 11px; font-weight: 500;
    letter-spacing: 0.08em; text-transform: uppercase;
    color: rgba(255,255,255,0.36);
    text-align: left;
}
th:last-child { text-align: center; }
td {
    padding: 15px 20px;
    font-size: 13.5px;
    color: rgba(255,255,255,0.78);
    border-bottom: 1px solid rgba(255,255,255,0.05);
    vertical-align: middle;
}
tr:last-child td { border-bottom: none; }
tbody tr { transition: background 0.15s; }
tbody tr:hover { background: rgba(255,255,255,0.04); }

.id-cell  { color: rgba(255,255,255,0.28); font-size: 12px; }

/* Voucher code badge */
.voucher-badge {
    display: inline-flex; align-items: center; gap: 8px;
}
.voucher-dot {
    width: 8px; height: 8px; border-radius: 50%;
    background: linear-gradient(135deg, #0078ff, #00b4ff);
    flex-shrink: 0;
}
.voucher-code {
    font-weight: 600; color: #60c8ff;
    letter-spacing: 0.05em;
}

/* Status badge */
.status-badge {
    display: inline-flex; align-items: center; justify-content: center;
    padding: 5px 14px; border-radius: 999px;
    font-size: 11px; font-weight: 500; letter-spacing: 0.04em;
}
.badge-on  { background: rgba(52,199,89,0.12); color: #34c759; border: 1px solid rgba(52,199,89,0.25); }
.badge-off { background: rgba(255,60,60,0.12); color: #ff6060; border: 1px solid rgba(255,60,60,0.22); }

.pct-chip {
    display: inline-flex; align-items: center;
    padding: 4px 12px; border-radius: 999px;
    background: rgba(0,120,255,0.14);
    border: 1px solid rgba(0,140,255,0.22);
    color: #90c8ff; font-size: 13px; font-weight: 600;
}

.expiry-cell { font-size: 12px; color: rgba(255,255,255,0.40); }

.actions { display: flex; justify-content: center; gap: 8px; }

/* ============================================================
   EMPTY STATE
   ============================================================ */
.empty-state {
    text-align: center;
    padding: 60px 20px;
    color: rgba(255,255,255,0.3);
}
.empty-icon { font-size: 40px; margin-bottom: 12px; opacity: 0.4; }
.empty-text { font-size: 14px; }

/* ============================================================
   MODAL
   ============================================================ */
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
    width: 460px;
    background: rgba(0,10,30,0.75);
    backdrop-filter: blur(40px) saturate(180%);
    -webkit-backdrop-filter: blur(40px) saturate(180%);
    border: 1px solid rgba(0,120,255,0.20);
    border-radius: 24px;
    padding: 34px;
    box-shadow:
        inset 0 1px 0 rgba(0,160,255,0.20),
        inset 1px 0 0 rgba(0,100,255,0.08),
        0 40px 80px rgba(0,0,0,0.55),
        0 0 100px rgba(0,80,255,0.08);
    position: relative; overflow: hidden;
}
.popup-box::before {
    content: '';
    position: absolute; top: -80px; right: -80px;
    width: 200px; height: 200px;
    background: radial-gradient(circle, rgba(0,100,255,0.20) 0%, transparent 70%);
    pointer-events: none;
}
.popup-box::after {
    content: '';
    position: absolute; bottom: -60px; left: -60px;
    width: 160px; height: 160px;
    background: radial-gradient(circle, rgba(0,160,255,0.13) 0%, transparent 70%);
    pointer-events: none;
}
.popup-title {
    font-size: 17px; font-weight: 600; color: #fff;
    margin-bottom: 22px;
    display: flex; align-items: center; justify-content: space-between;
}
.popup-close {
    width: 28px; height: 28px; border-radius: 50%;
    background: rgba(255,255,255,0.07);
    border: 1px solid rgba(255,255,255,0.12);
    color: rgba(255,255,255,0.45);
    display: flex; align-items: center; justify-content: center;
    cursor: pointer; font-size: 13px;
    transition: all 0.15s;
}
.popup-close:hover { background: rgba(255,80,80,0.18); color: #ff7070; border-color: rgba(255,80,80,0.25); }

.form-group { margin-bottom: 16px; position: relative; z-index: 1; }
.form-label {
    display: block;
    font-size: 11px; font-weight: 500;
    color: rgba(255,255,255,0.36);
    text-transform: uppercase; letter-spacing: 0.07em;
    margin-bottom: 8px;
}
.form-field {
    width: 100%;
    padding: 11px 16px;
    background: rgba(255,255,255,0.06);
    border: 1px solid rgba(255,255,255,0.10);
    border-radius: 12px;
    color: #e8f0fe;
    font-size: 14px;
    font-family: 'Outfit', sans-serif;
    outline: none;
    transition: all 0.2s;
}
.form-field::placeholder { color: rgba(255,255,255,0.22); }
.form-field:focus {
    background: rgba(255,255,255,0.10);
    border-color: rgba(0,140,255,0.45);
    box-shadow: 0 0 0 3px rgba(0,120,255,0.12);
}
.form-hint {
    font-size: 11px; color: rgba(255,255,255,0.28);
    margin-top: 5px;
}

.modal-actions {
    display: flex; gap: 10px;
    margin-top: 24px; padding-top: 20px;
    border-top: 1px solid rgba(255,255,255,0.07);
    position: relative; z-index: 1;
}
.btn-save {
    flex: 1; padding: 11px;
    border-radius: 14px; border: 1px solid rgba(0,140,255,0.25);
    background: linear-gradient(135deg, rgba(0,120,255,0.38), rgba(0,60,200,0.30));
    color: #fff; font-size: 14px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.15);
    transition: all 0.2s;
}
.btn-save:hover { background: linear-gradient(135deg, rgba(0,140,255,0.52), rgba(0,80,220,0.42)); transform: translateY(-1px); }
.btn-cancel {
    padding: 11px 20px; border-radius: 14px;
    background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.10);
    color: rgba(255,255,255,0.45); font-size: 14px;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    transition: all 0.2s;
}
.btn-cancel:hover { background: rgba(255,255,255,0.12); color: rgba(255,255,255,0.8); }

/* ============================================================
   DELETE CONFIRM POPUP
   ============================================================ */
#deleteModal .popup-box {
    width: 380px;
    border-color: rgba(255,60,60,0.22);
    box-shadow:
        inset 0 1px 0 rgba(255,80,80,0.18),
        inset 1px 0 0 rgba(255,60,60,0.08),
        0 40px 80px rgba(0,0,0,0.55),
        0 0 100px rgba(255,40,40,0.06);
}
#deleteModal .popup-box::before {
    background: radial-gradient(circle, rgba(255,60,60,0.14) 0%, transparent 70%);
}
#deleteModal .popup-box::after {
    background: radial-gradient(circle, rgba(255,80,60,0.10) 0%, transparent 70%);
}
.delete-icon {
    width: 56px; height: 56px;
    border-radius: 50%;
    background: rgba(255,60,60,0.12);
    border: 1px solid rgba(255,80,80,0.22);
    display: flex; align-items: center; justify-content: center;
    font-size: 22px;
    margin: 0 auto 18px auto;
    position: relative; z-index: 1;
    animation: pulse-red 2s infinite;
}
@keyframes pulse-red {
    0%, 100% { box-shadow: 0 0 0 0 rgba(255,60,60,0.25); }
    50%       { box-shadow: 0 0 0 8px rgba(255,60,60,0.0); }
}
.delete-title {
    font-size: 16px; font-weight: 600; color: #fff;
    text-align: center; margin-bottom: 8px;
    position: relative; z-index: 1;
}
.delete-msg {
    font-size: 13px; color: rgba(255,255,255,0.42);
    text-align: center; line-height: 1.6;
    position: relative; z-index: 1;
}
.delete-code-name {
    color: #ff8080; font-weight: 600;
}
.delete-actions {
    display: flex; gap: 10px;
    margin-top: 24px; padding-top: 20px;
    border-top: 1px solid rgba(255,255,255,0.06);
    position: relative; z-index: 1;
}
.btn-confirm-delete {
    flex: 1; padding: 11px;
    border-radius: 14px;
    border: 1px solid rgba(255,80,80,0.30);
    background: linear-gradient(135deg, rgba(255,60,60,0.32), rgba(200,30,30,0.24));
    color: #fff; font-size: 14px; font-weight: 500;
    cursor: pointer; font-family: 'Outfit', sans-serif;
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.12);
    transition: all 0.2s;
    text-decoration: none;
    display: flex; align-items: center; justify-content: center; gap: 6px;
}
.btn-confirm-delete:hover {
    background: linear-gradient(135deg, rgba(255,80,80,0.50), rgba(220,40,40,0.38));
    transform: translateY(-1px);
}
</style>

<script>
function openAdd() {
    document.getElementById("modalTitle").textContent = "✦ Tạo mã voucher mới";
    document.getElementById("form-action").action = "${pageContext.request.contextPath}/AddPromoServlet";
    document.getElementById("field-id").value = "";
    document.getElementById("field-code").value = "";
    document.getElementById("field-pct").value = "";
    document.getElementById("field-expiry").value = "";
    document.getElementById("addModal").style.display = "flex";
}

function openEdit(id, code, pct, expiry) {
    document.getElementById("modalTitle").textContent = "✎ Chỉnh sửa voucher: " + code;
    document.getElementById("form-action").action = "${pageContext.request.contextPath}/AddPromoServlet";
    document.getElementById("field-id").value = id;
    document.getElementById("field-code").value = code;
    document.getElementById("field-pct").value = pct;
    if(expiry) {
        let formatted = expiry.replace(" ", "T").substring(0, 16);
        document.getElementById("field-expiry").value = formatted;
    }
    document.getElementById("addModal").style.display = "flex";
}

function closeModal() {
    document.getElementById("addModal").style.display = "none";
}

var _deleteUrl = '';
function openDelete(url, code) {
    _deleteUrl = url;
    document.getElementById("deleteCodeName").textContent = code;
    document.getElementById("deleteConfirmBtn").href = url;
    document.getElementById("deleteModal").style.display = "flex";
}
function closeDelete() {
    document.getElementById("deleteModal").style.display = "none";
}

document.addEventListener('DOMContentLoaded', function() {
    var m = document.getElementById("addModal");
    if(m) m.addEventListener('click', function(e){ if(e.target === m) closeModal(); });
    var d = document.getElementById("deleteModal");
    if(d) d.addEventListener('click', function(e){ if(e.target === d) closeDelete(); });
});
</script>
</head>

<body>
<div class="prism-accent"></div>

<div class="content">

    <!-- PAGE HEADER -->
    <div class="page-header">
        <div class="page-title">Hệ thống Voucher</div>
        <div class="page-sub">Quản lý chiến dịch khuyến mãi &amp; mã giảm giá</div>
    </div>

    <!-- TOOLBAR -->
    <div class="toolbar">
        <div class="form-inline">
            <button class="glass-btn btn-add" onclick="openAdd()">
                ＋ Tạo mã mới
            </button>
        </div>
    </div>

    <!-- TABLE CARD -->
    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th style="width:70px;">ID</th>
                    <th>Mã Voucher</th>
                    <th style="width:130px;">Mức giảm</th>
                    <th style="width:200px;">Hết hạn</th>
                    <th style="width:140px;">Trạng thái</th>
                    <th style="width:180px; text-align:center;">Hành động</th>
                </tr>
            </thead>
            <tbody>
            <%
            boolean hasRows = false;
            try (Connection conn = DBConnection.getConnection()) {
                String sql = "SELECT *, IF(ngay_het_han > NOW(), 1, 0) as con_han FROM magiamgia ORDER BY id DESC";
                Statement st = conn.createStatement();
                ResultSet rs = st.executeQuery(sql);
                while(rs.next()) {
                    hasRows = true;
                    boolean isActive = (rs.getInt("con_han") == 1 && rs.getInt("trang_thai") == 1);
                    String rawTimestamp = rs.getTimestamp("ngay_het_han").toString();
            %>
            <tr>
                <td class="id-cell">#<%=rs.getInt("id")%></td>
                <td>
                    <div class="voucher-badge">
                        <span class="voucher-dot"></span>
                        <span class="voucher-code"><%=rs.getString("ma_code")%></span>
                    </div>
                </td>
                <td>
                    <span class="pct-chip"><%=(int)(rs.getDouble("phan_tram_giam") * 100)%>%</span>
                </td>
                <td class="expiry-cell"><%=rawTimestamp.substring(0, 16)%></td>
                <td>
                    <span class="status-badge <%=isActive ? "badge-on" : "badge-off"%>">
                        <%=isActive ? "Hoạt động" : "Hết hạn"%>
                    </span>
                </td>
                <td>
                    <div class="actions">
                        <button class="glass-btn btn-edit"
                            onclick="openEdit('<%=rs.getInt("id")%>','<%=rs.getString("ma_code").replace("'","\\'")%>','<%=rs.getDouble("phan_tram_giam")%>','<%=rawTimestamp%>')">
                            ✎ Sửa
                        </button>
                        <button class="glass-btn btn-delete"
                            onclick="openDelete('${pageContext.request.contextPath}/DeletePromoServlet?id=<%=rs.getInt("id")%>','<%=rs.getString("ma_code").replace("'","\\'")%>')">
                            ✕ Xóa
                        </button>
                    </div>
                </td>
            </tr>
            <%
                }
            } catch(Exception e) { e.printStackTrace(); }
            %>
            <% if(!hasRows) { %>
            <tr>
                <td colspan="6">
                    <div class="empty-state">
                        <div class="empty-icon">◈</div>
                        <div class="empty-text">Chưa có mã voucher nào trong hệ thống</div>
                    </div>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>

</div><!-- /.content -->


<!-- ====================================================
     MODAL: THÊM / SỬA VOUCHER
     ==================================================== -->
<div id="addModal" class="popup">
    <div class="popup-box">
        <div class="popup-title">
            <span id="modalTitle">✦ Tạo mã voucher mới</span>
            <div class="popup-close" onclick="closeModal()">✕</div>
        </div>
        <form id="form-action" method="POST" action="${pageContext.request.contextPath}/AddPromoServlet">
            <input type="hidden" id="field-id" name="id" value="">

            <div class="form-group">
                <label class="form-label">Mã Code</label>
                <input class="form-field"
                       type="text"
                       id="field-code"
                       name="ma_code"
                       placeholder="VD: CHAOHE2026"
                       required
                       autocomplete="off">
            </div>

            <div class="form-group">
                <label class="form-label">Mức giảm</label>
                <input class="form-field"
                       type="number"
                       id="field-pct"
                       step="0.01" min="0" max="1"
                       name="phan_tram"
                       placeholder="0.10"
                       required>
                <div class="form-hint">Nhập dạng thập phân — ví dụ: 0.1 = 10%, 0.25 = 25%</div>
            </div>

            <div class="form-group">
                <label class="form-label">Ngày hết hạn</label>
                <input class="form-field"
                       type="datetime-local"
                       id="field-expiry"
                       name="ngay_het_han"
                       required>
            </div>

            <div class="modal-actions">
                <button type="submit" class="btn-save">Lưu thay đổi</button>
                <button type="button" class="btn-cancel" onclick="closeModal()">Hủy</button>
            </div>
        </form>
    </div>
</div>

<!-- ====================================================
     MODAL: XÁC NHẬN XÓA
     ==================================================== -->
<div id="deleteModal" class="popup">
    <div class="popup-box">
        <div class="delete-icon">🗑</div>
        <div class="delete-title">Xác nhận xóa mã voucher</div>
        <div class="delete-msg">
            Bạn có chắc muốn xóa mã<br>
            <span class="delete-code-name" id="deleteCodeName"></span>?<br>
            <span style="font-size:12px; opacity:0.6;">Hành động này không thể hoàn tác.</span>
        </div>
        <div class="delete-actions">
            <a id="deleteConfirmBtn" href="#" class="btn-confirm-delete">
                ✕ Xóa ngay
            </a>
            <button type="button" class="btn-cancel" onclick="closeDelete()">Hủy bỏ</button>
        </div>
    </div>
</div>

</body>
</html>
