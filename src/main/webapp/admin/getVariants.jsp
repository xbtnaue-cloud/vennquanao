<%@ page contentType="application/json;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,util.DBConnection"%>
<%
response.setHeader("Cache-Control", "no-cache");

int spId = 0;
try { spId = Integer.parseInt(request.getParameter("spid")); }
catch (Exception e) { out.print("{}"); return; }

Connection conn = DBConnection.getConnection();

PreparedStatement ps = conn.prepareStatement(
    "SELECT ct.mau_id, ct.size_id, ct.soluong, ct.gia, ct.giamgia, ct.hinhanh_bien_the, m.ten_mau " +
    "FROM sanpham_chitiet ct " +
    "JOIN mau m ON ct.mau_id = m.id " +
    "WHERE ct.sanpham_id = ? " +
    "ORDER BY ct.mau_id, ct.size_id"
);
ps.setInt(1, spId);
ResultSet rs = ps.executeQuery();

java.util.Map<Integer, String> tenMauMap = new java.util.LinkedHashMap<>();
java.util.Map<Integer, String> imgMap    = new java.util.LinkedHashMap<>();
java.util.Map<Integer, Long>   giaMap    = new java.util.LinkedHashMap<>();
java.util.Map<Integer, Integer> giamGiaMap = new java.util.LinkedHashMap<>(); // ✅ Thêm map này
java.util.Map<Integer, java.util.Map<Integer,Integer>> sizesPerMau = new java.util.LinkedHashMap<>();

while (rs.next()) {
    int mauId = rs.getInt("mau_id");
    
    if (!sizesPerMau.containsKey(mauId)) {
        tenMauMap.put(mauId, rs.getString("ten_mau"));
        imgMap.put(mauId, rs.getString("hinhanh_bien_the"));
        giaMap.put(mauId, rs.getLong("gia"));
        // ✅ QUAN TRỌNG: Lưu giamgia vào Map ngay tại đây
        giamGiaMap.put(mauId, rs.getInt("giamgia")); 
        sizesPerMau.put(mauId, new java.util.LinkedHashMap<>());
    }
    
    // Lưu số lượng cho từng size
    sizesPerMau.get(mauId).put(rs.getInt("size_id"), rs.getInt("soluong"));
}

//Build JSON
StringBuilder sb = new StringBuilder("{");
boolean firstMau = true;

for (Integer mauId : sizesPerMau.keySet()) {
 if (!firstMau) sb.append(",");
 firstMau = false;

 sb.append("\"").append(mauId).append("\":{");
 sb.append("\"ten_mau\":\"").append(tenMauMap.get(mauId)).append("\",");
 sb.append("\"gia\":").append(giaMap.get(mauId)).append(",");
 // ✅ LẤY TỪ MAP RA, KHÔNG LẤY TỪ rs.getInt NỮA
 sb.append("\"giamgia\":").append(giamGiaMap.get(mauId)).append(","); 
 sb.append("\"hinhanh_bien_the\":\"").append(imgMap.get(mauId)).append("\",");
 sb.append("\"sizes\":{");

    boolean firstSize = true;
    for (java.util.Map.Entry<Integer,Integer> e : sizesPerMau.get(mauId).entrySet()) {
        if (!firstSize) sb.append(",");
        firstSize = false;
        sb.append("\"").append(e.getKey()).append("\":").append(e.getValue());
    }

    sb.append("}}");
}
sb.append("}");

out.print(sb.toString());
%>