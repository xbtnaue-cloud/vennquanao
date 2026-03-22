package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import util.DBConnection;

@WebServlet("/AddToCartServlet")
public class AddToCartServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        HttpSession session = request.getSession();
        
        // 1. Lấy User ID từ session (Khách đã đăng nhập mới lưu CSDL)
        Integer khachhangId = (Integer) session.getAttribute("customerID");
        
        if (khachhangId == null) {
            out.print("{\"status\":\"error\", \"message\":\"Ní chưa đăng nhập kìa!\"}");
            return;
        }

        try {
            // 2. Lấy dữ liệu từ nút bấm gửi lên
            int spId = Integer.parseInt(request.getParameter("productId"));
            int sizeId = Integer.parseInt(request.getParameter("sizeId"));
            int mauId = Integer.parseInt(request.getParameter("mauId"));
            int qty = Integer.parseInt(request.getParameter("quantity"));

            Connection conn = DBConnection.getConnection();

            // 3. KIỂM TRA: Nếu món này (cùng size, cùng màu) đã có trong giỏ thì UPDATE số lượng
            String checkSql = "SELECT id FROM giohang WHERE khachhang_id=? AND sanpham_id=? AND size_id=? AND mau_id=?";
            PreparedStatement psCheck = conn.prepareStatement(checkSql);
            psCheck.setInt(1, khachhangId);
            psCheck.setInt(2, spId);
            psCheck.setInt(3, sizeId);
            psCheck.setInt(4, mauId);
            ResultSet rs = psCheck.executeQuery();

            if (rs.next()) {
                // Đã có rồi -> Cập nhật thêm số lượng
                String updateSql = "UPDATE giohang SET soluong = soluong + ? WHERE id = ?";
                PreparedStatement psUpdate = conn.prepareStatement(updateSql);
                psUpdate.setInt(1, qty);
                psUpdate.setInt(2, rs.getInt("id"));
                psUpdate.executeUpdate();
            } else {
                // Chưa có -> Thêm mới dòng vào bảng giohang
                String insertSql = "INSERT INTO giohang (khachhang_id, sanpham_id, size_id, mau_id, soluong) VALUES (?, ?, ?, ?, ?)";
                PreparedStatement psInsert = conn.prepareStatement(insertSql);
                psInsert.setInt(1, khachhangId);
                psInsert.setInt(2, spId);
                psInsert.setInt(3, sizeId);
                psInsert.setInt(4, mauId);
                psInsert.setInt(5, qty);
                psInsert.executeUpdate();
            }

            conn.close();
            out.print("{\"status\":\"success\", \"message\":\"Đã đồng bộ giỏ hàng hệ thống!\"}");

        } catch (Exception e) {
            out.print("{\"status\":\"error\", \"message\":\"Lỗi CSDL: " + e.getMessage() + "\"}");
        }
    }
}