package controller;

import java.io.IOException;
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
        
        HttpSession session = request.getSession();
        Integer customerId = (Integer) session.getAttribute("customerID");

        if (customerId != null) {
            try (Connection conn = DBConnection.getConnection()) {
                // Cập nhật tất cả thông báo của user này thành đã đọc (is_read = 1)
                // Lưu ý: Tên cột trong DB của ní phải là is_read hoặc trang_thai tùy ní đặt
                String sql = "UPDATE thongbao SET is_read = 1 WHERE khachhang_id = ? AND is_read = 0";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setInt(1, customerId);
                ps.executeUpdate();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}