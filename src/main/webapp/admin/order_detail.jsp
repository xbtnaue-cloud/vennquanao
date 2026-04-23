<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    String idParam = request.getParameter("id");
    
    if(idParam != null) {
        int orderId = Integer.parseInt(idParam);
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            
            // 1. Lấy danh sách sản phẩm
           // --- SỬA SQL: Lấy ảnh từ bảng sanpham_chitiet của ní ---
String sqlItems = "SELECT sp.tensp, s.ten_size, m.ten_mau, c.soluong, c.gia, sc.hinhanh_bien_the " +
                  "FROM chitietdonhang c " +
                  "JOIN sanpham sp ON c.sanpham_id = sp.id " +
                  "JOIN size s     ON c.size_id    = s.id " +
                  "JOIN mau m      ON c.mau_id     = m.id " +
                  "LEFT JOIN sanpham_chitiet sc ON c.sanpham_id = sc.sanpham_id " +
                  "AND c.size_id = sc.size_id AND c.mau_id = sc.mau_id " +
                  "WHERE c.donhang_id = ?";
            
            PreparedStatement psItems = conn.prepareStatement(sqlItems);
            psItems.setInt(1, orderId);
            ResultSet rsItems = psItems.executeQuery();
            
            while(rsItems.next()) {
                double gia = rsItems.getDouble("gia");
                int sl = rsItems.getInt("soluong");
                
                // Lấy đúng tên cột trong DB của ní là hinhanh_bien_the
                String anhPath = rsItems.getString("hinhanh_bien_the");
                if(anhPath == null || anhPath.isEmpty()) anhPath = "default.jpg"; 
        %>
            <tr>
                <td style="padding: 10px 15px; width: 80px;">
                    <div style="width: 50px; height: 50px; border-radius: 10px; overflow: hidden; border: 1px solid rgba(255,255,255,0.1); background: rgba(255,255,255,0.05);">
                        <img src="${pageContext.request.contextPath}/images/<%= anhPath %>" 
                         style="width: 100%; height: 100%; object-fit: cover;" 
                         alt="product">
                             style="width: 100%; height: 100%; object-fit: cover;" alt="product">
                    </div>
                </td>
                <td style="padding: 15px;">
                    <div style="color: #fff; font-weight: 500;"><%= rsItems.getString("tensp") %></div>
                </td>
                <td style="text-align: center;"><%= rsItems.getString("ten_size") %></td>
                <td style="text-align: center; color: #a8ffcd;"><%= rsItems.getString("ten_mau") %></td>
                <td style="text-align: center;"><%= sl %></td>
                <td style="text-align: center; color: #a8c8ff;"><%= String.format("%,.0f", gia) %>₫</td>
                <td style="text-align: center; color: #fff; font-weight: 600;">
                    <%= String.format("%,.0f", gia * sl) %>₫
                </td>
            </tr>
<%
            }

            // 2. Lấy thông tin tổng quát của đơn hàng (tamtinh, phiship, giamgia...)
            String sqlOrder = "SELECT tamtinh, phiship, giamgia, ma_giam_gia, phuong_thuc_tt, tongtien FROM donhang WHERE id = ?";
            PreparedStatement psOrder = conn.prepareStatement(sqlOrder);
            psOrder.setInt(1, orderId);
            ResultSet rsOrder = psOrder.executeQuery();
            
            if(rsOrder.next()) {
                // Chúng ta sẽ dùng một hàng đặc biệt hoặc ID để JavaScript bốc dữ liệu này ra Summary
%>
                <tr id="data-summary" style="display:none;">
    <td colspan="7">
        <div class="summary-row">
            <div class="summary-item">
                <span class="summary-label">Thanh toán</span>
                <span class="summary-value" style="color: #40e0a0;">
                    💳 <%= rsOrder.getString("phuong_thuc_tt").toUpperCase() %>
                </span>
            </div>

            <div class="summary-item">
                <span class="summary-label">Mã giảm giá</span>
                <span class="summary-value" style="color: #ffc940;">
                    🎟 <%= (rsOrder.getString("ma_giam_gia") != null ? rsOrder.getString("ma_giam_gia") : "N/A") %>
                </span>
            </div>

            <div class="summary-item">
                <span class="summary-label">Tạm tính</span>
                <span class="summary-value"><%= String.format("%,.0f", rsOrder.getDouble("tamtinh")) %>₫</span>
            </div>

            <div class="summary-item">
                <span class="summary-label">Đã giảm</span>
                <span class="summary-value" style="color: #ff7070;">-<%= String.format("%,.0f", rsOrder.getDouble("giamgia")) %>₫</span>
            </div>

            <div class="summary-item">
                <span class="summary-label">Phí Ship</span>
                <span class="summary-value" style="color: #60b0ff;">+<%= String.format("%,.0f", rsOrder.getDouble("phiship")) %>₫</span>
            </div>

            <div class="summary-item" style="padding-left: 20px; border-left: 1px solid rgba(255,255,255,0.1);">
                <span class="summary-label">Tổng thanh toán</span>
                <span class="summary-value" style="font-size: 22px; color: #fff; text-shadow: 0 0 10px rgba(0,140,255,0.5);">
                    <%= String.format("%,.0f", rsOrder.getDouble("tongtien")) %>₫
                </span>
            </div>
        </div>
    </td>
</tr>
<%
            }
        } catch(Exception e) {
            out.print("<tr><td colspan='5' style='color:#ff7070;'>Lỗi: " + e.getMessage() + "</td></tr>");
        } finally {
            if(conn != null) conn.close();
        }
    }
%>