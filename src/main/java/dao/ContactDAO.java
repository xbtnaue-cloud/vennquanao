package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import controller.Contact;
import util.DBConnection;

public class ContactDAO {

    public void insertContact(Contact c) {
        String sql = "INSERT INTO Contact (name, email, message) VALUES (?, ?, ?)";
        
        // Dùng try-with-resources để tự động đóng kết nối
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                PreparedStatement st = con.prepareStatement(sql);
                st.setString(1, c.getName());
                st.setString(2, c.getEmail());
                st.setString(3, c.getMessage());
                st.executeUpdate();
            }
        } catch (SQLException e) {
            System.out.println("Lỗi SQL tại ContactDAO: " + e.getMessage());
        }
    }
}