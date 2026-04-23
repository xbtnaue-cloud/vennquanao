package controller;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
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
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/AdminChatServlet")
public class AdminChatServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        // Kiểm tra quyền Admin từ session (tùy theo logic login của ní)
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("role") == null) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            out.print("{\"status\":\"error\",\"message\":\"Không có quyền truy cập\"}");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) action = "getList";

        try (Connection conn = DBConnection.getConnection()) {
            if ("getList".equals(action)) {
                // Lấy danh sách khách hàng có tin nhắn, kèm tin cuối và số tin chưa đọc
            	String sql = "SELECT id, username, " +
                        "(SELECT noidung FROM tinnhan WHERE khachhang_id = taikhoan_khach.id ORDER BY id DESC LIMIT 1) as lastMsg, " +
                        "(SELECT COUNT(*) FROM tinnhan WHERE khachhang_id = taikhoan_khach.id AND nguoi_gui = 'khach' AND is_read = 0) as unreadCount " +
                        "FROM taikhoan_khach " +
                        "WHERE id IN (SELECT DISTINCT khachhang_id FROM tinnhan) " +
                        "ORDER BY (SELECT MAX(created_at) FROM tinnhan WHERE khachhang_id = taikhoan_khach.id) DESC";

                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery();
                JsonArray jsonArray = new JsonArray();

                while (rs.next()) {
                    JsonObject obj = new JsonObject();
                    obj.addProperty("id", rs.getInt("id"));
                    obj.addProperty("name", rs.getString("username"));
                    obj.addProperty("lastMsg", rs.getString("lastMsg"));
                    obj.addProperty("unread", rs.getInt("unreadCount"));
                    jsonArray.add(obj);
                }
                out.print(new Gson().toJson(jsonArray));

            } else if ("markRead".equals(action)) {
                // Đánh dấu Admin đã đọc tin nhắn của khách này
                String khachId = request.getParameter("khachhang_id");
                if (khachId != null) {
                    String updateSql = "UPDATE tinnhan SET is_read = 1 WHERE khachhang_id = ? AND nguoi_gui = 'khach'";
                    PreparedStatement psUpdate = conn.prepareStatement(updateSql);
                    psUpdate.setInt(1, Integer.parseInt(khachId));
                    psUpdate.executeUpdate();
                    out.print("{\"status\":\"success\"}");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"status\":\"error\",\"message\":\"Lỗi database: " + e.getMessage() + "\"}");
        }
    }
}