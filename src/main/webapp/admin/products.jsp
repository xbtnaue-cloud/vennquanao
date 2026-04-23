<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>


<%
request.setCharacterEncoding("UTF-8");
Connection conn = null;

/* ================================================================
   THÊM SẢN PHẨM + VARIANTS
   ================================================================ */
if ("add".equals(request.getParameter("action"))) {
    conn = DBConnection.getConnection();
    conn.setAutoCommit(false);
    try {
        String tensp = request.getParameter("tensp");
        if (tensp == null) tensp = "";
        tensp = tensp.trim();

        // Tự động tạo/tìm danh mục theo tên sản phẩm (ẩn khỏi UI)
        int dmId = 0;
        PreparedStatement psDmFind = conn.prepareStatement("SELECT id FROM danhmuc WHERE tendanhmuc=?");
        psDmFind.setString(1, tensp);
        ResultSet rsDmFind = psDmFind.executeQuery();
        if (rsDmFind.next()) {
            dmId = rsDmFind.getInt("id");
        } else {
            PreparedStatement psDmIns = conn.prepareStatement(
                "INSERT INTO danhmuc(tendanhmuc) VALUES(?)", Statement.RETURN_GENERATED_KEYS);
            psDmIns.setString(1, tensp);
            psDmIns.executeUpdate();
            ResultSet gkDm = psDmIns.getGeneratedKeys();
            if (gkDm.next()) dmId = gkDm.getInt(1);
        }
        String isHot = (request.getParameter("is_hot") != null) ? "1" : "0";
        String anhDaiDien = request.getParameter("hinhanh_mau_0");
        PreparedStatement psSP = conn.prepareStatement(
        		"INSERT INTO sanpham(tensp,gia,mota,hinhanh,danhmuc_id,soluong,is_hot) VALUES(?,0,?,?,?,0,?)",
        	    Statement.RETURN_GENERATED_KEYS);
        	psSP.setString(1, tensp);
        	psSP.setString(2, request.getParameter("mota"));
        	psSP.setString(3, anhDaiDien); // Dùng ảnh của màu đầu tiên làm ảnh chính
        	
        if (dmId > 0) psSP.setInt(4, dmId); else psSP.setNull(4, java.sql.Types.INTEGER);
        psSP.executeUpdate();
        ResultSet gk = psSP.getGeneratedKeys();
        int newId = 0; if (gk.next()) newId = gk.getInt(1);

        int rowCount = 0;
        try { rowCount = Integer.parseInt(request.getParameter("row_count")); } catch(Exception e){}

        int tongSL = 0;
        long giaMin = Long.MAX_VALUE;

        PreparedStatement psCT = conn.prepareStatement(
        		"INSERT INTO sanpham_chitiet(sanpham_id,mau_id,size_id,soluong,gia,giamgia,hinhanh_bien_the,is_flash_sale) VALUES(?,?,?,?,?,?,?,?)");
            boolean hasBatch = false;

            for (int ri = 0; ri < rowCount; ri++) {
                String tenMau = request.getParameter("ten_mau_" + ri);
                if (tenMau == null || tenMau.trim().isEmpty()) continue;
                tenMau = tenMau.trim();
                
                // 1. LẤY TÊN FILE ẢNH TỪ FORM CỦA TỪNG DÒNG MÀU
                String hinhAnhMau = request.getParameter("hinhanh_mau_" + ri); 
                if(hinhAnhMau != null) hinhAnhMau = hinhAnhMau.trim();

                long giaMau = 0;
                try { giaMau = Long.parseLong(request.getParameter("gia_row_" + ri).trim()); } catch(Exception e){}
                if (giaMau > 0 && giaMau < giaMin) giaMin = giaMau;

                PreparedStatement psMau = conn.prepareStatement("SELECT id FROM mau WHERE ten_mau=?");
                psMau.setString(1, tenMau);
                ResultSet rsMauQ = psMau.executeQuery();
                int mauId;
                if (rsMauQ.next()) { mauId = rsMauQ.getInt("id"); } 
                else {
                    PreparedStatement psInsMau = conn.prepareStatement("INSERT INTO mau(ten_mau) VALUES(?)", Statement.RETURN_GENERATED_KEYS);
                    psInsMau.setString(1, tenMau); psInsMau.executeUpdate();
                    ResultSet gkM = psInsMau.getGeneratedKeys(); mauId = gkM.next() ? gkM.getInt(1) : 0;
                }

                String[] rowSizeIds = request.getParameterValues("size_ids_" + ri);
                if (rowSizeIds != null) {
                    for (String sizeId : rowSizeIds) {
                        int sl = 0;
                        try { sl = Integer.parseInt(request.getParameter("sl_" + ri + "_" + sizeId).trim()); } catch(Exception e){}
                        int giamgia = 0;
                        try {
                            giamgia = Integer.parseInt(request.getParameter("sale_row_" + ri));
                        } catch(Exception e){}
                        psCT.setInt(1, ("update".equals(request.getParameter("action")) ? Integer.parseInt(request.getParameter("id")) : newId));
                        psCT.setInt(2, mauId);
                        psCT.setInt(3, Integer.parseInt(sizeId));
                        psCT.setInt(4, sl);
                        psCT.setLong(5, giaMau);
                        // 2. GÁN ẢNH VÀO DẤU CHẤM HỎI THỨ 6
                        psCT.setInt(6, giamgia); // giamgia mặc định
                        psCT.setString(7, hinhAnhMau);
                        psCT.setInt(8, giamgia > 0 ? 1 : 0);
                        psCT.addBatch();
                        hasBatch = true;
                        tongSL += sl;
                    }
                }
            }
            if (hasBatch) psCT.executeBatch();

        long giaDisplay = (giaMin == Long.MAX_VALUE) ? 0 : giaMin;
        PreparedStatement psUp = conn.prepareStatement("UPDATE sanpham SET soluong=?,gia=? WHERE id=?");
        psUp.setInt(1, tongSL); psUp.setLong(2, giaDisplay); psUp.setInt(3, newId);
        psUp.executeUpdate();

        conn.commit();
    } catch (Exception e) { conn.rollback(); throw e; }
    finally { conn.setAutoCommit(true); }
    response.sendRedirect("products.jsp"); return;
}

