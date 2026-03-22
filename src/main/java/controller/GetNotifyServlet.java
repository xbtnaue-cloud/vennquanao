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
        
        // 1. Thiết lập tiếng Việt và kiểu dữ liệu JSON
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        HttpSession session = request.getSession();
        
        // 2. Lấy ID khách hàng từ Session
        Integer customerId = (Integer) session.getAttribute("customerID");

        if (customerId == null) {
            out.print("[]");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            // 3. CÂU SQL TỐI ƯU: 
            // - Lấy 20 thông báo gần nhất (cả cũ và mới)
            // - Định dạng ngày giờ đẹp mắt theo kiểu Việt Nam
            String sql = "SELECT noidung, DATE_FORMAT(created_at, '%H:%i %d/%m') as ngay, is_read " +
                         "FROM thongbao WHERE khachhang_id = ? ORDER BY id DESC LIMIT 20";
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();

            // 4. Tự xây dựng chuỗi JSON (nhẹ và nhanh)
            StringBuilder json = new StringBuilder("[");
            boolean first = true;
            
            while (rs.next()) {
                if (!first) json.append(",");
                
                // Xử lý chuỗi nội dung để không bị lỗi JSON khi có dấu ngoặc kép hoặc xuống dòng
                String cleanContent = rs.getString("noidung")
                        .replace("\\", "\\\\")
                        .replace("\"", "\\\"")
                        .replace("\n", " ")
                        .replace("\r", "");
                
                json.append("{");
                json.append("\"noidung\":\"").append(cleanContent).append("\",");
                json.append("\"ngay\":\"").append(rs.getString("ngay")).append("\",");
                json.append("\"isRead\":").append(rs.getInt("is_read")); // Trả về 0 hoặc 1 để JS xử lý độ mờ
                json.append("}");
                
                first = false;
            }
            json.append("]");
            
            // 5. Xuất dữ liệu ra cho trình duyệt
            out.print(json.toString());
            
        } catch (Exception e) {
            e.printStackTrace();
            // Nếu lỗi CSDL thì trả về mảng rỗng để không làm treo giao diện
            out.print("[]");
        }
    }
}