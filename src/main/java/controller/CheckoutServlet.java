package controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import util.DBConnection;

@WebServlet("/CheckoutServlet")
public class CheckoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession();
        Integer customerId = (Integer) session.getAttribute("customerID");

        if (customerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // ── Đọc dữ liệu từ form ──────────────────────────────────────────────
        String fullname   = request.getParameter("fullname");
        String phone      = request.getParameter("phone");
        String province   = request.getParameter("province");   // mã tỉnh
        String address    = request.getParameter("address");
        String promoCode  = request.getParameter("promo");
        String payMethod  = request.getParameter("pay-method"); 

        // Địa chỉ đầy đủ
        String provinceName = request.getParameter("provinceName");
        String wardName     = request.getParameter("wardName");
        StringBuilder fullAddress = new StringBuilder(address != null ? address : "");
        if (wardName != null && !wardName.trim().isEmpty()) {
            fullAddress.append(", ").append(wardName.trim());
        }
        if (provinceName != null && !provinceName.trim().isEmpty()) {
            fullAddress.append(", ").append(provinceName.trim());
        }

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Bắt đầu Transaction

            // ── 1. Tính tổng tiền gốc từ giỏ hàng ──────────────────────────────
            double subtotal = 0;
         // Sử dụng COALESCE để lấy giá biến thể, nếu biến thể không có giá (bằng 0 hoặc null) thì mới lấy giá sản phẩm chính
            String sqlSum = "SELECT SUM(gh.soluong * (COALESCE(NULLIF(spct.gia, 0), sp.gia) * (100 - COALESCE(spct.giamgia, 0)) / 100)) " +
                    "FROM giohang gh " +
                    "JOIN sanpham sp ON gh.sanpham_id = sp.id " +
                    "LEFT JOIN sanpham_chitiet spct ON gh.sanpham_id = spct.sanpham_id " +
                    "AND gh.size_id = spct.size_id AND gh.mau_id = spct.mau_id " +
                    "WHERE gh.khachhang_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(sqlSum)) {
                ps.setInt(1, customerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) subtotal = rs.getDouble(1);
                }
            }

            if (subtotal <= 0) {
                response.sendRedirect("cart.jsp?error=empty");
                return;
            }

            // ── 2. Xác minh phí ship ──────────────────────────────────────────
            double shipFee = (province != null && province.trim().equals("40")) ? 20000 : 35000;
            if (subtotal >= 1000000) shipFee = 0; 

            // ── 3. Xác minh mã giảm giá ───────────────────────────────────────
            double discountAmount = 0;
            String appliedPromo = null;
            if (promoCode != null && !promoCode.trim().isEmpty()) {
                String sqlPromo = "SELECT phan_tram_giam FROM magiamgia " +
                                  "WHERE ma_code = ? AND ngay_het_han > NOW() AND trang_thai = 1";
                try (PreparedStatement ps = conn.prepareStatement(sqlPromo)) {
                    ps.setString(1, promoCode.trim().toUpperCase());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            double pct = rs.getDouble("phan_tram_giam");
                            discountAmount = subtotal * pct;
                            appliedPromo = promoCode.trim().toUpperCase();
                        }
                    }
                }
            }

            // ── 4. Tính tổng cuối ─────────────────────────────────────────────
            double finalAmount = Math.max(0, subtotal - discountAmount + shipFee);

            // ── 5. Chèn đơn hàng & Lấy ID ─────────────────────────────────────
            String sqlOrder = "INSERT INTO donhang (khachhang_id, tongtien, tamtinh, phiship, giamgia, " +
                              "ma_giam_gia, phuong_thuc_tt, trangthai, hoten, sdt, diachi) " +
                              "VALUES (?, ?, ?, ?, ?, ?, ?, 'choduyet', ?, ?, ?)";

            int orderId = 0;
            try (PreparedStatement ps = conn.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, customerId);
                ps.setDouble(2, finalAmount);
                ps.setDouble(3, subtotal);
                ps.setDouble(4, shipFee);
                ps.setDouble(5, discountAmount);
                ps.setString(6, appliedPromo);
                ps.setString(7, payMethod != null ? payMethod : "cod");
                ps.setString(8, fullname);
                ps.setString(9, phone);
                ps.setString(10, fullAddress.toString());
                ps.executeUpdate();

                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) orderId = keys.getInt(1);
                }
            }
         // ── 6.5. CẬP NHẬT GIẢM SỐ LƯỢNG TRONG KHO ──────────────────────
         // Lấy danh sách sản phẩm trong giỏ để trừ kho tương ứng
         String sqlUpdateStock = "UPDATE sanpham_chitiet SET soluong = soluong - ? " +
                                 "WHERE sanpham_id = ? AND size_id = ? AND mau_id = ?";

         // Đồng thời giảm tổng số lượng ở bảng sanpham chính
         String sqlUpdateTotalStock = "UPDATE sanpham SET soluong = soluong - ? WHERE id = ?";

         try (PreparedStatement psStock = conn.prepareStatement(sqlUpdateStock);
              PreparedStatement psTotal = conn.prepareStatement(sqlUpdateTotalStock);
              // Truy vấn lại giỏ hàng để lấy thông tin cụ thể từng món khách vừa mua
              PreparedStatement psGetCart = conn.prepareStatement("SELECT sanpham_id, size_id, mau_id, soluong FROM giohang WHERE khachhang_id = ?")) {
             
             psGetCart.setInt(1, customerId);
             try (ResultSet rsCart = psGetCart.executeQuery()) {
                 while (rsCart.next()) {
                     int spId = rsCart.getInt("sanpham_id");
                     int szId = rsCart.getInt("size_id");
                     int mId  = rsCart.getInt("mau_id");
                     int qty  = rsCart.getInt("soluong");

                     // Trừ kho biến thể (Size/Màu)
                     psStock.setInt(1, qty);
                     psStock.setInt(2, spId);
                     psStock.setInt(3, szId);
                     psStock.setInt(4, mId);
                     psStock.addBatch();

                     // Trừ kho tổng của sản phẩm
                     psTotal.setInt(1, qty);
                     psTotal.setInt(2, spId);
                     psTotal.addBatch();
                 }
             }
             psStock.executeBatch();
             psTotal.executeBatch();
         }
            // ── 6. Chèn chi tiết đơn hàng & Xóa giỏ hàng ──────────────────────
            if (orderId > 0) {
                // Chèn chi tiết
            	// Sửa lại đoạn chèn vào chitietdonhang
            	String sqlDetail = "INSERT INTO chitietdonhang (donhang_id, sanpham_id, size_id, mau_id, soluong, gia) " +
                        "SELECT ?, gh.sanpham_id, gh.size_id, gh.mau_id, gh.soluong, " +
                        "(COALESCE(NULLIF(spct.gia, 0), sp.gia) * (100 - COALESCE(spct.giamgia, 0)) / 100) " + // ✅ Công thức tính giá sale
                        "FROM giohang gh " +
                        "JOIN sanpham sp ON gh.sanpham_id = sp.id " +
                        "LEFT JOIN sanpham_chitiet spct ON gh.sanpham_id = spct.sanpham_id " +
                        "AND gh.size_id = spct.size_id AND gh.mau_id = spct.mau_id " +
                        "WHERE gh.khachhang_id = ?";
                try (PreparedStatement ps = conn.prepareStatement(sqlDetail)) {
                    ps.setInt(1, orderId);
                    ps.setInt(2, customerId);
                    ps.executeUpdate();
                }

                // Xóa giỏ hàng
                try (PreparedStatement ps = conn.prepareStatement("DELETE FROM giohang WHERE khachhang_id = ?")) {
                    ps.setInt(1, customerId);
                    ps.executeUpdate();
                }

                conn.commit(); // Hoàn tất mọi thứ
                response.sendRedirect("index.jsp?checkout=success");
            } else {
                throw new SQLException("Không thể tạo đơn hàng.");
            }

        } catch (Exception e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            e.printStackTrace();
            response.getWriter().print("Lỗi hệ thống: " + e.getMessage());
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
        }
    }
}
