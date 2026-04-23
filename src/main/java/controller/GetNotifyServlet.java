package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import util.DBConnection;

@WebServlet("/GetNotifyServlet")
public class GetNotifyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        HttpSession session = request.getSession();
        
        Integer customerId = (Integer) session.getAttribute("customerID");

        if (customerId == null) {
            out.print("[]");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // SQL TỐI ƯU: Join với bảng sanpham để lấy ảnh, tên và giá
            String sql = "SELECT t.noidung, DATE_FORMAT(t.created_at, '%H:%i %d/%m') as ngay, t.is_read, " +
                         "s.id as sp_id, s.tensp, s.hinhanh, s.gia " +
                         "FROM thongbao t " +
                         "LEFT JOIN sanpham s ON t.sanpham_id = s.id " + // Giả định bảng thongbao có cột sanpham_id
                         "WHERE t.khachhang_id = ? ORDER BY t.id DESC LIMIT 20";
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();

            StringBuilder json = new StringBuilder("[");
            boolean first = true;
            
            while (rs.next()) {
                if (!first) json.append(",");
                
                String cleanContent = rs.getString("noidung")
                        .replace("\\", "\\\\").replace("\"", "\\\"")
                        .replace("\n", " ").replace("\r", "");
                
                json.append("{");
                json.append("\"noidung\":\"").append(cleanContent).append("\",");
                json.append("\"ngay\":\"").append(rs.getString("ngay")).append("\",");
                json.append("\"isRead\":").append(rs.getInt("is_read")).append(",");
                
                // THÊM OBJECT SANPHAM VÀO JSON
                int spId = rs.getInt("sp_id");
                if (spId > 0) {
                    json.append("\"sanpham\": {");
                    json.append("\"id\":").append(spId).append(",");
                    json.append("\"tensp\":\"").append(rs.getString("tensp")).append("\",");
                    json.append("\"hinhanh\":\"").append(rs.getString("hinhanh")).append("\",");
                    json.append("\"gia\":").append(rs.getLong("gia"));
                    json.append("}");
                } else {
                    json.append("\"sanpham\": null");
                }
                
                json.append("}");
                first = false;
            }
            json.append("]");
            out.print(json.toString());
            
        } catch (Exception e) {
            e.printStackTrace();
            out.print("[]");
        }
    }
}