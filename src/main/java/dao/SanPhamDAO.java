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

}