package controller;

import util.DBConnection;
import java.io.IOException;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;

public class LoginServlet extends HttpServlet {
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

            if(rs.next()){

                HttpSession session = request.getSession();

                session.setAttribute("username", username);

                String role = rs.getString("role");

                session.setAttribute("role", role);

                response.sendRedirect("admin/dashboard.jsp");

            }else{

                response.sendRedirect("login.jsp?error=1");

            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

}