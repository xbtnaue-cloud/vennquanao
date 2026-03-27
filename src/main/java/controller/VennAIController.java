package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

// Đường dẫn này phải khớp với cái bạn gọi trong fetch ở Bước 2
@WebServlet("/VennAIController")
public class VennAIController extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    // Khởi tạo đối tượng VennStaff (file bạn đã viết)
    VennStaff staff = new VennStaff();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 1. Lấy tin nhắn từ JavaScript gửi lên
        String userMsg = request.getParameter("message");
        
        // 2. Ép kiểu UTF-8 để không bị lỗi font tiếng Việt khi trả về
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        // 3. Gọi "nhân viên AI" xử lý để lấy chuỗi JSON
        String jsonResponse = staff.getResponseJSON(userMsg);

        // 4. Trả kết quả về lại cho trình duyệt
        response.getWriter().write(jsonResponse);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}