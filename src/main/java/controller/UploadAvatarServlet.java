package controller;

import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

import util.DBConnection; // Đảm bảo đường dẫn này khớp với project của ní

@WebServlet("/UploadAvatarServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
    maxFileSize = 1024 * 1024 * 10,       // 10MB
    maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class UploadAvatarServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 1. Kiểm tra session khách hàng
        Integer customerID = (Integer) request.getSession().getAttribute("customerID");
        if (customerID == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // 2. Thiết lập đường dẫn lưu file
        // Lưu vào thư mục 'images' để đồng bộ với các ảnh khác trong project của ní
        String uploadPath = getServletContext().getRealPath("") + File.separator + "images";
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdir();
        }

        try {
            // 3. Xử lý file tải lên
            Part part = request.getPart("avatar");
            if (part != null && part.getSize() > 0) {
                // Tạo tên file duy nhất để tránh trùng lặp
                String fileName = "avatar_" + customerID + "_" + System.currentTimeMillis() + ".jpg";
                String filePath = uploadPath + File.separator + fileName;
                
                // Ghi file xuống ổ đĩa
                part.write(filePath);

                // 4. Cập nhật tên file vào Database
                try (Connection conn = DBConnection.getConnection()) {
                    // Bảng taikhoan_khach của ní
                    String sql = "UPDATE taikhoan_khach SET avatar = ? WHERE id = ?";
                    PreparedStatement ps = conn.prepareStatement(sql);
                    ps.setString(1, fileName);
                    ps.setInt(2, customerID);
                    
                    int result = ps.executeUpdate();
                    
                    if (result > 0) {
                        // Cập nhật session để Header và Profile hiển thị ảnh mới ngay lập tức
                        request.getSession().setAttribute("customerAvatar", fileName);
                        response.sendRedirect("profile.jsp?msg=avatar_success");
                    } else {
                        response.sendRedirect("profile.jsp?error=db_fail");
                    }
                }
            } else {
                response.sendRedirect("profile.jsp?error=no_file");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("profile.jsp?error=system");
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendRedirect("profile.jsp");
    }
}