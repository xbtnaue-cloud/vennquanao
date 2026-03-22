package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import util.DBConnection;

@WebServlet("/UpdateCartQtyServlet")
public class UpdateCartQtyServlet extends HttpServlet {
	 private static final long serialVersionUID = 1L;
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int cartId = Integer.parseInt(request.getParameter("id"));
        String action = request.getParameter("action");

        try (Connection conn = DBConnection.getConnection()) {
            String sql = "";
            if ("inc".equals(action)) {
                sql = "UPDATE giohang SET soluong = soluong + 1 WHERE id = ?";
            } else {
                // Giảm nhưng không được nhỏ hơn 1
                sql = "UPDATE giohang SET soluong = CASE WHEN soluong > 1 THEN soluong - 1 ELSE 1 END WHERE id = ?";
            }
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, cartId);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
        
        response.sendRedirect("cart.jsp"); // Quay lại giỏ hàng để thấy thay đổi
    }
}