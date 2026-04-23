package controller;
import util.DBConnection;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/AdminLoginServlet")
public class AdminLoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        try {
            Connection conn = DBConnection.getConnection();

            String sql = "SELECT * FROM taikhoan WHERE username=? AND password=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                String trangthai = rs.getString("trangthai");

                // DEBUG: xem giá trị thực tế trong DB
                System.out.println("DEBUG trangthai = [" + trangthai + "]");

                if (!"hoatdong".equals(trangthai)) {
                    response.sendRedirect(request.getContextPath() + "/admin/loginAdmin.jsp?error=locked");
                    return;
                }

                HttpSession session = request.getSession();
                session.setAttribute("username", username);
                session.setAttribute("role", rs.getString("role"));
                response.sendRedirect(request.getContextPath() + "/admin/dashboard.jsp");

            } else {
                response.sendRedirect(request.getContextPath() + "/admin/loginAdmin.jsp?error=wrong");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/loginAdmin.jsp?error=server");
        }
    }
}