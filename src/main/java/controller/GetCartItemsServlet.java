package controller;

import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import util.DBConnection;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;

@WebServlet("/GetCartItemsServlet")
public class GetCartItemsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        HttpSession session = request.getSession(false);

        if (session == null) { out.print("[]"); return; }
        Integer customerId = (Integer) session.getAttribute("customerID");
        if (customerId == null) { out.print("[]"); return; }

        JsonArray arr = new JsonArray();
        String sql = "SELECT sp.id, sp.tensp, sp.hinhanh, sp.gia " +
                     "FROM giohang g JOIN sanpham sp ON g.sanpham_id = sp.id " +
                     "WHERE g.khachhang_id = ? LIMIT 20";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                JsonObject o = new JsonObject();
                o.addProperty("id",      rs.getInt("id"));
                o.addProperty("tensp",   rs.getString("tensp"));
                o.addProperty("hinhanh", rs.getString("hinhanh") != null ? rs.getString("hinhanh") : "");
                o.addProperty("gia",     rs.getLong("gia"));
                arr.add(o);
            }
        } catch (Exception e) { e.printStackTrace(); }

        out.print(arr);
    }
}