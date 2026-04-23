package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import util.DBConnection;

@WebServlet("/MarkChatAsReadServlet")
public class MarkChatAsReadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession();
        Integer customerId = (Integer) session.getAttribute("customerID");

        if (customerId == null) {
            out.print("{\"status\":\"error\",\"message\":\"Not logged in\"}");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // Logic: Đánh dấu tất cả tin nhắn từ Shop gửi cho khách này là đã đọc
            String sql = "UPDATE tinnhan SET is_read = 1 " +
                         "WHERE khachhang_id = ? AND nguoi_gui = 'shop' AND is_read = 0";

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, customerId);

            int updated = ps.executeUpdate();
            out.print("{\"status\":\"success\",\"updated\":" + updated + "}");

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"status\":\"error\",\"message\":\"Server error\"}");
        }
    }
}