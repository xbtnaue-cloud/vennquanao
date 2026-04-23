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

        // ✅ Fix tiếng Việt
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        PrintWriter out = response.getWriter();

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            // =============================
            // 1. LẤY DATA TỪ FRONTEND
            // =============================
            String customerStr = request.getParameter("customerId");
            String productStr  = request.getParameter("productId");
            String content     = request.getParameter("content");

            // =============================
            // 2. VALIDATE
            // =============================
            if (customerStr == null || productStr == null || content == null
                    || customerStr.isEmpty() || productStr.isEmpty() || content.isEmpty()) {

                out.print("{\"status\":\"error\",\"message\":\"Thiếu dữ liệu đầu vào\"}");
                return;
            }

            int customerId = Integer.parseInt(customerStr);
            int productId  = Integer.parseInt(productStr);

            // =============================
            // 3. KẾT NỐI DB
            // =============================
            conn = DBConnection.getConnection();

            // =============================
            // 4. INSERT THÔNG BÁO
            // =============================
            String sql = "INSERT INTO thongbao(khachhang_id, noidung, sanpham_id) VALUES (?, ?, ?)";
            ps = conn.prepareStatement(sql);

            ps.setInt(1, customerId);
            ps.setString(2, content);
            ps.setInt(3, productId);

            int row = ps.executeUpdate();

            // =============================
            // 5. RESPONSE JSON
            // =============================
            if (row > 0) {
                out.print("{\"status\":\"success\"}");
            } else {
                out.print("{\"status\":\"error\",\"message\":\"Không thể lưu thông báo\"}");
            }

        } catch (NumberFormatException e) {
            out.print("{\"status\":\"error\",\"message\":\"Sai định dạng ID\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\":\"error\",\"message\":\"Lỗi server\"}");
        } finally {
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }
}