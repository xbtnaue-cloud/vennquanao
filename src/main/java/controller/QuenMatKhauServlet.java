package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import util.DBConnection; // Trong ảnh của ní, file này nằm trong thư mục 'util'

@WebServlet("/QuenMatKhauServlet")
public class QuenMatKhauServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String email = request.getParameter("email");
        String newPass = request.getParameter("newPassword");
        String confirmPass = request.getParameter("confirmPassword");

        if (newPass != null && newPass.equals(confirmPass)) {
            Connection conn = null;
            PreparedStatement ps = null;
            
            try {
                conn = DBConnection.getConnection(); 
                
                // Sửa tên bảng thành 'taikhoan_khach' cho khớp với SQL
                String sql = "UPDATE taikhoan_khach SET password = ? WHERE email = ?";
                
                ps = conn.prepareStatement(sql);
                ps.setString(1, newPass); 
                ps.setString(2, email);
                
                int result = ps.executeUpdate();
                
                if (result > 0) {
                    // Thành công -> Về trang login
                    response.sendRedirect("login.jsp?msg=reset_success");
                } else {
                    // Không tìm thấy email trong bảng taikhoan_khach
                    response.sendRedirect("quen-mat-khau.jsp?error=not_found");
                }
                
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("quen-mat-khau.jsp?error=system_error");
            } finally {
                try {
                    if (ps != null) ps.close();
                    if (conn != null) conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        } else {
            // Mật khẩu xác nhận không khớp
            response.sendRedirect("quen-mat-khau.jsp?error=mismatch");
        }
    }
}