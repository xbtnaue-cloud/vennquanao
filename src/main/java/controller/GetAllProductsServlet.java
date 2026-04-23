package controller;

import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import util.DBConnection;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;

@WebServlet("/GetAllProductsServlet")
public class GetAllProductsServlet extends HttpServlet {
	 private static final long serialVersionUID = 1L;
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        JsonArray arr = new JsonArray();
        // Lấy tất cả sản phẩm, có thể thêm LIMIT 50 để tránh load quá nặng
        String sql = "SELECT id, tensp, hinhanh, gia FROM sanpham ORDER BY created_at DESC LIMIT 50";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                JsonObject o = new JsonObject();
                o.addProperty("id", rs.getInt("id"));
                o.addProperty("tensp", rs.getString("tensp"));
                o.addProperty("hinhanh", rs.getString("hinhanh") != null ? rs.getString("hinhanh") : "");
                o.addProperty("gia", rs.getLong("gia"));
                arr.add(o);
            }
        } catch (Exception e) { e.printStackTrace(); }
        out.print(arr);
    }
}