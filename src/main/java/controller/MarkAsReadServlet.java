package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import util.DBConnection;

@WebServlet("/MarkAsReadServlet")
public class MarkAsReadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        // Lấy notificationId từ request (AJAX gửi lên)
        String notiIdParam = request.getParameter("id");

        try (Connection conn = DBConnection.getConnection()) {
            String sql;
            PreparedStatement ps;

            if (notiIdParam != null) {
                // Đọc 1 thông báo cụ thể
                sql = "UPDATE thongbao SET is_read = 1 WHERE id = ?";
                ps = conn.prepareStatement(sql);
                ps.setInt(1, Integer.parseInt(notiIdParam));
            } else {
                // Nếu không truyền id, hiểu là "Đánh dấu tất cả là đã đọc" cho User hiện tại
                Integer customerId = (Integer) request.getSession().getAttribute("customerID");
                sql = "UPDATE thongbao SET is_read = 1 WHERE khachhang_id = ? AND is_read = 0";
                ps = conn.prepareStatement(sql);
                ps.setInt(1, customerId);
            }

            int updated = ps.executeUpdate();
            out.print("{\"status\":\"success\",\"updated\":" + updated + "}");

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\":\"error\",\"message\":\"Server error\"}");
        }
    }
}