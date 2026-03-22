package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import util.DBConnection;

@WebServlet("/AddPromoServlet")
public class AddPromoServlet extends HttpServlet {
	 private static final long serialVersionUID = 1L;
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        
        String idStr = request.getParameter("id"); 
        String code = request.getParameter("ma_code");
        String phanTramStr = request.getParameter("phan_tram");
        String expiry = request.getParameter("ngay_het_han"); 

        if (code != null && phanTramStr != null && expiry != null) {
            try (Connection conn = DBConnection.getConnection()) {
                String formattedExpiry = expiry.replace("T", " ");
                if (formattedExpiry.length() == 16) formattedExpiry += ":00";
                
                double phanTram = Double.parseDouble(phanTramStr);
                boolean isUpdate = (idStr != null && !idStr.trim().isEmpty());
                String sql;

                if (isUpdate) {
                    sql = "UPDATE magiamgia SET ma_code = ?, phan_tram_giam = ?, ngay_het_han = ? WHERE id = ?";
                } else {
                    sql = "INSERT INTO magiamgia (ma_code, phan_tram_giam, ngay_het_han, trang_thai) VALUES (?, ?, ?, 1)";
                }
                
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setString(1, code.trim().toUpperCase());
                ps.setDouble(2, phanTram);
                ps.setString(3, formattedExpiry);
                
                if (isUpdate) ps.setInt(4, Integer.parseInt(idStr));
                
                ps.executeUpdate();
                // Sau khi lưu xong, quay về trang JSP
                response.sendRedirect("admin/admin_promos.jsp?success=1");
                
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("admin/admin_promos.jsp?error=db");
            }
        }
    }
}