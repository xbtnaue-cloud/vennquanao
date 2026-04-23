package model;

import java.util.Date;

/**
 * Model đại diện cho một Đánh giá sản phẩm
 * Phải khớp với các cột trong bảng Reviews của Database
 */
public class Review {
    private int id;
    private String userName;
    private String userAvatar;
    private int stars;
    private String productName;
    private String size;
    private String color;
    private String content;
    private String image;
    private String shopReply;
    private Date dateCreated;

    // 1. Constructor không đối số (Default Constructor)
    public Review() {
    }

    // 2. Constructor đầy đủ đối số (Dùng trong ReviewDAO để bốc dữ liệu nhanh)
    public Review(int id, String userName, String userAvatar, int stars, String productName, 
                  String size, String color, String content, String image, 
                  String shopReply, Date dateCreated) {
        this.id = id;
        this.userName = userName;
        this.userAvatar = userAvatar;
        this.stars = stars;
        this.productName = productName;
        this.size = size;
        this.color = color;
        this.content = content;
        this.image = image;
        this.shopReply = shopReply;
        this.dateCreated = dateCreated;
    }

    // 3. Getter và Setter (Để JSP có thể truy cập bằng EL: ${r.userName})
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getUserAvatar() { return userAvatar; }
    public void setUserAvatar(String userAvatar) { this.userAvatar = userAvatar; }

    public int getStars() { return stars; }
    public void setStars(int stars) { this.stars = stars; }

    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }

    public String getSize() { return size; }
    public void setSize(String size) { this.size = size; }

    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public String getImage() { return image; }
    public void setImage(String image) { this.image = image; }

    public String getShopReply() { return shopReply; }
    public void setShopReply(String shopReply) { this.shopReply = shopReply; }

    public Date getDateCreated() { return dateCreated; }
    public void setDateCreated(Date dateCreated) { this.dateCreated = dateCreated; }

    // 4. ToString (Dùng để debug/in thử ra Console xem dữ liệu đã lên chưa)
    @Override
    public String toString() {
        return "Review{" + "id=" + id + ", userName=" + userName + ", stars=" + stars + '}';
    }
}