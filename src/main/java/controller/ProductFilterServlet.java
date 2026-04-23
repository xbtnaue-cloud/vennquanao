package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import util.DBConnection;

@WebServlet("/ProductFilterServlet")
public class ProductFilterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();
        
        // Nhận tham số từ AJAX
        String[] categories = request.getParameterValues("categories");
        String maxPriceStr = request.getParameter("maxPrice");
        String color = request.getParameter("color");
        String size = request.getParameter("size");
        String sortPrice = request.getParameter("sortPrice"); // Nhận tham số sắp xếp

        // 1. Khởi tạo câu lệnh SQL gốc
        StringBuilder sql = new StringBuilder(
            "SELECT DISTINCT sp.* FROM sanpham sp " +
            "LEFT JOIN sanpham_chitiet spct ON sp.id = spct.sanpham_id " +
            "LEFT JOIN mau m ON spct.mau_id = m.id " +
            "LEFT JOIN size s ON spct.size_id = s.id WHERE 1=1 "
        );

        List<Object> params = new ArrayList<>();

        // 2. Lọc theo Danh mục (Dùng LIKE để tránh lỗi lệch tên)
        if (categories != null && categories.length > 0) {
            sql.append(" AND sp.danhmuc_id IN (SELECT id FROM danhmuc WHERE ");
            for (int i = 0; i < categories.length; i++) {
                sql.append("tendanhmuc LIKE ?");
                if (i < categories.length - 1) sql.append(" OR ");
            }
            sql.append(")");
            
            for (String cat : categories) {
                params.add("%" + cat.trim() + "%");
            }
        }

        // 3. Lọc theo Giá tối đa
        if (maxPriceStr != null && !maxPriceStr.isEmpty()) {
            sql.append(" AND sp.gia <= ?");
            params.add(Double.parseDouble(maxPriceStr));
        }

        // 4. Lọc theo Màu
        if (color != null && !color.isEmpty()) {
            sql.append(" AND m.ten_mau = ?");
            params.add(color.trim());
        }

        // 5. Lọc theo Size
        if (size != null && !size.isEmpty()) {
            sql.append(" AND s.ten_size = ?");
            params.add(size.trim());
        }

        // 6. XỬ LÝ SẮP XẾP (Quan trọng: Đặt sau các điều kiện WHERE)
        if (sortPrice != null) {
            if (sortPrice.equals("lowToHigh")) {
                sql.append(" ORDER BY sp.gia ASC");
            } else if (sortPrice.equals("highToLow")) {
                sql.append(" ORDER BY sp.gia DESC");
            } else {
                sql.append(" ORDER BY sp.id DESC"); // Mặc định hàng mới lên đầu
            }
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            // Đổ tham số vào dấu ?
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            ResultSet rs = ps.executeQuery();
            boolean hasData = false;

            while (rs.next()) {
                hasData = true;
                int id = rs.getInt("id");
                String ten = rs.getString("tensp");
                double gia = rs.getDouble("gia");
                String hinh = rs.getString("hinhanh");
                // Không lấy mota nữa vì ní không muốn hiện ra ngoài

                // Render Card HTML - Đồng bộ giao diện VennShop 2026 (2 nút, không mô tả)
                out.println("<div class='product-card glass product-item'>"); // Thêm class glass và product-item cho đồng bộ
                out.println("  <img src='/Vennshop/images/" + hinh + "' alt='" + ten + "' onerror=\"this.src='/Vennshop/images/default.jpg'\">");
                out.println("  <div class='product-title'>" + ten + "</div>");
                out.println("  <div class='price'>" + String.format("%,.0f", gia) + "đ</div>"); // Class 'price' thay cho 'product-price'
                
                // Phần nút bấm: Chia 2 cột to bằng nhau
                out.println("  <div class='product-buttons' style='display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-top: 15px;'>");
                
                // Nút Thêm giỏ
                out.println("    <button class='btn-cart' onclick=\"openModal('cart', " + id + ")\">");
                out.println("      <i class='fa-solid fa-cart-plus'></i> <span>Thêm giỏ</span>");
                out.println("    </button>");
                
                // Nút Mua ngay
                out.println("    <button class='btn-buy' onclick=\"openModal('buy', " + id + ")\">");
                out.println("      <i class='fa-solid fa-bolt'></i> <span>Mua ngay</span>");
                out.println("    </button>");
                
                out.println("  </div>"); // Đóng product-buttons
                out.println("</div>"); // Đóng product-card
            }

            if (!hasData) {
                out.println("<div style='grid-column: 1/-1; text-align: center; padding: 50px; color: #00f0ff;'>");
                out.println("   <i class='fas fa-search' style='font-size: 40px; margin-bottom: 15px; opacity: 0.5;'></i>");
                out.println("   <p>Ní ơi, không tìm thấy sản phẩm nào phù hợp rồi!</p>");
                out.println("</div>");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(500);
            out.print("Lỗi hệ thống: " + e.getMessage());
        }
    }
}