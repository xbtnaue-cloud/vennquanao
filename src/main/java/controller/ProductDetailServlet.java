package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.google.gson.Gson;
import util.DBConnection;

@WebServlet("/ProductDetailServlet")
public class ProductDetailServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) return;
        int productId = Integer.parseInt(idStr);

        Map<String, Object> data = new HashMap<>();

        try (Connection conn = DBConnection.getConnection()) {
            // 1. Lấy thông tin cơ bản: Tên, Giá, Ảnh, Mô tả
            String sqlSp = "SELECT * FROM sanpham WHERE id = ?";
            PreparedStatement psSp = conn.prepareStatement(sqlSp);
            psSp.setInt(1, productId);
            ResultSet rsSp = psSp.executeQuery();

            if (rsSp.next()) {
                data.put("id", rsSp.getInt("id"));
                data.put("tensp", rsSp.getString("tensp"));
                data.put("gia", rsSp.getDouble("gia"));
                data.put("mota", rsSp.getString("mota"));
                data.put("hinhanh", rsSp.getString("hinhanh"));
            } else {
                out.print("{}");
                return;
            }

            // 2. Lấy danh sách MÀU: Lấy cả ID và Tên (Sửa ở đây)
            List<Map<String, Object>> listMau = new ArrayList<>();
            String sqlMau = "SELECT DISTINCT m.id, m.ten_mau FROM sanpham_chitiet spct " +
                            "JOIN mau m ON spct.mau_id = m.id " +
                            "WHERE spct.sanpham_id = ?";
            PreparedStatement psM = conn.prepareStatement(sqlMau);
            psM.setInt(1, productId);
            ResultSet rsM = psM.executeQuery();
            while(rsM.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("id", rsM.getInt("id"));        // Gửi ID về
                m.put("ten", rsM.getString("ten_mau")); // Gửi Tên về
                listMau.add(m);
            }
            data.put("listMau", listMau);

            // 3. Lấy danh sách SIZE: Lấy cả ID và Tên (Sửa ở đây)
            List<Map<String, Object>> listSize = new ArrayList<>();
            String sqlSize = "SELECT DISTINCT s.id, s.ten_size FROM sanpham_chitiet spct " +
                             "JOIN size s ON spct.size_id = s.id " +
                             "WHERE spct.sanpham_id = ?";
            PreparedStatement psS = conn.prepareStatement(sqlSize);
            psS.setInt(1, productId);
            ResultSet rsS = psS.executeQuery();
            while(rsS.next()) {
                Map<String, Object> s = new HashMap<>();
                s.put("id", rsS.getInt("id"));         // Gửi ID về
                s.put("ten", rsS.getString("ten_size")); // Gửi Tên về
                listSize.add(s);
            }
            data.put("listSize", listSize);

            // 4. Trả về JSON
            out.print(new Gson().toJson(data));

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(500);
        }
    }
}