package controller;

import dao.ReviewDAO;
import model.Review;

import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ReviewController")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,
    maxFileSize = 1024 * 1024 * 10,
    maxRequestSize = 1024 * 1024 * 50
)
public class ReviewController extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ReviewDAO reviewDAO;

    @Override
    public void init() throws ServletException {
        reviewDAO = new ReviewDAO();
    }

    // ================= GET =================
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        if (action == null) action = "default";

        try {
            switch (action) {
                case "viewAll":
                    showAllReviews(request, response); // Cho khách hàng
                    break;
                case "filter":
                    filterReviewsByStars(request, response); // Lọc cho khách hàng
                    break;
                case "adminView":
                    showAllReviewsForAdmin(request, response); // Cho quản trị viên
                    break;
                case "filterImage":
                    filterReviewsByImage(request, response);
                    break;
                default:
                    showTopReviews(request, response); // Trang chủ
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("error.jsp");
        }
    }

    // ================= POST =================
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("addReview".equals(action)) {
            handleAddReview(request, response);
        } else if ("replyReview".equals(action)) {
            handleReplyReview(request, response);
        } else {
            doGet(request, response);
        }
    }

    // ================= HIỂN THỊ (USER) =================
    private void showTopReviews(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Review> top3 = reviewDAO.getTop3Reviews();
        request.setAttribute("top3Reviews", top3);
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    private void showAllReviews(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Review> all = reviewDAO.getAllReviews();
        loadStarCounts(request);
        request.setAttribute("allReviews", all);
        request.getRequestDispatcher("all-reviews.jsp").forward(request, response);
    }

    private void filterReviewsByStars(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int stars = Integer.parseInt(request.getParameter("stars"));
        List<Review> filtered = reviewDAO.getReviewsByStars(stars);
        request.setAttribute("allReviews", filtered);
        loadStarCounts(request);
        request.getRequestDispatcher("all-reviews.jsp").forward(request, response);
    }

    // ================= QUẢN LÝ (ADMIN) =================
    private void showAllReviewsForAdmin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 1. Lấy dữ liệu
        List<Review> all = reviewDAO.getAllReviews(); 
        request.setAttribute("allReviews", all);
        
        // 2. Chốt hạ: Forward trực tiếp đến file lẻ trong thư mục admin
        // Phải là /admin/admin_reviews.jsp (nhớ có chữ 's' nếu ní đặt tên có 's')
        request.getRequestDispatcher("/admin/admin_reviews.jsp").forward(request, response);
    }

    private void handleReplyReview(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int reviewId = Integer.parseInt(request.getParameter("reviewId"));
            String shopReply = request.getParameter("shopReply");

            reviewDAO.updateShopReply(reviewId, shopReply);

            // Quay lại action adminView để cập nhật lại danh sách kèm lời phản hồi mới
            response.sendRedirect(request.getContextPath() + "/ReviewController?action=adminView");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("error.jsp");
        }
    }

    // ================= THÊM ĐÁNH GIÁ (USER) =================
    private void handleAddReview(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer customerID = (Integer) session.getAttribute("customerID");
        String userName = (String) session.getAttribute("customerName");

        if (customerID == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        if (userName == null || userName.trim().isEmpty()) {
            userName = "Khách hàng Venn";
        }

        int orderId = Integer.parseInt(request.getParameter("orderId"));
        String productName = request.getParameter("productName");
        String size = request.getParameter("productSize");
        String color = request.getParameter("productColor");
        int stars = Integer.parseInt(request.getParameter("stars"));
        String content = request.getParameter("content");

        String fileName = "";
        try {
            Part filePart = request.getPart("image");
            if (filePart != null && filePart.getSize() > 0) {
                String originalFileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
                fileName = System.currentTimeMillis() + "_" + originalFileName;

                // Ní lưu ý: Nếu bị mất ảnh sau khi restart Server, hãy dùng đường dẫn tuyệt đối D:/...
                String uploadPath = getServletContext().getRealPath("/") + "uploads" + File.separator + "reviews";

                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) uploadDir.mkdirs();

                filePart.write(uploadPath + File.separator + fileName);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        String userAvatar = (String) session.getAttribute("userAvatar");
        if (userAvatar == null) userAvatar = "default-user.jpg";

        reviewDAO.insertReview(userName, userAvatar, stars, productName, size, color, content, fileName, orderId);
        response.sendRedirect("ReviewController?action=viewAll");
    }

    // ================= TIỆN ÍCH =================
    private void loadStarCounts(HttpServletRequest request) {
        request.setAttribute("c5", reviewDAO.countReviewsByStars(5));
        request.setAttribute("c4", reviewDAO.countReviewsByStars(4));
        request.setAttribute("c3", reviewDAO.countReviewsByStars(3));
    }
    private void filterReviewsByImage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Lấy tất cả review
        List<Review> all = reviewDAO.getAllReviews();
        
        // Dùng Java 8 để lọc ra những ông nào có cột image không rỗng
        List<Review> filtered = all.stream()
                .filter(r -> r.getImage() != null && !r.getImage().trim().isEmpty())
                .collect(java.util.stream.Collectors.toList());

        request.setAttribute("allReviews", filtered);
        loadStarCounts(request); // Để giữ lại số lượng sao trên mấy cái nút lọc
        request.getRequestDispatcher("all-reviews.jsp").forward(request, response);
    }
}