/* ================================================================
   CẬP NHẬT SẢN PHẨM + VARIANTS
   ================================================================ */
		   if ("update".equals(request.getParameter("action"))) {
			    conn = DBConnection.getConnection();
			    conn.setAutoCommit(false);
			    try {
			        int spId = Integer.parseInt(request.getParameter("id"));
			        String tensp = request.getParameter("tensp").trim();
			        String mota = request.getParameter("mota");
			        // Lấy ảnh của màu đầu tiên làm ảnh đại diện chính
			        String anhDaiDien = request.getParameter("hinhanh_mau_0");

			        // 1. Cập nhật thông tin chung sản phẩm
			        PreparedStatement psUp = conn.prepareStatement(
			            "UPDATE sanpham SET tensp=?, mota=?, hinhanh=? WHERE id=?");
			        psUp.setString(1, tensp);
			        psUp.setString(2, mota);
			        psUp.setString(3, anhDaiDien);
			        psUp.setInt(4, spId);
			        psUp.executeUpdate();

			        // 2. Xóa chi tiết cũ để ghi đè chi tiết mới
			        conn.prepareStatement("DELETE FROM sanpham_chitiet WHERE sanpham_id=" + spId).executeUpdate();

			        int rowCount = 0;
			        try { rowCount = Integer.parseInt(request.getParameter("row_count")); } catch(Exception e){}

			        int tongSL = 0;
			        long giaMin = Long.MAX_VALUE;

			        // 3. Chuẩn bị INSERT lại chi tiết (Dùng 6 dấu chấm hỏi cho: sanpham, mau, size, sl, gia, ảnh)
			        PreparedStatement psCT = conn.prepareStatement(
			            "INSERT INTO sanpham_chitiet(sanpham_id,mau_id,size_id,soluong,gia,giamgia,hinhanh_bien_the,is_flash_sale) VALUES(?,?,?,?,?,?,?,?)");
			        boolean hasBatch = false;

			        for (int ri = 0; ri < rowCount; ri++) {
			            String tenMau = request.getParameter("ten_mau_" + ri);
			            if (tenMau == null || tenMau.trim().isEmpty()) continue;
			            
			            String hinhAnhMau = request.getParameter("hinhanh_mau_" + ri);
			            long giaMau = 0;
			            try { giaMau = Long.parseLong(request.getParameter("gia_row_" + ri).trim()); } catch(Exception e){}
			            if (giaMau > 0 && giaMau < giaMin) giaMin = giaMau;

			            // Logic lấy mauId (giữ nguyên)
			            PreparedStatement psMau = conn.prepareStatement("SELECT id FROM mau WHERE ten_mau=?");
			            psMau.setString(1, tenMau.trim());
			            ResultSet rsMauQ = psMau.executeQuery();
			            int mauId;
			            if (rsMauQ.next()) { mauId = rsMauQ.getInt("id"); } 
			            else {
			                PreparedStatement psInsMau = conn.prepareStatement("INSERT INTO mau(ten_mau) VALUES(?)", Statement.RETURN_GENERATED_KEYS);
			                psInsMau.setString(1, tenMau.trim()); psInsMau.executeUpdate();
			                ResultSet gkM = psInsMau.getGeneratedKeys(); mauId = gkM.next() ? gkM.getInt(1) : 0;
			            }

			            String[] rowSizeIds = request.getParameterValues("size_ids_" + ri);
			            if (rowSizeIds != null) {
			                for (String sizeId : rowSizeIds) {
			                    int sl = 0;
			                    try { sl = Integer.parseInt(request.getParameter("sl_" + ri + "_" + sizeId).trim()); } catch(Exception e){}
			                    tongSL += sl;
			                    int giamgia = 0;
			                    try {
			                        giamgia = Integer.parseInt(request.getParameter("sale_row_" + ri));
			                    } catch(Exception e){}
			                    psCT.setInt(1, spId);
			                    psCT.setInt(2, mauId);
			                    psCT.setInt(3, Integer.parseInt(sizeId));
			                    psCT.setInt(4, sl);
			                    psCT.setLong(5, giaMau);
			                    psCT.setInt(6, giamgia);       // ✔ thêm dòng này
			                    psCT.setString(7, hinhAnhMau); // ✔ đẩy xuống
			                    psCT.setInt(8, giamgia > 0 ? 1 : 0);
			                    psCT.addBatch();
			                    hasBatch = true;
			                }
			            }
			        }
			        if (hasBatch) psCT.executeBatch();

			        // Cập nhật lại tổng kho và giá sàn
			        long giaDisplay = (giaMin == Long.MAX_VALUE) ? 0 : giaMin;
			        PreparedStatement psSlUp = conn.prepareStatement("UPDATE sanpham SET soluong=?, gia=? WHERE id=?");
			        psSlUp.setInt(1, tongSL); psSlUp.setLong(2, giaDisplay); psSlUp.setInt(3, spId);
			        psSlUp.executeUpdate();

			        conn.commit();
			        response.sendRedirect("products.jsp?msg=update_ok"); return;
			    } catch (Exception e) { if(conn!=null) conn.rollback(); e.printStackTrace(); }
			    finally { conn.setAutoCommit(true); }
			}
/* ================================================================
   XÓA SẢN PHẨM
   ================================================================ */
if (request.getParameter("delete") != null) {
    conn = DBConnection.getConnection();
    int id = Integer.parseInt(request.getParameter("delete"));
    conn.prepareStatement("DELETE FROM thongbao WHERE sanpham_id=" + id).executeUpdate();
    conn.prepareStatement("DELETE FROM giohang         WHERE sanpham_id=" + id).executeUpdate();
    conn.prepareStatement("DELETE FROM chitietdonhang  WHERE sanpham_id=" + id).executeUpdate();
    conn.prepareStatement("DELETE FROM sanpham_chitiet WHERE sanpham_id=" + id).executeUpdate();
    conn.prepareStatement("DELETE FROM sanpham         WHERE id="         + id).executeUpdate();
    response.sendRedirect("products.jsp"); return;
}

/* ================================================================
   LẤY SIZE
   ================================================================ */
