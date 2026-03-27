package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/LogoutServletkhachhang") 
public class LogoutServletkhachhang extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 1. Lấy session hiện tại, không tạo mới nếu chưa có
        HttpSession session = request.getSession(false);
        
        if (session != null) {
            // 2. Hủy bỏ session (Xóa sạch ID khách hàng, giỏ hàng tạm...)
            session.invalidate();
        }
        
        // 3. Ngăn trình duyệt lưu cache trang cá nhân sau khi đã đăng xuất
        // Điều này giúp khi bấm nút "Back" trên trình duyệt, khách không xem lại được dữ liệu cũ
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
        response.setHeader("Pragma", "no-cache"); // HTTP 1.0
        response.setDateHeader("Expires", 0); // Proxies

        // 4. Đẩy về trang chủ kèm theo tham số thông báo (tùy chọn)
        response.sendRedirect("index.jsp?logout=success"); 
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}