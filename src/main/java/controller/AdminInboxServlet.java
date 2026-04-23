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
import java.sql.*;

@WebServlet("/AdminInboxServlet")
public class AdminInboxServlet extends HttpServlet {
	 private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        JsonArray result = new JsonArray();

        // Chỉ admin/staff mới được gọi servlet này
        if (session == null || session.getAttribute("role") == null) {
            out.print("[]");
            return;
        }

        // SQL: lấy danh sách từng khách đang có tin nhắn,
        //      kèm tin nhắn cuối + số tin khách gửi chưa đọc
        String sql = "SELECT " +
                     "    k.id AS khach_id, " +
                     "    k.username, " +
                     "    ( " +
                     "        SELECT noidung FROM tinnhan " +
                     "        WHERE khachhang_id = k.id " +
                     "        ORDER BY created_at DESC LIMIT 1 " +
                     "    ) AS tin_cuoi, " +
                     "    ( " +
                     "        SELECT nguoi_gui FROM tinnhan " +
                     "        WHERE khachhang_id = k.id " +
                     "        ORDER BY created_at DESC LIMIT 1 " +
                     "    ) AS nguoi_gui_cuoi, " +
                     "    ( " +
                     "        SELECT created_at FROM tinnhan " +
                     "        WHERE khachhang_id = k.id " +
                     "        ORDER BY created_at DESC LIMIT 1 " +
                     "    ) AS thoi_gian_cuoi, " +
                     "    ( " +
                     "        SELECT COUNT(*) FROM tinnhan " +
                     "        WHERE khachhang_id = k.id " +
                     "          AND nguoi_gui = 'khach' " +
                     "          AND is_read = 0 " +
                     "    ) AS chua_doc " +
                     "FROM taikhoan_khach k " +
                     "WHERE EXISTS ( " +
                     "    SELECT 1 FROM tinnhan WHERE khachhang_id = k.id " +
                     ") " +
                     "ORDER BY thoi_gian_cuoi DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                JsonObject item = new JsonObject();
                item.addProperty("khach_id",  rs.getInt("khach_id"));
                item.addProperty("username",  rs.getString("username"));

                String tinCuoi = rs.getString("tin_cuoi");
                String nguoiGui = rs.getString("nguoi_gui_cuoi");

                // Thêm prefix "Bạn: " nếu shop là người nhắn cuối
                if ("shop".equals(nguoiGui) && tinCuoi != null) {
                    tinCuoi = "Bạn: " + tinCuoi;
                }
                item.addProperty("tin_cuoi",  tinCuoi != null ? tinCuoi : "");

                // Format thời gian tin nhắn cuối
                Timestamp ts = rs.getTimestamp("thoi_gian_cuoi");
                String thoiGian = "";
                if (ts != null) {
                    long diff = System.currentTimeMillis() - ts.getTime();
                    if (diff < 60_000) {
                        thoiGian = "Vừa xong";
                    } else if (diff < 3_600_000) {
                        thoiGian = (diff / 60_000) + " phút trước";
                    } else if (diff < 86_400_000) {
                        thoiGian = (diff / 3_600_000) + " giờ trước";
                    } else {
                        thoiGian = new java.text.SimpleDateFormat("dd/MM").format(ts);
                    }
                }
                item.addProperty("thoigian", thoiGian);

                int chuaDoc = rs.getInt("chua_doc");
                item.addProperty("chua_doc", chuaDoc);

                result.add(item);
            }

            // Đánh dấu đã đọc tất cả tin từ khách khi admin mở inbox
            // (chỉ mark nếu admin truyền param mark_read=1 + khachhang_id)
            String markId  = request.getParameter("mark_read");
            String khachId = request.getParameter("khachhang_id");
            if ("1".equals(markId) && khachId != null && !khachId.isEmpty()) {
                String markSql = "UPDATE tinnhan SET is_read = 1 " +
                                 "WHERE khachhang_id = ? AND nguoi_gui = 'khach' AND is_read = 0";
                try (PreparedStatement psM = conn.prepareStatement(markSql)) {
                    psM.setInt(1, Integer.parseInt(khachId));
                    psM.executeUpdate();
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        out.print(new Gson().toJson(result));
    }
}
