package controller;

import com.google.gson.Gson;
import util.DBConnection;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/GetFlashSale")
public class GetFlashSaleServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");

        PrintWriter out = response.getWriter();
        List<Map<String, Object>> listSale = new ArrayList<>();

        // gia trong DB = giá GỐC
        // giamgia      = % giảm (VD: 10 nghĩa là -10%)
        // giaSale      = gia * (100 - giamgia) / 100  → tính trong Java
        String sql = 
        	    "SELECT " +
        	    "  sp.id AS sp_id, " +
        	    "  sp.tensp, " +
        	    "  MIN(spct.id) AS variant_id, " + 
        	    "  MIN(spct.gia) AS gia_goc, " +       // ✅ Thêm MIN hoặc MAX
        	    "  MAX(spct.giamgia) AS giamgia, " +   // ✅ Thêm MIN hoặc MAX
        	    "  MAX(spct.hinhanh_bien_the) AS hinhanh_bien_the " + // ✅ Thêm MIN hoặc MAX
        	    "FROM sanpham_chitiet spct " +
        	    "JOIN sanpham sp ON sp.id = spct.sanpham_id " +
        	    "WHERE spct.is_flash_sale = 1 " +
        	    "GROUP BY sp.id, sp.tensp"; // ✅ Thêm tensp vào group by cho chắc chắn

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> item = new HashMap<>();

                int    spId      = rs.getInt("sp_id");
                int    variantId = rs.getInt("variant_id");
                String ten       = rs.getString("tensp");
                double giaGoc    = rs.getDouble("gia_goc");   // giá gốc
                int    giamgia   = rs.getInt("giamgia");       // % giảm, VD: 10

                // ✅ Tính giá sau khi giảm
                double giaSale;
                if (giamgia > 0) {
                    giaSale = Math.round(giaGoc * (100.0 - giamgia) / 100.0);
                } else {
                    giaSale = giaGoc; // không giảm
                }

                // ✅ Xử lý ảnh null
                String img = rs.getString("hinhanh_bien_the");
                if (img == null || img.trim().isEmpty()) {
                    img = "default.png";
                }

                // ✅ Trả đúng tên rõ ràng để JS dùng dễ
                item.put("id",        spId);
                item.put("variantId", variantId);
                item.put("ten",       ten);
                item.put("giaGoc",    giaGoc);    // giá gốc → gạch ngang
                item.put("giaSale",   giaSale);   // giá sale → hiển thị to, màu xanh
                item.put("giamgia",   giamgia);   // % giảm  → badge đỏ
                item.put("anh",       "/Vennshop/images/" + img);

                listSale.add(item);
            }

            out.print(new Gson().toJson(listSale));

        } catch (Exception e) {
            e.printStackTrace();
            out.print("[]");
        } finally {
            out.close();
        }
    }
}