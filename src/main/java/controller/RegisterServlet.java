package controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import util.DBConnection;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        
        String fullname = request.getParameter("fullname");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        Connection conn = null;
        PreparedStatement psCheck = null;
        PreparedStatement psInsert = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            
            // 1. Kiểm tra tồn tại
            String checkSql = "SELECT id FROM taikhoan_khach WHERE email = ? OR username = ?";
            psCheck = conn.prepareStatement(checkSql);
            psCheck.setString(1, email);
            psCheck.setString(2, fullname);
            rs = psCheck.executeQuery();

            if (rs.next()) {
                // Đổi sang Redirect để URL ko bị kẹt ở Servlet
                response.sendRedirect("register.jsp?error=exists");
            } else {
                // 2. Chèn mới
                String sql = "INSERT INTO taikhoan_khach (username, email, password, status) VALUES (?, ?, ?, 'active')";
                psInsert = conn.prepareStatement(sql);
                psInsert.setString(1, fullname);
                psInsert.setString(2, email);
                psInsert.setString(3, password); 
                
                int result = psInsert.executeUpdate();
                if (result > 0) {
                    response.sendRedirect("login.jsp?success=1");
                } else {
                    response.sendRedirect("register.jsp?error=fail");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("register.jsp?error=system");
        } finally {
            try {
                if (rs != null) rs.close();
                if (psCheck != null) psCheck.close();
                if (psInsert != null) psInsert.close();
                if (conn != null) conn.close();
            } catch (SQLException ex) { ex.printStackTrace(); }
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doPost(request, response);
    }
}