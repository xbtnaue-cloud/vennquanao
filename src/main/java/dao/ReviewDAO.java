package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import util.DBConnection; 
import model.Review;

public class ReviewDAO {

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    /**
     * 1. Lấy 3 đánh giá mới nhất hiện trang chủ (index.jsp)
     */
    public List<Review> getTop3Reviews() {
        List<Review> list = new ArrayList<>();
        // Lấy 3 cái mới nhất, có thể lọc stars >= 4 để hiện toàn khen cho uy tín
        String query = "SELECT * FROM Reviews ORDER BY id DESC LIMIT 3";
        try {
            conn = new DBConnection().getConnection(); 
            ps = conn.prepareStatement(query);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapReview(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return list;
    }

    /**
     * 2. Lấy TOÀN BỘ đánh giá (all-reviews.jsp)
     */
    public List<Review> getAllReviews() {
        List<Review> list = new ArrayList<>();
        String query = "SELECT * FROM Reviews ORDER BY id DESC";
        try {
            conn = new DBConnection().getConnection();
            ps = conn.prepareStatement(query);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapReview(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return list;
    }

    /**
     * 3. Lọc đánh giá theo số sao
     */
    public List<Review> getReviewsByStars(int stars) {
        List<Review> list = new ArrayList<>();
        String query = "SELECT * FROM Reviews WHERE stars = ? ORDER BY id DESC";
        try {
            conn = new DBConnection().getConnection();
            ps = conn.prepareStatement(query);
            ps.setInt(1, stars);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapReview(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return list;
    }

    /**
     * 4. Đếm số lượng đánh giá theo số sao (Dùng cho bộ lọc Shopee Style)
     */
    public int countReviewsByStars(int stars) {
        int count = 0;
        String query = "SELECT COUNT(*) FROM Reviews WHERE stars = ?";
        try {
            conn = new DBConnection().getConnection();
            ps = conn.prepareStatement(query);
            ps.setInt(1, stars);
            rs = ps.executeQuery();
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return count;
    }

    /**
     * 5. HÀM QUAN TRỌNG NHẤT: Lưu đánh giá mới
     * Phải lưu đủ các cột để trang index và all-reviews hiện thông tin chính xác
     */
    public void insertReview(String userName, String userAvatar, int stars, String productName, 
                             String size, String color, String content, String image, int orderId) {
        String query = "INSERT INTO Reviews (userName, userAvatar, stars, productName, size, color, content, image, orderId) "
                     + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            conn = new DBConnection().getConnection();
            ps = conn.prepareStatement(query);
            ps.setString(1, userName);
            ps.setString(2, (userAvatar == null || userAvatar.isEmpty()) ? "default-user.jpg" : userAvatar);
            ps.setInt(3, stars);
            ps.setString(4, productName);
            ps.setString(5, size);
            ps.setString(6, color);
            ps.setString(7, content);
            ps.setString(8, image);
            ps.setInt(9, orderId);
            ps.executeUpdate();
        } catch (Exception e) {
            System.err.println("Lỗi insertReview: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeConnections();
        }
    }

    /**
     * Map ResultSet sang Object Review
     */
    private Review mapReview(ResultSet rs) throws java.sql.SQLException {
        return new Review(
            rs.getInt("id"),
            rs.getString("userName"),
            rs.getString("userAvatar"),
            rs.getInt("stars"),
            rs.getString("productName"),
            rs.getString("size"),
            rs.getString("color"),
            rs.getString("content"),
            rs.getString("image"),
            rs.getString("shopReply"),
            rs.getTimestamp("dateCreated")
        );
    }

    private void closeConnections() {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (conn != null) conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    public void updateShopReply(int reviewId, String shopReply) {
        String query = "UPDATE Reviews SET shopReply = ? WHERE id = ?";
        try {
            conn = new DBConnection().getConnection();
            ps = conn.prepareStatement(query);
            ps.setString(1, shopReply);
            ps.setInt(2, reviewId);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
    }
}