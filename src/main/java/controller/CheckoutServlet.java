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

        String fullname = request.getParameter("fullname");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String promoCode = request.getParameter("promo"); 

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); 

            // 1. Tính tổng tiền gốc từ giỏ hàng
            double totalAmount = 0;
            String sqlCheckCart = "SELECT SUM(gh.soluong * sp.gia) FROM giohang gh JOIN sanpham sp ON gh.sanpham_id = sp.id WHERE gh.khachhang_id = ?";
            PreparedStatement psCheck = conn.prepareStatement(sqlCheckCart);
            psCheck.setInt(1, customerId);
            ResultSet rsSum = psCheck.executeQuery();
            if (rsSum.next()) {
                totalAmount = rsSum.getDouble(1);
            }

            if (totalAmount <= 0) {
                response.sendRedirect("cart.jsp?error=empty");
                return;
            }

            // 2. --- LOGIC GIẢM GIÁ TỪ DATABASE (CÁCH 3) ---
            double discountPercent = 0;
            if (promoCode != null && !promoCode.trim().isEmpty()) {
                // Chỉ lấy mã nếu: đúng mã, còn hạn (ngay_het_han > NOW) và đang bật (trang_thai = 1)
                String sqlCheckPromo = "SELECT phan_tram_giam FROM magiamgia " +
                                       "WHERE ma_code = ? AND ngay_het_han > NOW() AND trang_thai = 1";
                try (PreparedStatement psPromo = conn.prepareStatement(sqlCheckPromo)) {
                    psPromo.setString(1, promoCode.trim().toUpperCase());
                    ResultSet rsPromo = psPromo.executeQuery();
                    if (rsPromo.next()) {
                        discountPercent = rsPromo.getDouble("phan_tram_giam");
                    }
                }
            }
            
            // Tính số tiền cuối cùng sau khi đã áp mã từ DB
            double finalAmount = totalAmount * (1 - discountPercent);
            // ----------------------------------------------

            // 3. Chèn vào bảng DONHANG
            String sqlOrder = "INSERT INTO donhang (khachhang_id, tongtien, trangthai, hoten, sdt, diachi) VALUES (?, ?, 'choduyet', ?, ?, ?)";
            PreparedStatement psOrder = conn.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS);
            psOrder.setInt(1, customerId);
            psOrder.setDouble(2, finalAmount); 
            psOrder.setString(3, fullname);
            psOrder.setString(4, phone);
            psOrder.setString(5, address);
            psOrder.executeUpdate();

            ResultSet rsKeys = psOrder.getGeneratedKeys();
            int orderId = 0;
            if (rsKeys.next()) {
                orderId = rsKeys.getInt(1);
            }

            // 4. Chèn vào bảng CHITIETDONHANG
            String sqlMoveDetails = "INSERT INTO chitietdonhang (donhang_id, sanpham_id, size_id, mau_id, soluong, gia) " +
                                    "SELECT ?, gh.sanpham_id, gh.size_id, gh.mau_id, gh.soluong, sp.gia " +
                                    "FROM giohang gh JOIN sanpham sp ON gh.sanpham_id = sp.id WHERE gh.khachhang_id = ?";
            PreparedStatement psMove = conn.prepareStatement(sqlMoveDetails);
            psMove.setInt(1, orderId);
            psMove.setInt(2, customerId);
            psMove.executeUpdate();

            // 5. Xoá sạch giỏ hàng
            String sqlClearCart = "DELETE FROM giohang WHERE khachhang_id = ?";
            PreparedStatement psClear = conn.prepareStatement(sqlClearCart);
            psClear.setInt(1, customerId);
            psClear.executeUpdate();

            conn.commit(); 
            response.sendRedirect("index.jsp?checkout=success");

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