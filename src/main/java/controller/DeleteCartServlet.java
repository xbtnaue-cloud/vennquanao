package controller;
//xoá giỏ hàng admin 
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import util.DBConnection;

@WebServlet("/DeleteCartServlet")
public class DeleteCartServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Tui viết gộp vào một hàm xử lý cho chắc ăn ní nhé
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/plain;charset=UTF-8");
        
        // Lấy ID từ tham số 'id' trên URL
        String idParam = request.getParameter("id");
        System.out.println("--- Đang yêu cầu xóa ID: " + idParam + " ---");

        if (idParam != null && !idParam.isEmpty()) {
            try (Connection conn = DBConnection.getConnection()) {
                // Lệnh SQL xóa trực tiếp trong bảng giohang
                String sql = "DELETE FROM giohang WHERE id = ?";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setInt(1, Integer.parseInt(idParam));
                
                int rowsAffected = ps.executeUpdate();
                if (rowsAffected > 0) {
                    System.out.println("✅ Đã xóa thành công ID " + idParam + " trong DB!");
                    response.getWriter().print("success");
                } else {
                    System.out.println("❌ Không tìm thấy ID " + idParam + " để xóa.");
                    response.getWriter().print("not_found");
                }
            } catch (Exception e) {
                e.printStackTrace();
                response.getWriter().print("error: " + e.getMessage());
            }
        } else {
            response.getWriter().print("invalid_id");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}