package controller;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import util.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

@WebServlet("/GetTinNhanServlet")
public class GetTinNhanServlet extends HttpServlet {
	  private static final long serialVersionUID = 1L;
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        Integer khachId = null;

        if (session != null) {
            String role = (String) session.getAttribute("role");

            // ✅ ADMIN: ưu tiên check role trước, lấy id từ param URL
            if ("admin".equals(role)) {
                String paramId = request.getParameter("khachhang_id");
                if (paramId != null && !paramId.isEmpty()) {
                    try {
                        khachId = Integer.parseInt(paramId);
                    } catch (Exception ignored) {}
                }
            }

            // ✅ KHÁCH HÀNG: lấy từ session
            if (khachId == null) {
                Object cidObj = session.getAttribute("customerID");
                if (cidObj != null) {
                    khachId = (Integer) cidObj;
                }
            }
        }

        if (khachId == null) {
            out.print("[]");
            return;
        }

        String sql = "SELECT t.id, t.nguoi_gui, t.noidung, t.is_read, " +
                     "t.created_at, " +
                     "s.id AS sp_id, s.tensp, s.hinhanh, s.gia, " +
                     "d.id AS don_id, d.trangthai AS don_trangthai, d.tongtien " +
                     "FROM tinnhan t " +
                     "LEFT JOIN sanpham s ON t.sanpham_id = s.id " +
                     "LEFT JOIN donhang d ON t.donhang_id = d.id " +
                     "WHERE t.khachhang_id = ? " +
                     "ORDER BY t.created_at ASC " +
                     "LIMIT 100";

        JsonArray result = new JsonArray();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, khachId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                JsonObject msg = new JsonObject();
                msg.addProperty("id",        rs.getInt("id"));
                msg.addProperty("nguoi_gui", rs.getString("nguoi_gui"));
                msg.addProperty("noidung",   rs.getString("noidung") != null ? rs.getString("noidung") : "");
                msg.addProperty("is_read",   rs.getInt("is_read"));

                // Thời gian
                Timestamp ts = rs.getTimestamp("created_at");
                String time = "";
                if (ts != null) {
                    time = new java.text.SimpleDateFormat("HH:mm · dd/MM").format(ts);
                }
                msg.addProperty("thoigian", time);

                // Sản phẩm đính kèm
                int spId = rs.getInt("sp_id");
                if (!rs.wasNull()) {
                    JsonObject sp = new JsonObject();
                    sp.addProperty("id",      spId);
                    sp.addProperty("tensp",   rs.getString("tensp"));
                    sp.addProperty("hinhanh", rs.getString("hinhanh") != null ? rs.getString("hinhanh") : "");
                    sp.addProperty("gia",     rs.getLong("gia"));
                    msg.add("sanpham", sp);
                }

                // Đơn hàng đính kèm
                int donId = rs.getInt("don_id");
                if (!rs.wasNull()) {
                    JsonObject don = new JsonObject();
                    don.addProperty("id",        donId);
                    don.addProperty("trangthai", rs.getString("don_trangthai"));
                    don.addProperty("tongtien",  rs.getLong("tongtien"));
                    msg.add("donhang", don);
                }

                result.add(msg);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        out.print(new Gson().toJson(result));
    }
}