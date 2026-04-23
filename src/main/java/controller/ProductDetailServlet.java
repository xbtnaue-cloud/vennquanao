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
        if (idStr == null || idStr.isEmpty()) {
            response.setStatus(400);
            out.print("{\"error\": \"ID không hợp lệ\"}");
            return;
        }

        int productId = Integer.parseInt(idStr);
        Map<String, Object> data = new HashMap<>();

        try (Connection conn = DBConnection.getConnection()) {

            // 1. Thông tin cơ bản sản phẩm
            String sqlSp = "SELECT * FROM sanpham WHERE id = ?";
            try (PreparedStatement psSp = conn.prepareStatement(sqlSp)) {
                psSp.setInt(1, productId);
                try (ResultSet rsSp = psSp.executeQuery()) {
                    if (rsSp.next()) {
                        data.put("id",      rsSp.getInt("id"));
                        data.put("tensp",   rsSp.getString("tensp"));
                        data.put("gia",     rsSp.getDouble("gia"));
                        data.put("mota",    rsSp.getString("mota"));
                        data.put("hinhanh", rsSp.getString("hinhanh"));
                    } else {
                        out.print("{}");
                        return;
                    }
                }
            }

            // 2. ★ Danh sách MÀU kèm ẢNH BIẾN THỂ và GIÁ RIÊNG theo màu
            //    Lấy hinhanh_bien_the và gia của dòng đầu tiên ứng với mỗi màu
            List<Map<String, Object>> listMau = new ArrayList<>();
            String sqlMau =
            	    "SELECT m.id, m.ten_mau, " +
            	    "       MIN(spct.hinhanh_bien_the) AS hinhanh, " +
            	    "       MIN(spct.gia)              AS gia, " +
            	    "       MAX(spct.giamgia)          AS giamgia " + // ✅ Lấy thêm cột giamgia
            	    "FROM sanpham_chitiet spct " +
            	    "JOIN mau m ON spct.mau_id = m.id " +
            	    "WHERE spct.sanpham_id = ? " +
            	    "GROUP BY m.id, m.ten_mau";
            try (PreparedStatement psM = conn.prepareStatement(sqlMau)) {
                psM.setInt(1, productId);
                try (ResultSet rsM = psM.executeQuery()) {
                    while (rsM.next()) {
                        Map<String, Object> m = new HashMap<>();
                        m.put("id",      rsM.getInt("id"));
                        m.put("ten",     rsM.getString("ten_mau"));
                        m.put("hinhanh", rsM.getString("hinhanh"));   // ★ ảnh theo màu
                        m.put("gia",     rsM.getLong("gia"));          // ★ giá theo màu
                        m.put("giamgia", rsM.getInt("giamgia")); // ✅ Đưa vào Map để trả về JSON
                        listMau.add(m);
                    }
                }
            }
            data.put("listMau", listMau);

            // 3. Danh sách SIZE duy nhất
            List<Map<String, Object>> listSize = new ArrayList<>();
            String sqlSize =
                "SELECT DISTINCT s.id, s.ten_size " +
                "FROM sanpham_chitiet spct " +
                "JOIN size s ON spct.size_id = s.id " +
                "WHERE spct.sanpham_id = ?";
            try (PreparedStatement psS = conn.prepareStatement(sqlSize)) {
                psS.setInt(1, productId);
                try (ResultSet rsS = psS.executeQuery()) {
                    while (rsS.next()) {
                        Map<String, Object> s = new HashMap<>();
                        s.put("id",  rsS.getInt("id"));
                        s.put("ten", rsS.getString("ten_size"));
                        listSize.add(s);
                    }
                }
            }
            data.put("listSize", listSize);

            // 4. Chi tiết tồn kho từng cặp Màu – Size (dùng cho JS lọc size + kiểm tra hàng)
            List<Map<String, Object>> variants = new ArrayList<>();
            String sqlVariants =
                "SELECT mau_id, size_id, soluong, gia, hinhanh_bien_the " +
                "FROM sanpham_chitiet WHERE sanpham_id = ?";
            try (PreparedStatement psV = conn.prepareStatement(sqlVariants)) {
                psV.setInt(1, productId);
                try (ResultSet rsV = psV.executeQuery()) {
                    while (rsV.next()) {
                        Map<String, Object> v = new HashMap<>();
                        v.put("mauId",   rsV.getInt("mau_id"));
                        v.put("sizeId",  rsV.getInt("size_id"));
                        v.put("soluong", rsV.getInt("soluong"));
                        v.put("gia",     rsV.getLong("gia"));
                        v.put("anh",     rsV.getString("hinhanh_bien_the"));
                        variants.add(v);
                    }
                }
            }
            data.put("variants", variants);

            out.print(new Gson().toJson(data));

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(500);
            out.print("{\"error\": \"Lỗi Server: " + e.getMessage() + "\"}");
        }
    }
}