conn = DBConnection.getConnection();
java.util.List<Integer> sizeIds   = new java.util.ArrayList<>();
java.util.List<String>  sizeNames = new java.util.ArrayList<>();
ResultSet rsSize = conn.createStatement().executeQuery("SELECT * FROM size ORDER BY id");
while (rsSize.next()) {
    sizeIds.add(rsSize.getInt("id"));
    sizeNames.add(rsSize.getString("ten_size"));
}
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Quản lý sản phẩm — VennShop</title>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600&display=swap" rel="stylesheet">
<style>
*, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
body {
    font-family: 'Outfit', sans-serif; min-height: 100vh;
    background:
        radial-gradient(ellipse 80% 60% at 15% 10%,  rgba(0,120,255,0.38) 0%, transparent 60%),
        radial-gradient(ellipse 55% 70% at 85% 85%,  rgba(0,60,200,0.32) 0%, transparent 60%),
        radial-gradient(ellipse 65% 45% at 55% 45%,  rgba(30,100,255,0.18) 0%, transparent 55%),
        linear-gradient(135deg, #000d1f 0%, #001433 45%, #000e24 100%);
    color: #e8f0fe; overflow-x: hidden;
}
body::before {
    content: ''; position: fixed; inset: 0; pointer-events: none; z-index: 0;
    background-image:
        repeating-linear-gradient(45deg,  rgba(255,255,255,0.012) 0px, rgba(255,255,255,0.012) 1px, transparent 1px, transparent 8px),
        repeating-linear-gradient(-45deg, rgba(255,255,255,0.008) 0px, rgba(255,255,255,0.008) 1px, transparent 1px, transparent 12px);
}
.prism-accent {
    position: fixed; top: 0; left: 260px; right: 0; height: 1px;
    background: linear-gradient(90deg, transparent, rgba(0,140,255,0.45), rgba(30,100,255,0.35), rgba(0,180,255,0.25), transparent);
    z-index: 2; pointer-events: none;
}
.content { margin-left: 260px; padding: 36px 40px; position: relative; z-index: 1; }

/* STAT CARDS */
.stats-row { display: grid; grid-template-columns: repeat(3,1fr); gap: 16px; margin-bottom: 28px; }
.stat-card { padding: 18px 20px; background: rgba(255,255,255,0.05); backdrop-filter: blur(20px); border: 1px solid rgba(255,255,255,0.09); border-radius: 16px; box-shadow: inset 0 1px 0 rgba(255,255,255,0.08); }
.stat-label { font-size: 11px; font-weight: 500; color: rgba(255,255,255,0.35); text-transform: uppercase; letter-spacing: 0.08em; }
.stat-val   { font-size: 24px; font-weight: 600; color: #fff; margin-top: 5px; }
.stat-tag   { display: inline-block; margin-top: 7px; font-size: 11px; padding: 3px 8px; border-radius: 20px; background: rgba(80,220,130,0.12); color: #50dc82; border: 1px solid rgba(80,220,130,0.22); }
.stat-tag.blue  { background: rgba(0,120,255,0.14);  color: #60b0ff; border-color: rgba(0,120,255,0.25); }
.stat-tag.amber { background: rgba(255,160,80,0.12); color: #ffa050; border-color: rgba(255,160,80,0.22); }

/* PAGE HEADER */
.page-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 28px; }
.page-title  { font-size: 26px; font-weight: 600; letter-spacing: -0.4px; color: #fff; }
.page-sub    { font-size: 13px; color: rgba(255,255,255,0.38); margin-top: 3px; }

/* GLASS TABLE */
.glass-card { background: rgba(255,255,255,0.055); backdrop-filter: blur(28px) saturate(160%); border: 1px solid rgba(255,255,255,0.12); border-radius: 20px; box-shadow: inset 0 1px 0 rgba(255,255,255,0.12), 0 20px 60px rgba(0,0,0,0.22); overflow: hidden; }
table { width: 100%; border-collapse: collapse; }
thead tr { background: rgba(255,255,255,0.06); border-bottom: 1px solid rgba(255,255,255,0.10); }
th { padding: 14px 18px; font-size: 11px; font-weight: 500; letter-spacing: 0.08em; text-transform: uppercase; color: rgba(255,255,255,0.38); text-align: left; }
td { padding: 15px 18px; font-size: 13.5px; color: rgba(255,255,255,0.78); border-bottom: 1px solid rgba(255,255,255,0.05); vertical-align: middle; }
tr:last-child td { border-bottom: none; }
tbody tr:hover { background: rgba(255,255,255,0.04); }
.prod-wrap  { display: flex; align-items: center; gap: 12px; }
.prod-thumb { width: 44px; height: 44px; border-radius: 10px; flex-shrink: 0; background: rgba(255,255,255,0.07); border: 1px solid rgba(255,255,255,0.10); object-fit: cover; }
.prod-name  { font-weight: 500; color: #fff; font-size: 14px; }
.prod-desc  { font-size: 12px; color: rgba(255,255,255,0.38); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 200px; }
.price      { font-weight: 600; color: #a8ffcd; }
.stock { display: inline-flex; align-items: center; gap: 5px; padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 500; }
.stock.ok  { background: rgba(80,220,130,0.12); color: #50dc82; border: 1px solid rgba(80,220,130,0.2); }
.stock.low { background: rgba(255,160,80,0.12);  color: #ffa050; border: 1px solid rgba(255,160,80,0.2); }
.stock-dot { width: 5px; height: 5px; border-radius: 50%; background: currentColor; }

/* BUTTONS */
.btn-group { display: flex; gap: 6px; }
.liquid-btn { padding: 7px 16px; border-radius: 20px; font-size: 12.5px; font-weight: 500; cursor: pointer; border: none; transition: all 0.2s; text-decoration: none; display: inline-flex; align-items: center; font-family: 'Outfit', sans-serif; box-shadow: inset 0 1px 0 rgba(255,255,255,0.15); }
.add-btn    { padding: 10px 22px; border-radius: 24px; font-size: 14px; background: linear-gradient(135deg, rgba(0,120,255,0.35), rgba(0,60,200,0.28)); border: 1px solid rgba(255,255,255,0.2) !important; color: #fff; box-shadow: inset 0 1px 0 rgba(255,255,255,0.18), 0 4px 20px rgba(0,0,0,0.2); backdrop-filter: blur(10px); }
.add-btn:hover    { background: linear-gradient(135deg, rgba(0,140,255,0.48), rgba(0,80,220,0.4)); transform: translateY(-1px); }
.kho-btn          { background: rgba(80,220,130,0.10); color: #50dc82; border: 1px solid rgba(80,220,130,0.2) !important; }
.kho-btn:hover    { background: rgba(80,220,130,0.22); }
.edit-btn         { background: rgba(0,120,255,0.14); color: #60b0ff; border: 1px solid rgba(0,120,255,0.28) !important; }
.edit-btn:hover   { background: rgba(0,120,255,0.28); }
.delete-btn       { background: rgba(255,90,90,0.12); color: #ff7070; border: 1px solid rgba(255,90,90,0.2) !important; }
.delete-btn:hover { background: rgba(255,90,90,0.24); }
.liquid-btn:hover { transform: translateY(-1px); }

/* POPUP */
.popup { position: fixed; inset: 0; background: rgba(5,12,30,0.75); backdrop-filter: blur(8px); z-index: 200; display: none; align-items: flex-start; justify-content: center; overflow-y: auto; padding: 30px 20px; }
.popup-box {
    width: 950px; /* Nới rộng ra 950px cho thoáng */
    max-width: 95vw; /* Đảm bảo không bị tràn trên màn hình nhỏ */
    background: rgba(0,10,30,0.95);
    backdrop-filter: blur(40px) saturate(180%);
    border: 1px solid rgba(0,120,255,0.22);
    border-radius: 28px; /* Bo góc mạnh hơn chút cho mượt */
    padding: 40px; /* Tăng padding để các ô nhập liệu không sát mép */
    box-shadow: inset 0 1px 0 rgba(0,160,255,0.18), 0 40px 80px rgba(0,0,0,0.6);
    position: relative;
    margin: auto;
}
.popup-title { font-size: 18px; font-weight: 600; color: #fff; margin-bottom: 22px; display: flex; align-items: center; gap: 10px; }
.popup-title span { opacity: 0.4; font-size: 14px; }

/* FORM */
.form-row   { margin-bottom: 14px; }
.form-row-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 14px; }
.form-label { display: block; font-size: 11px; font-weight: 500; color: rgba(255,255,255,0.38); text-transform: uppercase; letter-spacing: 0.07em; margin-bottom: 6px; }
input[type=text], input[type=number], textarea { width: 100%; padding: 9px 12px; background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.10); border-radius: 10px; color: #e8f0fe; font-size: 13px; font-family: 'Outfit', sans-serif; outline: none; transition: all 0.2s; }
input::placeholder, textarea::placeholder { color: rgba(255,255,255,0.22); }
input:focus, textarea:focus { background: rgba(255,255,255,0.10); border-color: rgba(0,140,255,0.50); box-shadow: 0 0 0 3px rgba(0,120,255,0.12); }
textarea { resize: vertical; line-height: 1.55; min-height: 68px; }
.form-section { margin: 18px 0 12px; padding-bottom: 8px; border-bottom: 1px solid rgba(255,255,255,0.08); font-size: 11px; font-weight: 500; color: rgba(255,255,255,0.40); text-transform: uppercase; letter-spacing: 0.08em; }

/* VARIANT ROWS */
.variant-list { display: flex; flex-direction: column; gap: 10px; margin-bottom: 10px; }
.variant-row { background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.09); border-radius: 14px; padding: 14px 16px; position: relative; transition: border-color 0.2s; }
.variant-row:hover { border-color: rgba(255,255,255,0.16); }
.variant-row-top { display: grid; grid-template-columns: 1fr 140px 36px; gap: 10px; align-items: center; margin-bottom: 12px; }
.variant-row-top .form-label { margin-bottom: 0; }
.del-row-btn { width: 32px; height: 32px; border-radius: 8px; background: rgba(255,90,90,0.08); border: 1px solid rgba(255,90,90,0.18); color: rgba(255,90,90,0.6); font-size: 17px; line-height: 1; cursor: pointer; display: flex; align-items: center; justify-content: center; transition: all 0.18s; font-family: 'Outfit', sans-serif; flex-shrink: 0; margin-top: 18px; }
.del-row-btn:hover { background: rgba(255,90,90,0.18); color: #ff7070; border-color: rgba(255,90,90,0.4); }

/* SIZE PILLS inside row */
.size-pills { display: flex; flex-wrap: wrap; gap: 6px; }
.size-pill-wrap { display: flex; flex-direction: column; align-items: center; gap: 4px; width: 54px; }
.size-pill { display: flex; align-items: center; justify-content: center; gap: 3px; width: 54px; padding: 4px 0; border-radius: 20px; border: 1px solid rgba(255,255,255,0.12); background: rgba(255,255,255,0.04); cursor: pointer; font-size: 12px; color: rgba(255,255,255,0.50); transition: all 0.18s; user-select: none; white-space: nowrap; }
.size-pill input[type=checkbox] { display: none; }
.size-pill:hover { background: rgba(255,255,255,0.09); color: #fff; border-color: rgba(255,255,255,0.24); }
.size-pill.checked { background: rgba(0,120,255,0.18); border-color: rgba(0,140,255,0.5); color: #60b0ff; }
.size-pill.checked .pill-check { display: inline; }
.pill-check { display: none; font-size: 10px; }
.size-sl-input { width: 54px; padding: 3px 4px; text-align: center; background: rgba(255,255,255,0.07); border: 1px solid rgba(255,255,255,0.10); border-radius: 7px; color: #e8f0fe; font-size: 12px; font-family: 'Outfit', sans-serif; outline: none; -moz-appearance: textfield; }
.size-sl-input::-webkit-outer-spin-button, .size-sl-input::-webkit-inner-spin-button { -webkit-appearance: none; }
.size-sl-input:focus { border-color: rgba(0,140,255,0.5); background: rgba(255,255,255,0.12); }
.size-sl-label { font-size: 10px; color: rgba(255,255,255,0.28); }
.gia-row-input { color: #a8ffcd !important; }

/* ADD ROW BUTTON */
.add-row-btn { width: 100%; padding: 9px 16px; border: 1px dashed rgba(255,255,255,0.15); border-radius: 12px; background: none; color: rgba(255,255,255,0.38); font-size: 13px; cursor: pointer; font-family: 'Outfit', sans-serif; transition: all 0.2s; letter-spacing: 0.01em; display: flex; align-items: center; justify-content: flex-end; gap: 6px; }
.add-row-btn:hover { background: rgba(255,255,255,0.05); color: rgba(255,255,255,0.75); border-color: rgba(255,255,255,0.28); }

/* MODAL ACTIONS */
.modal-actions { display: flex; gap: 10px; margin-top: 22px; padding-top: 18px; border-top: 1px solid rgba(255,255,255,0.07); }
.btn-save { flex: 1; padding: 12px; border-radius: 14px; background: linear-gradient(135deg, rgba(0,120,255,0.38), rgba(0,60,200,0.30)); border: 1px solid rgba(255,255,255,0.18); color: #fff; font-size: 14px; font-weight: 500; cursor: pointer; font-family: 'Outfit', sans-serif; box-shadow: inset 0 1px 0 rgba(255,255,255,0.15); transition: all 0.2s; }
.btn-save:hover { background: linear-gradient(135deg, rgba(0,140,255,0.52), rgba(0,80,220,0.42)); transform: translateY(-1px); }
.btn-cancel { padding: 12px 20px; border-radius: 14px; background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.10); color: rgba(255,255,255,0.46); font-size: 14px; cursor: pointer; font-family: 'Outfit', sans-serif; transition: all 0.2s; }
.btn-cancel:hover { background: rgba(255,255,255,0.12); color: rgba(255,255,255,0.82); }

/* DETAIL POPUP */
.detail-mau-block { margin-bottom: 16px; }
.detail-mau-title { font-size: 12px; color: rgba(255,255,255,0.4); text-transform: uppercase; letter-spacing: .06em; margin-bottom: 8px; display: flex; align-items: center; gap: 8px; }
.detail-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(90px,1fr)); gap: 8px; }
.detail-card { background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.09); border-radius: 10px; padding: 10px 12px; text-align: center; }
.detail-size { font-size: 11px; color: rgba(255,255,255,0.38); margin-bottom: 3px; }
.detail-sl   { font-size: 22px; font-weight: 600; color: #fff; }
.detail-sl.zero { color: rgba(255,255,255,0.2); }
.gia-tag { font-size: 11px; padding: 2px 7px; border-radius: 10px; background: rgba(168,255,205,0.10); color: #a8ffcd; border: 1px solid rgba(168,255,205,0.18); }
/* Container cho mỗi khối màu - Nhỏ gọn hơn */
.detail-mau-block {
    background: rgba(255, 255, 255, 0.02);
    border-radius: 12px;
    padding: 15px; /* Giảm từ 20px */
    margin-bottom: 15px;
    border: 1px solid rgba(255, 255, 255, 0.05);
}

/* Tiêu đề màu sắc & Giá - Chữ nhỏ lại chút */
.detail-mau-title {
    display: flex;
    align-items: center;
    gap: 10px;
    margin-bottom: 12px;
    font-size: 13px; /* Giảm từ 14px */
    font-weight: 500;
    color: rgba(255, 255, 255, 0.9);
    text-transform: uppercase;
    letter-spacing: 0.5px;
}

/* Lưới các ô Size - Thu nhỏ độ rộng tối thiểu */
.detail-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(80px, 1fr)); /* Giảm từ 100px xuống 80px */
    gap: 8px; /* Thu hẹp khoảng cách các ô */
}

/* Từng ô Size & Số lượng - Cân đối lại */
.detail-card {
    background: rgba(0, 0, 0, 0.2);
    border: 1px solid rgba(255, 255, 255, 0.06);
    border-radius: 8px; /* Bo góc nhỏ lại cho sắc nét */
    padding: 8px 5px; /* Giảm padding cho ô nhỏ lại */
    text-align: center;
    transition: all 0.2s ease;
}

.detail-card:hover {
    border-color: rgba(168, 255, 205, 0.5);
    background: rgba(168, 255, 205, 0.03);
    transform: translateY(-2px);
}

.detail-size {
    font-size: 9px; /* Chữ size nhỏ lại */
    color: rgba(255, 255, 255, 0.3);
    margin-bottom: 2px;
    font-weight: 600;
}

.detail-sl {
    font-size: 16px; /* Số lượng nhỏ lại cho vừa mắt */
    font-weight: 600;
    color: #fff;
}

.detail-sl.zero {
    color: rgba(255, 255, 255, 0.1);
}

/* Nhãn giá nhỏ gọn xinh xắn */
.gia-tag {
    font-size: 11px;
    padding: 2px 8px;
    background: rgba(168, 255, 205, 0.05);
    border: 1px solid rgba(168, 255, 205, 0.15);
    border-radius: 6px;
    color: #a8ffcd;
}
</style>

<script>
var SIZE_LIST = [
<% for (int i = 0; i < sizeIds.size(); i++) {
    out.print("{id:" + sizeIds.get(i) + ",ten:\"" + sizeNames.get(i) + "\"}");
    if (i < sizeIds.size()-1) out.print(",");
} %>
];

var _globalRowIdx = 0;

function createVariantRow(listId, initMau, initGia, initSizes, initImg, initGiamGia) {
    var ri = _globalRowIdx++;
    var row = document.createElement('div');
    row.className = 'variant-row';
    row.dataset.ri = ri;

    var topDiv = document.createElement('div');
    topDiv.className = 'variant-row-top';
    // CHỈNH LẠI GRID ĐỂ CÓ 4 CỘT: MÀU - ẢNH - GIÁ - NÚT XÓA
    topDiv.style.gridTemplateColumns = "1fr 1fr 120px 120px 36px";

    var mauWrap = document.createElement('div');
    mauWrap.innerHTML = '<label class="form-label">Tên màu</label><input type="text" name="ten_mau_'+ri+'" placeholder="Đen, Trắng..." value="'+(initMau||'')+'">';
    topDiv.appendChild(mauWrap);

    // 3. THÊM Ô NHẬP ẢNH RIÊNG CHO MÀU NÀY
    var imgWrap = document.createElement('div');
    imgWrap.innerHTML = '<label class="form-label">Ảnh theo màu</label><input type="text" name="hinhanh_mau_'+ri+'" placeholder="ao-den.jpg" value="'+(initImg||'')+'">';
    topDiv.appendChild(imgWrap);

    var giaWrap = document.createElement('div');
    giaWrap.innerHTML = '<label class="form-label">Giá (đ)</label><input type="number" name="gia_row_'+ri+'" class="gia-row-input" value="'+(initGia||'')+'">';
    topDiv.appendChild(giaWrap);
    
    var saleWrap = document.createElement('div');
    saleWrap.innerHTML = '<label class="form-label">Giảm (%)</label>' +
    '<input type="number" name="sale_row_'+ri+'" placeholder="0" min="0" max="100" value="'+(initGiamGia||0)+'">';
topDiv.appendChild(saleWrap);

    var delBtn = document.createElement('button');
    delBtn.type = 'button'; delBtn.className = 'del-row-btn'; delBtn.textContent = '×';
    delBtn.onclick = function() { row.remove(); };
    topDiv.appendChild(delBtn);

    row.appendChild(topDiv);

    var sizesLabel = document.createElement('div');
    sizesLabel.style.cssText = 'font-size:11px;font-weight:500;color:rgba(255,255,255,0.35);text-transform:uppercase;letter-spacing:.07em;margin-bottom:8px;';
    sizesLabel.textContent = 'Chọn size & số lượng';
    row.appendChild(sizesLabel);

    var pillsDiv = document.createElement('div');
    pillsDiv.className = 'size-pills';

    SIZE_LIST.forEach(function(sz) {
        var isChecked = initSizes && initSizes[sz.id] !== undefined;
        var slVal = isChecked ? initSizes[sz.id] : '0';

        var wrap = document.createElement('div');
        wrap.className = 'size-pill-wrap';

        var pill = document.createElement('label');
        pill.className = 'size-pill' + (isChecked ? ' checked' : '');

        var cb = document.createElement('input');
        cb.type = 'checkbox';
        cb.name = 'size_ids_' + ri;
        cb.value = sz.id;
        cb.checked = isChecked;

        var checkSpan = document.createElement('span');
        checkSpan.className = 'pill-check';
        checkSpan.textContent = '✓';

        pill.appendChild(cb);
        pill.appendChild(checkSpan);
        pill.appendChild(document.createTextNode(' ' + sz.ten));

        pill.addEventListener('click', function() {
            cb.checked = !cb.checked;
            pill.classList.toggle('checked', cb.checked);
            slInput.style.display = cb.checked ? 'block' : 'none';
            slLbl.style.display   = cb.checked ? 'block' : 'none';
        });

        var slInput = document.createElement('input');
        slInput.type = 'number';
        slInput.min = '0';
        slInput.value = slVal;
        slInput.name = 'sl_' + ri + '_' + sz.id;
        slInput.className = 'size-sl-input';
        slInput.style.display = isChecked ? 'block' : 'none';

        var slLbl = document.createElement('div');
        slLbl.className = 'size-sl-label';
        slLbl.textContent = 'SL';
        slLbl.style.display = isChecked ? 'block' : 'none';

        wrap.appendChild(pill);
        wrap.appendChild(slInput);
        wrap.appendChild(slLbl);
        pillsDiv.appendChild(wrap);
    });

    row.appendChild(pillsDiv);
    return row;
}

function addVariantRow(listId, initMau, initGia, initSizes, initImg, initGiamGia) { // Thêm initGiamGia vào đây
    var list = document.getElementById(listId);
    if (!list) return;
    
    // QUAN TRỌNG: Phải truyền tham số cuối này vào hàm createVariantRow bên dưới
    list.appendChild(createVariantRow(listId, initMau, initGia, initSizes, initImg, initGiamGia));
}

function prepareSubmit(formId, listId) {
    var form = document.getElementById(formId);
    var maxIdx = _globalRowIdx;
    var hid = form.querySelector('input[name=row_count]');
    if (!hid) { hid = document.createElement('input'); hid.type='hidden'; hid.name='row_count'; form.appendChild(hid); }
    hid.value = maxIdx;
    return true;
}

function openAdd() {
    _globalRowIdx = 0;
    document.getElementById('addPopup').style.display = 'flex';
    var list = document.getElementById('variantList_add');
    list.innerHTML = '';
    addVariantRow('variantList_add');
}
function closeAdd() { document.getElementById('addPopup').style.display = 'none'; }

function openEdit(spId, tensp, mota) {
    console.log("Đang sửa SP:", spId, tensp, mota);
    
    // 1. Reset chỉ số dòng và hiển thị Popup
    _globalRowIdx = 0; 
    const editPopup = document.getElementById('editPopup');
    if(editPopup) editPopup.style.display = 'flex';
    
    // 2. Gán dữ liệu cơ bản vào Form
    document.getElementById('eid').value = spId;
    document.getElementById('etensp').value = tensp;
    document.getElementById('emota').value = mota;

    // 3. Hiển thị trạng thái chờ trong list biến thể
    const list = document.getElementById('variantList_edit');
    list.innerHTML = `
        <div style="text-align:center; padding:20px;">
            <p style="color:rgba(255,255,255,0.4); font-size:13px;">
                <i class="fas fa-spinner fa-spin"></i> Đang tải dữ liệu biến thể...
            </p>
        </div>`;

    // 4. Fetch dữ liệu từ Server
    fetch('getVariants.jsp?spid=' + spId)
        .then(response => {
            if (!response.ok) throw new Error('Network response was not ok');
            return response.json();
        })
        .then(data => {
            list.innerHTML = ''; // Xóa dòng chữ "Đang tải"
            
            const mauKeys = Object.keys(data);
            
            if (mauKeys.length === 0) {
                // Nếu không có biến thể nào, tạo 1 dòng trống để người dùng tự nhập
                addVariantRow('variantList_edit');
            } else {
                mauKeys.forEach(mauId => {
                    const entry = data[mauId];
                    
                    // ✅ TRUYỀN ĐẦY ĐỦ 6 THAM SỐ:
                    // 1. ListID, 2. Tên màu, 3. Giá, 4. Map Size, 5. Ảnh, 6. Giảm giá (%)
                    addVariantRow(
                        'variantList_edit', 
                        entry.ten_mau || '', 
                        entry.gia || 0, 
                        entry.sizes || {}, 
                        entry.hinhanh_bien_the || '', 
                        entry.giamgia || 0
                    );
                });
            }
        })
        .catch(err => {
            console.error("Lỗi fetch biến thể:", err);
            list.innerHTML = '<p style="color:#ff7070; padding:10px;">Lỗi tải dữ liệu. Vui lòng thử lại!</p>';
            // Vẫn cho phép thêm dòng mới để chữa cháy
            addVariantRow('variantList_edit');
        });
}
function closeEdit() { document.getElementById('editPopup').style.display = 'none'; }

function openDetail(spId, tensp) {
    document.getElementById('detailTitle').textContent = tensp;
    document.getElementById('detailBody').innerHTML = 
        '<div style="text-align:center; padding:40px; color:rgba(255,255,255,0.3);">Đang tải dữ liệu kho...</div>';
    document.getElementById('detailPopup').style.display = 'flex';

    fetch('getVariants.jsp?spid=' + spId)
        .then(r => r.json())
        .then(data => {
            let h = '';
            Object.keys(data).forEach(mauId => {
                const entry = data[mauId];
                const tenMau = entry.ten_mau || ('Màu #' + mauId);
                const gia = entry.gia ? parseInt(entry.gia).toLocaleString('vi-VN') + ' ₫' : '—';
                
                // Dùng dấu \ trước $ để JSP không báo lỗi 500
                h += `<div class="detail-mau-block">
                        <div class="detail-mau-title">
                            <i class="fas fa-palette" style="color:#a8ffcd; font-size:12px;"></i>
                            <span>\${tenMau}</span>
                            \${entry.hinhanh_bien_the ? 
                                `<img src="/Vennshop/images/\${entry.hinhanh_bien_the}" 
                                 style="width:28px; height:28px; border-radius:6px; object-fit:cover; border:1px solid rgba(255,255,255,0.2); vertical-align:middle; margin-left:8px;">` : ''}
                            <span class="gia-tag" style="margin-left:auto;">\${gia}</span>
                        </div>
                        <div class="detail-grid">`;
                
                // Vẽ các ô Size cho màu này
                SIZE_LIST.forEach(sz => {
                    const sl = (entry.sizes && entry.sizes[sz.id] !== undefined) ? entry.sizes[sz.id] : 0;
                    h += `<div class="detail-card">
                            <div class="detail-size">SIZE \${sz.ten}</div>
                            <div class="detail-sl \${sl == 0 ? 'zero' : ''}">\${sl}</div>
                          </div>`;
                });
                
                h += `  </div>
                      </div>`;
            });
            
            document.getElementById('detailBody').innerHTML = h || 
                '<div style="text-align:center; padding:40px; color:rgba(255,255,255,0.3);">Chưa có dữ liệu biến thể cho sản phẩm này.</div>';
        })
        .catch(err => {
            console.error("Lỗi:", err);
            document.getElementById('detailBody').innerHTML = 
                '<div style="text-align:center; padding:40px; color:#ff7070;">Lỗi khi tải dữ liệu từ máy chủ.</div>';
        });
}
function closeDetail() { document.getElementById('detailPopup').style.display = 'none'; }

document.addEventListener('DOMContentLoaded', function() {
    ['addPopup','editPopup','detailPopup'].forEach(function(id) {
        var el = document.getElementById(id);
        if (el) el.addEventListener('click', function(e) { if (e.target === el) el.style.display = 'none'; });
    });
});

function searchProduct() {
    let input = document.getElementById("searchInput");
    let filter = input.value.toUpperCase();
    let table = document.querySelector("table");
    let tr = table.getElementsByTagName("tr");

    for (let i = 1; i < tr.length; i++) {
        let tdName = tr[i].getElementsByClassName("prod-name")[0];
        let tdId = tr[i].getElementsByTagName("td")[0];
        if (tdName || tdId) {
            let txtValueName = tdName.textContent || tdName.innerText;
            let txtValueId = tdId.textContent || tdId.innerText;
            if (txtValueName.toUpperCase().indexOf(filter) > -1 || txtValueId.toUpperCase().indexOf(filter) > -1) {
                tr[i].style.display = "";
            } else {
                tr[i].style.display = "none";
            }
        }
    }
}
</script>
</head>

<body>

<jsp:include page="menu.jsp"/>
<div class="prism-accent"></div>
<div class="content">

   <%
conn = DBConnection.getConnection();
Statement stStats = conn.createStatement();

// 1. Tổng sản phẩm
int totalSP = 0; 
ResultSet rc = stStats.executeQuery("SELECT COUNT(*) FROM sanpham"); 
if(rc.next()) totalSP = rc.getInt(1);

// 2. Sắp hết hàng (< 10)
int lowStock = 0; 
ResultSet rl = stStats.executeQuery("SELECT COUNT(*) FROM sanpham WHERE soluong > 0 AND soluong < 10"); 
if(rl.next()) lowStock = rl.getInt(1);

// 3. Đã hết hàng (= 0) - THAY CHO PHIÊN BẢN
int outOfStock = 0;
ResultSet ro = stStats.executeQuery("SELECT COUNT(*) FROM sanpham WHERE soluong = 0");
if(ro.next()) outOfStock = ro.getInt(1);

// 4. Giá trị kho (Sản phẩm hữu ích thứ 4)
long totalValue = 0;
ResultSet rv = stStats.executeQuery("SELECT SUM(gia * soluong) FROM sanpham");
if(rv.next()) totalValue = rv.getLong(1);
%>
    <div class="stats-row" style="grid-template-columns: repeat(4, 1fr);"> <div class="stat-card">
        <div class="stat-label">Tổng sản phẩm</div>
        <div class="stat-val"><%=totalSP%></div>
        <div class="stat-tag">Hệ thống</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">Sắp hết hàng</div>
        <div class="stat-val"><%=lowStock%></div>
        <div class="stat-tag amber">Cần nhập</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">Đã hết hàng</div>
        <div class="stat-val" style="color: #ff7070;"><%=outOfStock%></div>
        <div class="stat-tag delete-btn" style="border:none; padding: 2px 8px;">Ngưng bán</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">Giá trị tồn kho</div>
        <div class="stat-val" style="color: #a8ffcd;"><%=String.format("%,.0f", (double)totalValue)%>₫</div>
        <div class="stat-tag blue">Ước tính</div>
    </div>
</div>


    <div class="page-header">
    <div>
        <div class="page-title">Quản lý sản phẩm</div>
        <div class="page-sub">Tổng <%=totalSP%> sản phẩm — quản lý kho và giá biến thể</div>
    </div>
    
    <div style="display: flex; gap: 12px; align-items: center;">
        <div style="position: relative;">
            <i class="fas fa-search" style="position: absolute; left: 12px; top: 50%; transform: translateY(-50%); color: rgba(255,255,255,0.3); font-size: 13px;"></i>
            <input type="text" id="searchInput" onkeyup="searchProduct()" 
                   placeholder="Tìm sản phẩm..." 
                   style="width: 200px; padding: 8px 12px 8px 35px; background: rgba(255,255,255,0.05); border-radius: 20px; border: 1px solid rgba(255,255,255,0.1); font-size: 13px;">
        </div>
        
        <button class="liquid-btn add-btn" onclick="openAdd()">
            <i class="fas fa-plus" style="font-size: 11px; margin-right: 5px;"></i> Thêm sản phẩm
        </button>
    </div>
</div>

    <div class="glass-card">
        <table>
            <thead>
                <tr>
                    <th>ID</th><th>Sản phẩm</th><th>Giá từ</th>
                    <th>Tồn kho</th><th>Hành động</th>
                </tr>
            </thead>
            <tbody>
            <%
            conn = DBConnection.getConnection();
            ResultSet rs = conn.createStatement().executeQuery(
                "SELECT id, tensp, gia, mota, hinhanh, soluong FROM sanpham ORDER BY id DESC");
            while (rs.next()) {
                int    sl      = rs.getInt("soluong");
                String scCls   = sl < 10 ? "low" : "ok";
                String tenJs   = rs.getString("tensp")  != null ? rs.getString("tensp").replace("'","\\'").replace("\"","&quot;") : "";
                String motaJs  = rs.getString("mota")   != null ? rs.getString("mota").replace("'","\\'").replace("\"","&quot;").replace("\n"," ") : "";
                String imgVal  = rs.getString("hinhanh") != null ? rs.getString("hinhanh") : "";
            %>
            <tr>
                <td style="color:rgba(255,255,255,0.3);font-size:12px;">#<%=rs.getInt("id")%></td>
                <td>
                    <div class="prod-wrap">
                        <img class="prod-thumb" src="/Vennshop/images/<%=imgVal%>" alt="" onerror="this.style.display='none'">
                        <div>
                            <div class="prod-name"><%=rs.getString("tensp")%></div>
                            <div class="prod-desc"><%=rs.getString("mota") != null ? rs.getString("mota") : "Chưa có mô tả"%></div>
                        </div>
                    </div>
                </td>
                <td><span class="price"><%=String.format("%,.0f", rs.getDouble("gia"))%> ₫</span></td>
                <td><span class="stock <%=scCls%>"><span class="stock-dot"></span><%=sl%></span></td>
                <td>
                    <div class="btn-group">
                        <button class="liquid-btn kho-btn" onclick="openDetail('<%=rs.getInt("id")%>','<%=tenJs%>')">☰ Kho</button>
                        <button class="liquid-btn edit-btn" 
    onclick="openEdit('<%=rs.getInt("id")%>','<%=tenJs%>','<%=motaJs%>')">
    ✎ Sửa
</button>
                        <a class="liquid-btn delete-btn"
                           href="products.jsp?delete=<%=rs.getInt("id")%>"
                           onclick="return confirm('Xác nhận xóa sản phẩm này?\nThao tác không thể hoàn tác.')">
                            ✕ Xóa
                        </a>
                    </div>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>

<!-- ================= POPUP: THÊM ================= -->
<div class="popup" id="addPopup">
    <div class="popup-box">
        <div class="popup-title">✦ Thêm sản phẩm <span>mới</span></div>
        <form id="formAdd" method="post" action="products.jsp" onsubmit="return prepareSubmit('formAdd','variantList_add')">
            <input type="hidden" name="action" value="add">

            <div class="form-row-2">
    <div>
        <label class="form-label">Tên sản phẩm</label>
        <input type="text" name="tensp" id="atensp" placeholder="VD: Áo thun oversize basic" required>
    </div>
    <div>
        <label class="form-label">Mô tả ngắn</label>
        <input type="text" name="mota" id="amota" placeholder="Chất liệu, kiểu dáng...">
    </div>
</div>

            <div class="form-section">📦 Biến thể — màu &amp; size</div>
            <div class="variant-list" id="variantList_add"></div>
            <button type="button" class="add-row-btn" onclick="addVariantRow('variantList_add')">
                <span>＋ Thêm màu</span>
            </button>

            <div class="modal-actions">
                <button type="submit" class="btn-save">Lưu sản phẩm</button>
                <button type="button" class="btn-cancel" onclick="closeAdd()">Hủy</button>
            </div>
        </form>
    </div>
</div>

<!-- ================= POPUP: SỬA ================= -->
<div class="popup" id="editPopup">
    <div class="popup-box" style="width: 950px; max-width: 95vw;">
        <div class="popup-title">✎ Chỉnh sửa <span>sản phẩm</span></div>
        
        <form id="formEdit" method="post" action="products.jsp" onsubmit="return prepareSubmit('formEdit','variantList_edit')">
            <input type="hidden" name="action" value="update">
            <input type="hidden" id="eid" name="id">

            <div class="form-row-2" style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 20px;">
                <div>
                    <label class="form-label">Tên sản phẩm</label>
                    <input type="text" id="etensp" name="tensp" placeholder="Nhập tên sản phẩm..." required>
                </div>
                <div>
                    <label class="form-label">Mô tả ngắn</label>
                    <input type="text" id="emota" name="mota" placeholder="Chất liệu, kiểu dáng...">
                </div>
            </div>

            <div class="form-section" style="margin-top: 25px;">📦 Biến thể — mỗi màu một ảnh riêng</div>
            
            <div class="variant-list" id="variantList_edit" style="margin-bottom: 15px;">
                </div>

            <button type="button" class="add-row-btn" onclick="addVariantRow('variantList_edit')" style="margin-bottom: 20px;">
                <span>＋ Thêm màu sắc mới</span>
            </button>

            <div class="modal-actions">
                <button type="submit" class="btn-save">Lưu các thay đổi</button>
                <button type="button" class="btn-cancel" onclick="closeEdit()">Hủy bỏ</button>
            </div>
        </form>
    </div>
</div>

<!-- ================= POPUP: KHO ================= -->
<div class="popup" id="detailPopup">
    <div class="popup-box" style="width: 950px; max-width: 95vw;">
        <div class="popup-title">
            <i class="fas fa-boxes" style="color: #a8ffcd; margin-right: 8px;"></i>
            Chi tiết kho — <span id="detailTitle" style="opacity:1; color:#a8ffcd"></span>
        </div>
        
        <div id="detailBody" style="margin-top: 20px;"></div>
        
        <div class="modal-actions">
            <button type="button" class="btn-cancel" style="flex:1" onclick="closeDetail()">Đóng</button>
        </div>
    </div>
</div>

</body>
</html>
