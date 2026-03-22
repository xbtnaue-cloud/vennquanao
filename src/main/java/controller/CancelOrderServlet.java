package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import util.DBConnection;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/CancelOrderServlet")
public class CancelOrderServlet extends HttpServlet {
	 private static final long serialVersionUID = 1L;
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        
        String orderId = request.getParameter("id");
        String reason = request.getParameter("reason");
        
        if (orderId == null || reason == null) {
            out.print("{\"status\":\"error\", \"message\":\"Thiếu thông tin hủy đơn!\"}");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // CẬP NHẬT TRẠNG THÁI VÀ LÝ DO HỦY
            String sql = "UPDATE donhang SET trangthai = 'huy', ly_do_huy = ? WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, reason);
            ps.setInt(2, Integer.parseInt(orderId));
            
            int rowAffected = ps.executeUpdate();
            
            if (rowAffected > 0) {
                out.print("{\"status\":\"success\"}");
            } else {
                out.print("{\"status\":\"error\", \"message\":\"Không tìm thấy đơn hàng!\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\":\"error\", \"message\":\"Lỗi hệ thống: " + e.getMessage() + "\"}");
        }
    }
}