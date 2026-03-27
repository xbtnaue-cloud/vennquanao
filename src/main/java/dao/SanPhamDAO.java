package dao;

import util.DBConnection;
import model.SanPham;

import java.sql.*;
import java.util.*;

public class SanPhamDAO {

    public List<SanPham> getAll(){
    	

        List<SanPham> list = new ArrayList<>();

        try{

            Connection conn = DBConnection.getConnection();

            String sql = "SELECT * FROM sanpham";

            PreparedStatement ps = conn.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                SanPham sp = new SanPham();

                sp.setId(rs.getInt("id"));
                sp.setTen(rs.getString("ten"));
                sp.setGia(rs.getDouble("gia"));
                sp.setHinhanh(rs.getString("hinhanh"));

                list.add(sp);

            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
 // Hàm dành riêng cho Bot: Tìm sản phẩm theo từ khóa gần đúng
 // Trong class SanPhamDAO
    public SanPham findProductByBot(String keyword) {
        String sql = "SELECT * FROM sanpham WHERE LOWER(tensp) LIKE ? OR LOWER(mota) LIKE ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            String key = "%" + keyword.toLowerCase() + "%";
            ps.setString(1, key);
            ps.setString(2, key);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    SanPham sp = new SanPham();
                    sp.setId(rs.getInt("id"));
                    sp.setTen(rs.getString("tensp"));
                    sp.setGia(rs.getDouble("gia"));
                    sp.setHinhanh(rs.getString("hinhanh"));
                    return sp;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}