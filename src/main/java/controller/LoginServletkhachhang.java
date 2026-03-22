package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import util.DBConnection;

@WebServlet("/LoginServletkhachhang")
public class LoginServletkhachhang extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String userParam = request.getParameter("username"); 
        String password = request.getParameter("password");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            
            // Bước 1: Tìm tài khoản khớp User/Email và Password (Bỏ lọc status ở đây)
            String sql = "SELECT * FROM taikhoan_khach WHERE (email = ? OR username = ?) AND password = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, userParam);
            ps.setString(2, userParam);
            ps.setString(3, password);
            
            rs = ps.executeQuery();

            if (rs.next()) {
                // Bước 2: Lấy trạng thái tài khoản
                String status = rs.getString("status");

                if ("locked".equalsIgnoreCase(status)) {
                    // TRƯỜNG HỢP BỊ KHÓA: Chuyển hướng với mã lỗi 'locked'
                    response.sendRedirect("login.jsp?error=locked");
                } else {
                    // TRƯỜNG HỢP HOẠT ĐỘNG: Đăng nhập thành công
                    HttpSession session = request.getSession();
                    session.setAttribute("customerID", rs.getInt("id"));
                    session.setAttribute("customerName", rs.getString("username"));
                    
                    response.sendRedirect("index.jsp");
                }
            } else {
                // TRƯỜNG HỢP SAI THÔNG TIN: Chuyển hướng với mã lỗi 'invalid'
                response.sendRedirect("login.jsp?error=invalid");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("login.jsp?error=system");
        } finally {
            // Giải phóng tài nguyên
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) conn.close();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doPost(request, response);
    }
}