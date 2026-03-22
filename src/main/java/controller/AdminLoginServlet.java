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

        try{

            Connection conn = DBConnection.getConnection();

            String sql = "SELECT * FROM taikhoan WHERE username=? AND password=?";
            PreparedStatement ps = conn.prepareStatement(sql);

            ps.setString(1, username);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){

                HttpSession session = request.getSession();

                String role = rs.getString("role");

                session.setAttribute("username", username);
                session.setAttribute("role", role);

                response.sendRedirect("admin/dashboard.jsp");

            }else{

                response.sendRedirect("admin/loginAdmin.jsp?error=1");

            }

        }catch(Exception e){
            e.printStackTrace();
        }
    }
}