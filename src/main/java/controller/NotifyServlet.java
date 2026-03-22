package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import util.DBConnection;

@WebServlet("/NotifyServlet")
public class NotifyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        // ⭐ FIX LỖI TIẾNG VIỆT
        request.setCharacterEncoding("UTF-8");

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try {
            int customerId = Integer.parseInt(request.getParameter("customerId"));
            String content = request.getParameter("content");

            Connection conn = DBConnection.getConnection();

            String sql = "INSERT INTO thongbao (khachhang_id, noidung, is_read) VALUES (?, ?, 0)";
            PreparedStatement ps = conn.prepareStatement(sql);

            ps.setInt(1, customerId);
            ps.setString(2, content); // hoặc ps.setNString nếu muốn chắc chắn Unicode

            int row = ps.executeUpdate();

            if (row > 0) {
                out.print("{\"status\":\"success\"}");
            } else {
                out.print("{\"status\":\"error\",\"message\":\"Không thể lưu\"}");
            }

            conn.close();

        } catch (Exception e) {
            e.printStackTrace(); // ⭐ nên log ra console
            out.print("{\"status\":\"error\",\"message\":\"" + e.getMessage() + "\"}");
        }
    }
}