package controller;

import com.google.gson.JsonObject;
import util.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

@WebServlet("/SendTinNhanServlet")
public class SendTinNhanServlet extends HttpServlet {
	 private static final long serialVersionUID = 1L;
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        JsonObject result = new JsonObject();

        if (session == null) {
            result.addProperty("status", "error");
            result.addProperty("message", "Chưa đăng nhập");
            out.print(result);
            return;
        }

        try {
            String noidung  = request.getParameter("noidung");
            String spIdStr  = request.getParameter("sanpham_id");
            String paramId  = request.getParameter("khachhang_id");

            if ((noidung == null || noidung.trim().isEmpty()) && (spIdStr == null || spIdStr.isEmpty())) {
                result.addProperty("status", "error");
                result.addProperty("message", "Nội dung hoặc sản phẩm không được trống");
                out.print(result);
                return;
            }

            Integer khachId  = null;
            String  nguoiGui = null;
            String  role     = (String)  session.getAttribute("role");
            Integer customerID = (Integer) session.getAttribute("customerID");

            if ("admin".equals(role) && paramId != null && !paramId.isEmpty()) {
                khachId = Integer.parseInt(paramId);
                nguoiGui = "shop";
            } else if (customerID != null) {
                khachId = customerID;
                nguoiGui = "khach";
            }

            if (khachId == null || nguoiGui == null) {
                result.addProperty("status", "error");
                result.addProperty("message", "Không xác định được người gửi");
                out.print(result);
                return;
            }

            String sql = "INSERT INTO tinnhan(khachhang_id, nguoi_gui, noidung, sanpham_id) VALUES(?, ?, ?, ?)";

            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

                ps.setInt(1, khachId);
                ps.setString(2, nguoiGui);
                ps.setString(3, noidung != null ? noidung.trim() : "");

                if (spIdStr != null && !spIdStr.isEmpty()) {
                    ps.setInt(4, Integer.parseInt(spIdStr));
                } else {
                    ps.setNull(4, Types.INTEGER);
                }

                ps.executeUpdate();
                ResultSet gk = ps.getGeneratedKeys();
                int newId = gk.next() ? gk.getInt(1) : 0;

                // Lấy thời gian định dạng để trả về giao diện
                String thoiGian = new java.text.SimpleDateFormat("HH:mm · dd/MM").format(new java.util.Date());

                result.addProperty("status", "success");
                result.addProperty("id", newId);
                result.addProperty("nguoi_gui", nguoiGui);
                result.addProperty("noidung", noidung);
                result.addProperty("thoigian", thoiGian);
                // Trả về spId để JS có thể xử lý hiển thị nếu cần
                result.addProperty("sanpham_id", spIdStr); 
            }

        } catch (Exception e) {
            e.printStackTrace();
            result.addProperty("status", "error");
            result.addProperty("message", "Lỗi server: " + e.getMessage());
        }
        out.print(result);
    }
}