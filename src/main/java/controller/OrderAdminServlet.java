package controller;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.google.gson.Gson;
import util.DBConnection;

@WebServlet("/OrderAdminServlet")
public class OrderAdminServlet extends HttpServlet {
	   private static final long serialVersionUID = 1L;
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        List<Map<String, Object>> listOrders = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection()) {
            // Câu lệnh JOIN để lấy tên khách hàng thay vì chỉ lấy ID
            String sql = "SELECT d.*, k.ten AS ten_khach FROM donhang d " +
                         "JOIN khachhang k ON d.khachhang_id = k.id " +
                         "ORDER BY d.ngaydat DESC";
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> order = new HashMap<>();
                order.put("id", rs.getInt("id"));
                order.put("khachhang", rs.getString("ten_khach"));
                order.put("tongtien", rs.getDouble("tongtien"));
                order.put("trangthai", rs.getString("trangthai"));
                order.put("ngaydat", rs.getTimestamp("ngaydat").toString());
                listOrders.add(order);
            }
            
            response.getWriter().write(new Gson().toJson(listOrders));
            
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(500);
        }
    }
}