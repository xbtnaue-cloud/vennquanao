package controller;

import dao.ContactDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "ContactServlet", urlPatterns = {"/contact"})
public class ContactServlet extends HttpServlet {
	  private static final long serialVersionUID = 1L;
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Hỗ trợ tiếng Việt cho dữ liệu nhập vào
        request.setCharacterEncoding("UTF-8");
        
        // Lấy dữ liệu từ thuộc tính 'name' trong form JSP
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String message = request.getParameter("message");

        // Gọi DAO để lưu vào CSDL
        Contact c = new Contact(name, email, message);
        ContactDAO dao = new ContactDAO();
        dao.insertContact(c);

        // Gửi thông báo thành công về lại trang liên hệ
        request.setAttribute("successMsg", "Gửi tin nhắn thành công!");
        request.getRequestDispatcher("lienhe.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("lienhe.jsp");
    }
}