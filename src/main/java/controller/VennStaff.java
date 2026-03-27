package controller;

import dao.SanPhamDAO;
import model.SanPham;
import java.util.List;

public class VennStaff {

    public String getResponseJSON(String customerInquiry) {
        String input = (customerInquiry != null) ? customerInquiry.toLowerCase().trim() : "";
        String replyText = "";
        String action    = "text";
        String suggestionList = "";

        // --- Chào hỏi ---
        if (isGreeting(input)) {
            replyText = "Chào ní! ❤️ VennShop có áo hoodie, sơ mi, quần jeans, áo khoác bomber... Ní cần tư vấn gì mình giúp ngay nha!";
        }
        // 1. Chi tiết sản phẩm: ảnh, video, form, giới tính, độ bền, giống ảnh
        else if (isProductDetailInquiry(input)) {
            replyText = tuVanChiTietSanPham(input);
        }
        // 2. Size & số đo
        else if (isSizeInquiry(input)) {
            replyText = tuVanSize(input);
        }
        // 3. Màu sắc
        else if (isColorInquiry(input)) {
            replyText = tuVanMau(input);
        }
        // 4. Giá & khuyến mãi
        else if (isPriceInquiry(input)) {
            replyText = tuVanGia(input);
        }
        // 5. Giao hàng
        else if (isShippingInquiry(input)) {
            replyText = tuVanGiaoHang(input);
        }
        // 6. Đổi trả & bảo hành
        else if (isReturnInquiry(input)) {
            replyText = tuVanDoiTra(input);
        }
        // 7. Đặt hàng & thanh toán
        else if (isOrderInquiry(input)) {
            replyText = tuVanDatHang(input);
        }
        // 8. Thông tin shop & uy tín
        else if (isShopInfoInquiry(input)) {
            replyText = tuVanThongTinShop(input);
        }
        // 9. Chất liệu & bảo quản
        else if (isMaterialInquiry(input)) {
            replyText = tuVanChatLieu(input);
        }
        // 10. Phối đồ / style / tư vấn outfit
        else if (isStyleInquiry(input)) {
            replyText = tuVanStyle(input);
        }
        // 11. Toàn bộ sản phẩm
        else if (isAskingAllProducts(input)) {
            SanPhamDAO dao = new SanPhamDAO();
            List<SanPham> products = dao.getAll();
            if (products.isEmpty()) {
                replyText = "Shop đang cập nhật sản phẩm. Ní muốn xem hoodie hoặc quần jeans không?";
            } else {
                replyText = "Đây là toàn bộ sản phẩm đang có tại VennShop nè ní ❤️";
                action = "show_products";
                suggestionList = buildSuggestionList(products, 10);
            }
        }
        // 12. Sản phẩm cụ thể (DB lookup)
        else if (containsProduct(input)) {
            String keyword = extractProductKeyword(input);
            SanPhamDAO dao = new SanPhamDAO();
            SanPham sp = dao.findProductByBot(keyword);
            if (sp != null) {
                String giaVnd = String.format("%,.0f", sp.getGia()) + "đ";
                replyText = "Dạ shop có **" + sp.getTen() + "** sẵn nè ní! Giá " + giaVnd + ". Muốn xem chi tiết không?";
                action = "show_products";
                suggestionList = sp.getId() + "|" + sp.getTen() + "|" + giaVnd + "|" + sp.getHinhanh();
            } else {
                replyText = "Shop có **Áo Hoodie**, **Quần Jeans**, **Áo Sơ Mi**, **Áo Khoác Bomber**, **Quần Baggy**... Ní muốn xem loại nào?";
            }
        }
        // 13. Fallback
        else {
            replyText = "Ní ơi mình có thể tư vấn: **sản phẩm**, **size**, **màu**, **giá**, **giao hàng**, **đổi trả**, **đặt hàng** hoặc **phối đồ** — cứ hỏi mình nha ❤️";
        }

        return String.format(
            "{\"action\":\"%s\", \"reply\":\"%s\", \"suggestions\":\"%s\"}",
            action, escapeJson(replyText), suggestionList
        );
    }

    // ========================================================
    //  NHẬN DIỆN Ý ĐỊNH
    // ========================================================

    private boolean isGreeting(String input) {
        return input.matches("^(chào|hi|hello|hey|alo|xin chào|helu|hiii?|yo).*")
            || input.equals("chào") || input.equals("hi")
            || input.equals("hello") || input.equals("alo");
    }

    private boolean isProductDetailInquiry(String input) {
        return input.contains("ảnh thật") || input.contains("hình thật") || input.contains("ảnh thực tế")
            || input.contains("video") || input.contains("mặc thử") || input.contains("try on")
            || input.contains("form rộng") || input.contains("form ôm") || input.contains("dáng rộng") || input.contains("dáng ôm")
            || input.contains("nam mặc") || input.contains("nữ mặc") || input.contains("unisex")
            || input.contains("con trai") || input.contains("con gái") || input.contains("bạn nam") || input.contains("bạn nữ")
            || input.contains("giống hình") || input.contains("giống ảnh") || input.contains("đúng như ảnh")
            || input.contains("có bền") || input.contains("bền không") || input.contains("dùng lâu")
            || input.contains("xù lông") || input.contains("nhăn") || input.contains("bai")
            || input.contains("còn hàng không") || input.contains("có hàng không") || input.contains("hàng có sẵn");
    }

    private boolean isSizeInquiry(String input) {
        boolean hasWeight      = input.matches(".*\\d{2,3}\\s*kg.*");
        boolean hasHeight      = input.matches(".*1[.,]?\\d{2}\\s*m?.*") || input.matches(".*1m\\d{2}.*") || input.matches(".*\\d{3}\\s*cm.*");
        boolean hasBodyMeasure = input.contains("vòng ngực") || input.contains("vòng eo") || input.contains("vòng hông");
        boolean hasSizeWord    = input.contains("size") || input.contains("cỡ") || input.contains("số đo") || input.contains("bảng size");
        boolean askFit         = input.contains("mặc") && (input.contains("vừa") || input.contains("phù hợp") || input.contains("ổn không"));
        boolean askBigSize     = input.contains("big size") || input.contains("size lớn") || input.contains("size to")
                                 || input.contains("size xxl") || input.contains("size xxxl");
        return hasWeight || hasHeight || hasBodyMeasure || hasSizeWord || askFit || askBigSize;
    }

    private boolean isColorInquiry(String input) {
        return input.contains("màu") || input.contains("tone") || input.contains("color")
            || input.contains("trắng") || input.contains("đen") || input.contains("navy")
            || input.contains("xanh") || input.contains("đỏ") || input.contains("nâu")
            || input.contains("xám") || input.contains("be ") || input.contains("kem")
            || input.contains("pastel") || input.contains("rêu") || input.contains("hồng")
            || input.contains("vàng") || input.contains("tím") || input.contains("mẫu mới");
    }

    private boolean isPriceInquiry(String input) {
        return input.contains("giá") || input.contains("bao nhiêu tiền") || input.contains("bao nhiêu")
            || input.contains("sale") || input.contains("giảm giá") || input.contains("khuyến mãi")
            || input.contains("mã giảm") || input.contains("voucher") || input.contains("coupon")
            || input.contains("combo") || input.contains("rẻ nhất") || input.contains("đắt nhất")
            || input.contains("mua 2") || input.contains("lấy 2") || input.contains("mua nhiều")
            || input.contains("có bớt") || input.contains("giảm không")
            || input.contains("sale lễ") || input.contains("sale tết");
    }

    private boolean isShippingInquiry(String input) {
        return input.contains("giao hàng") || input.contains("ship") || input.contains("vận chuyển")
            || input.contains("nhận hàng") || input.contains("bao lâu") || input.contains("mấy ngày")
            || input.contains("toàn quốc") || input.contains("giao nhanh") || input.contains("hỏa tốc")
            || input.contains("same day") || input.contains("kiểm tra hàng") || input.contains("xem hàng")
            || input.contains("giao tối") || input.contains("giao buổi") || input.contains("cod")
            || input.contains("thu hộ") || input.contains("cần gấp") || input.contains("hôm nay nhận");
    }

    private boolean isReturnInquiry(String input) {
        return input.contains("đổi") || input.contains("trả hàng") || input.contains("hoàn tiền")
            || input.contains("lỗi") || input.contains("không vừa") || input.contains("sai size")
            || input.contains("sai màu") || input.contains("sai mẫu") || input.contains("bảo hành")
            || input.contains("khiếu nại") || input.contains("mất phí đổi") || input.contains("quy trình đổi")
            || input.contains("refund") || input.contains("đổi trong bao lâu");
    }

    private boolean isOrderInquiry(String input) {
        return input.contains("đặt hàng") || input.contains("order") || input.contains("mua như thế nào")
            || input.contains("thanh toán") || input.contains("chuyển khoản") || input.contains("tiền mặt")
            || input.contains("trả sau") || input.contains("trả góp")
            || input.contains("đặt cọc") || input.contains("cần cọc")
            || input.contains("hủy đơn") || input.contains("hủy được không")
            || input.contains("pre-order") || input.contains("đặt trước")
            || input.contains("momo") || input.contains("vnpay") || input.contains("zalopay") || input.contains("visa");
    }

    private boolean isMaterialInquiry(String input) {
        return input.contains("chất liệu") || input.contains("vải") || input.contains("cotton")
            || input.contains("polyester") || input.contains("denim") || input.contains("linen")
            || input.contains("giặt") || input.contains("bảo quản") || input.contains("co rút")
            || input.contains("phai màu") || input.contains("sấy") || input.contains("là ủi")
            || input.contains("mùa hè") || input.contains("mùa đông")
            || input.contains("dày không") || input.contains("mỏng không") || input.contains("thoáng không");
    }

    private boolean isStyleInquiry(String input) {
        return input.contains("phối") || input.contains("mặc với") || input.contains("outfit")
            || input.contains("style") || input.contains("mix đồ") || input.contains("layer")
            || input.contains("streetwear") || input.contains("casual")
            || input.contains("đi học") || input.contains("đi làm") || input.contains("đi tiệc") || input.contains("đi chơi")
            || input.contains("gầy") || input.contains("béo") || input.contains("thấp") || input.contains("lùn")
            || input.contains("thon") || input.contains("đầy người") || input.contains("tôn dáng")
            || input.contains("phong cách") || input.contains("gợi ý") || input.contains("mẫu hot")
            || input.contains("bán chạy") || input.contains("mùa này mặc gì");
    }

    private boolean isShopInfoInquiry(String input) {
        return input.contains("shop ở đâu") || input.contains("địa chỉ") || input.contains("cửa hàng")
            || input.contains("chi nhánh") || input.contains("mở cửa") || input.contains("đóng cửa")
            || input.contains("giờ bán") || input.contains("liên hệ") || input.contains("hotline")
            || input.contains("fanpage") || input.contains("instagram") || input.contains("tiktok")
            || input.contains("bán sỉ") || input.contains("sỉ") || input.contains("uy tín")
            || input.contains("lừa đảo") || input.contains("đánh giá") || input.contains("feedback")
            || input.contains("khách mặc") || input.contains("review") || input.contains("tốt không");
    }

    private boolean isAskingAllProducts(String input) {
        return input.contains("toàn bộ") || input.contains("tất cả") || input.contains("những sản phẩm")
            || input.contains("shop có gì") || input.contains("xem hết") || input.contains("danh sách")
            || input.contains("menu") || input.contains("có gì mới");
    }

    private boolean containsProduct(String input) {
        return input.contains("hoodie") || input.contains("sơ mi") || input.contains("khoác")
            || input.contains("baggy") || input.contains("cargo") || input.contains("jeans")
            || input.contains("thun") || input.contains("quần") || input.contains("áo")
            || input.contains("bomber") || input.contains("varsity") || input.contains("kaki")
            || input.contains("zip") || input.contains("oversize");
    }

    // ========================================================
    //  1. CHI TIẾT SẢN PHẨM
    // ========================================================

    private String tuVanChiTietSanPham(String input) {
        if (input.contains("ảnh thật") || input.contains("hình thật") || input.contains("ảnh thực tế")) {
            return "Shop có đầy đủ ảnh thật khách mặc ní ❤️ Ní nhắn mình để mình gửi ảnh thật sản phẩm muốn xem nha!";
        }
        if (input.contains("video") || input.contains("mặc thử") || input.contains("try on")) {
            return "Shop có video mặc thử trên **TikTok** và **Instagram** @VennShop ní ❤️ Xem outfit thực tế luôn nha!";
        }
        if (input.contains("form rộng") || input.contains("form ôm") || input.contains("dáng rộng") || input.contains("dáng ôm")) {
            return "Shop có đủ cả hai form ní ❤️\\n"
                + "- **Form rộng/oversize**: hoodie, thun oversize, baggy, cargo\\n"
                + "- **Form regular/ôm**: sơ mi, thun basic, jeans skinny\\n"
                + "Ní thích form nào?";
        }
        if (input.contains("nam mặc") || input.contains("bạn nam") || input.contains("con trai")) {
            return "Toàn bộ sản phẩm VennShop đều **unisex** ní ❤️ Nam thường lên 1 size cho thoải mái hơn nha (ví dụ 62kg → L thay vì M)!";
        }
        if (input.contains("nữ mặc") || input.contains("bạn nữ") || input.contains("con gái")) {
            return "Toàn bộ sản phẩm VennShop đều **unisex** ní ❤️ Nữ mặc S–M cho vừa vặn, hoặc lên M–L nếu thích oversize!";
        }
        if (input.contains("unisex")) {
            return "Đúng rồi ní, toàn bộ sản phẩm VennShop đều **unisex** — nam nữ đều mặc được và đẹp ❤️";
        }
        if (input.contains("giống hình") || input.contains("giống ảnh") || input.contains("đúng như ảnh")) {
            return "Hàng **giống ảnh 100%** ní ❤️ Shop toàn chụp ảnh thật, không chỉnh màu. Ní an tâm nha!";
        }
        if (input.contains("bền không") || input.contains("có bền") || input.contains("dùng lâu")) {
            return "Hàng VennShop **bền lâu** ní ❤️ Vải chọn lọc kỹ, may chắc chắn. Giặt đúng cách dùng cả năm vẫn ổn!";
        }
        if (input.contains("xù lông")) {
            return "Vải shop chống xù lông tốt ní ❤️ Cotton 80% + polyester 20% nên sợi chắc, ít xù hơn cotton 100%. Giặt túi lưới thì càng bền!";
        }
        if (input.contains("nhăn")) {
            return "Sơ mi linen hơi nhăn sau giặt — là ủi nhẹ là phẳng ngay ní ❤️ Hoodie và áo thun gần như không nhăn nha!";
        }
        if (input.contains("bai")) {
            return "Vải co giãn 2 chiều nên **ít bai** ní ❤️ Tránh giặt nước nóng và sấy máy để giữ form lâu nhé!";
        }
        if (input.contains("còn hàng không") || input.contains("có hàng không") || input.contains("hàng có sẵn")) {
            return "Ní muốn check sản phẩm nào, màu gì, size bao nhiêu thì báo mình — check kho ngay ❤️";
        }
        return "Ní muốn hỏi chi tiết gì: **ảnh thật**, **video**, **form áo**, **độ bền**... cứ hỏi mình nha ❤️";
    }

    // ========================================================
    //  2. SIZE
    // ========================================================

    private String tuVanSize(String input) {
        if (input.contains("bảng size") || input.contains("size chart")) {
            return "Bảng size VennShop ní:\\n"
                + "- **S**: 45–52kg | ~1m50–1m60\\n"
                + "- **M**: 52–62kg | ~1m58–1m68\\n"
                + "- **L**: 62–72kg | ~1m65–1m75\\n"
                + "- **XL**: 72–82kg | ~1m72–1m80\\n"
                + "- **XXL**: 82–95kg\\n"
                + "- **XXXL**: 95kg+\\n"
                + "Ní cân nặng và chiều cao bao nhiêu để mình chốt size? ❤️";
        }
        if (input.contains("big size") || input.contains("size lớn") || input.contains("size to")
            || input.contains("size xxl") || input.contains("size xxxl")) {
            return "Shop có size đến **XXXL** cho hoodie và bomber ní ❤️ Quần baggy/cargo đến **XXL** nha. Mẫu nào ní cần?";
        }
        if (input.contains("có size gì") || input.contains("size gì") || input.contains("có những size")) {
            return "Shop có đủ size **S – XXXL** ní ❤️ Size M và L phổ biến nhất, luôn sẵn hàng. Ní cần size nào?";
        }
        if (input.contains("vòng ngực")) {
            java.util.regex.Matcher m = java.util.regex.Pattern.compile("(\\d{2,3})\\s*cm").matcher(input);
            if (m.find()) {
                int c = Integer.parseInt(m.group(1));
                if (c >= 110) return "Vòng ngực " + c + "cm → **XL hoặc XXL** ní!";
                if (c >= 100) return "Vòng ngực " + c + "cm → **L hoặc XL** ní ❤️";
                if (c >= 90)  return "Vòng ngực " + c + "cm → **M hoặc L** ní!";
                return "Vòng ngực " + c + "cm → **S hoặc M** ní ❤️";
            }
        }

        // Chiều cao
        int height = 0;

     // 170cm
     java.util.regex.Matcher cm = java.util.regex.Pattern
         .compile("(\\d{3})\\s*cm")
         .matcher(input);
     if (cm.find()) {
         height = Integer.parseInt(cm.group(1));
     }

     // 1m70 hoặc 1m7
     if (height == 0) {
         java.util.regex.Matcher m = java.util.regex.Pattern
             .compile("1m(\\d{1,2})")
             .matcher(input);
         if (m.find()) {
             String val = m.group(1);
             if (val.length() == 1) val += "0";
             height = Integer.parseInt("1" + val);
         }
     }

     // 1.7m hoặc 1,7m
     if (height == 0) {
         java.util.regex.Matcher dot = java.util.regex.Pattern
             .compile("1[.,](\\d)")
             .matcher(input);
         if (dot.find()) {
             height = Integer.parseInt("1" + dot.group(1) + "0");
         }
     }

     // m67, m66 (CASE CỦA BẠN)
     if (height == 0) {
         java.util.regex.Matcher shortM = java.util.regex.Pattern
             .compile("m(\\d{2})")
             .matcher(input);
         if (shortM.find()) {
             height = 100 + Integer.parseInt(shortM.group(1)); // m67 → 167
         }
     }

     // mét 7
     if (height == 0) {
         java.util.regex.Matcher met = java.util.regex.Pattern
             .compile("m[eé]t\\s*(\\d)")
             .matcher(input);
         if (met.find()) {
             height = 100 + Integer.parseInt(met.group(1)) * 10; // mét 7 → 170
         }
     }

        // Cân nặng
        java.util.regex.Matcher wm = java.util.regex.Pattern.compile("(\\d{2,3})\\s*kg").matcher(input);
        int weight = 0;
        if (wm.find()) weight = Integer.parseInt(wm.group(1));

        if (weight > 0 && height > 0) return tuVanSizeCombined(weight, height);

        if (weight > 0) {
            if (weight >= 95) return "Với " + weight + "kg → **XXXL** nha ní!";
            if (weight >= 82) return "Với " + weight + "kg → **XXL** ní ❤️";
            if (weight >= 72) return "Với " + weight + "kg → **XL** chuẩn ní!";
            if (weight >= 62) return "Với " + weight + "kg → **L** vừa vặn nhất ní ❤️";
            if (weight >= 52) return "Với " + weight + "kg → **M** đẹp lắm ní!";
            return "Với " + weight + "kg → **S** chuẩn nhất ní ❤️";
        }
        if (height > 0) {
            if (height >= 180) return "Cao " + height + "cm → **L hoặc XL** cho đủ độ dài ní ❤️";
            if (height >= 168) return "Cao " + height + "cm → **M hoặc L** là đẹp ní!";
            if (height >= 158) return "Cao " + height + "cm → **S hoặc M** vừa vặn ní ❤️";
            return "Cao " + height + "cm → **S** phù hợp nhất ní!";
        }
        return "Ní cho mình biết **cân nặng** (kg) và **chiều cao** để tư vấn size chính xác nha ❤️";
    }

    private String tuVanSizeCombined(int weight, int height) {
        if (weight >= 82 || height >= 180) return "Với " + weight + "kg cao " + height + "cm → **XL hoặc XXL** ní ❤️";
        if (weight >= 65 || height >= 170) return "Với " + weight + "kg cao " + height + "cm → **L** là chuẩn nhất ní!";
        if (weight >= 52 || height >= 160) return "Với " + weight + "kg cao " + height + "cm → **M** là perfect ní ❤️";
        return "Với " + weight + "kg cao " + height + "cm → **S** vừa đẹp ní!";
    }

    // ========================================================
    //  3. MÀU SẮC
    // ========================================================

    private String tuVanMau(String input) {
        if (input.contains("hot nhất") || input.contains("trend") || input.contains("đang hot") || input.contains("mẫu mới")) {
            return "Màu đang hot nhất là **navy blue** và **nâu đất** ní ❤️ Siêu trendy và dễ phối! Ní muốn xem mẫu nào?";
        }
        if (input.contains("tối") || input.contains("dark") || input.contains("trầm")) {
            return "Tone tối shop có: **đen, xám than, navy blue, rêu đậm, nâu đất** ní ❤️";
        }
        if (input.contains("sáng") || input.contains("pastel") || input.contains("nhạt")) {
            return "Tone sáng/pastel shop có: **be sữa, trắng kem, hồng phấn, xanh mint** ní ❤️";
        }
        if (input.contains("hoodie"))                  return "Hoodie có màu: **đen, trắng kem, xám than, navy, xanh rêu, nâu đất** ní ❤️";
        if (input.contains("jeans"))                   return "Jeans có: **xanh đậm, xanh nhạt, đen, xám** ní ❤️ Xanh đậm đang hot nhất!";
        if (input.contains("sơ mi"))                   return "Sơ mi có: **trắng, xanh nhạt, be, kẻ sọc** ní ❤️";
        if (input.contains("bomber") || input.contains("khoác")) return "Bomber có: **đen, xanh rêu, nâu, kem** ní ❤️ Xanh rêu đang cháy hàng!";
        if (input.contains("baggy") || input.contains("cargo")) return "Baggy/cargo có: **đen, xám, be, xanh đậm, rêu** ní ❤️";
        if (input.contains("còn") || input.contains("hết chưa")) {
            return "Ní muốn check màu và sản phẩm nào thì báo mình nha, check kho ngay ❤️";
        }
        return "Shop có đủ tone tối (đen, navy, rêu) đến tone sáng (trắng, be, pastel) ní ❤️ Ní thích tone gì?";
    }

    // ========================================================
    //  4. GIÁ & KHUYẾN MÃI
    // ========================================================

    private String tuVanGia(String input) {
        if (input.contains("sale lễ") || input.contains("sale tết") || input.contains("dịp lễ")) {
            return "Shop có **flash sale dịp lễ** giảm đến 30% ní ❤️ Follow fanpage VennShop để không bỏ lỡ nhé!";
        }
        if (input.contains("mã giảm") || input.contains("voucher") || input.contains("coupon") || input.contains("khuyến mãi")) {
            return "Follow fanpage **VennShop** để nhận mã giảm ní ❤️ Thành viên mới nhắn **VENN10** để giảm 10% đơn đầu tiên!";
        }
        if (input.contains("combo") || input.contains("mua 2") || input.contains("lấy 2") || input.contains("có bớt") || input.contains("mua nhiều")) {
            return "Mua **2 món** giảm **10%** + freeship ní ❤️ Mua **3 món** giảm **15%** luôn! Combo hoodie + baggy đang siêu hot!";
        }
        if (input.contains("rẻ nhất") || input.contains("giá thấp")) {
            return "Sản phẩm rẻ nhất là **áo thun oversize** từ **180,000đ** ní ❤️ Chất xịn giá chill!";
        }
        if (input.contains("hoodie"))                  return "Hoodie từ **350,000đ – 650,000đ** ní ❤️";
        if (input.contains("jeans"))                   return "Quần jeans từ **420,000đ – 780,000đ** ní ❤️";
        if (input.contains("sơ mi"))                   return "Sơ mi từ **250,000đ – 480,000đ** ní ❤️";
        if (input.contains("bomber") || input.contains("khoác")) return "Bomber từ **550,000đ – 950,000đ** ní ❤️";
        if (input.contains("baggy") || input.contains("cargo") || input.contains("quần")) return "Quần baggy/cargo từ **380,000đ – 650,000đ** ní ❤️";
        if (input.contains("thun"))                    return "Áo thun từ **180,000đ – 320,000đ** ní ❤️";
        return "Giá VennShop từ **180k** (áo thun) đến **950k** (áo khoác) ní ❤️ Hỏi mẫu cụ thể mình báo giá chính xác!";
    }

    // ========================================================
    //  5. GIAO HÀNG
    // ========================================================

    private String tuVanGiaoHang(String input) {
        if (input.contains("giao nhanh") || input.contains("hỏa tốc") || input.contains("same day")
            || input.contains("cần gấp") || input.contains("hôm nay nhận") || input.contains("hôm nay")) {
            return "Giao **hỏa tốc trong ngày** cho khu vực **TP.HCM** ní ❤️ Đặt trước 12h giao chiều, trước 17h giao tối. Tỉnh thành 2–4 ngày nha!";
        }
        if (input.contains("tối") || input.contains("buổi tối") || input.contains("ban đêm")) {
            return "Shop hỗ trợ giao hàng đến **22h** ở TP.HCM ní ❤️ Ghi chú khi đặt hàng nha!";
        }
        if (input.contains("kiểm tra") || input.contains("xem hàng") || input.contains("mở ra xem")) {
            return "Shop **hỗ trợ kiểm tra hàng** trước khi thanh toán ní ❤️ Ní xem kỹ rồi mới nhận, không ưng thì không cần nhận nha!";
        }
        if (input.contains("cod") || input.contains("thu hộ") || input.contains("nhận hàng trả tiền")) {
            return "Shop có **COD** ní ❤️ Nhận hàng ưng rồi mới trả tiền, không cần lo gì cả!";
        }
        if (input.contains("toàn quốc") || input.contains("tỉnh") || input.contains("miền bắc") || input.contains("miền trung")) {
            return "Shop giao **toàn quốc** ní ❤️ TP.HCM 1–2 ngày, tỉnh thành 2–4 ngày!";
        }
        if (input.contains("phí") || input.contains("freeship")) {
            return "Phí ship: TP.HCM **25k**, tỉnh thành **35–45k** ní ❤️ Đơn từ **500k freeship** toàn quốc!";
        }
        if (input.contains("bao lâu") || input.contains("mấy ngày") || input.contains("khi nào nhận")) {
            return "TP.HCM nhận sau **1–2 ngày**, tỉnh thành **2–4 ngày** ní ❤️ Hỏa tốc trong ngày cũng có!";
        }
        return "Ship toàn quốc ní ❤️ TP.HCM 25k (1–2 ngày), tỉnh 35–45k (2–4 ngày). Đơn 500k+ freeship!";
    }

    // ========================================================
    //  6. ĐỔI TRẢ & BẢO HÀNH
    // ========================================================

    private String tuVanDoiTra(String input) {
        if (input.contains("không vừa") || input.contains("sai size") || input.contains("đổi size")) {
            return "Shop hỗ trợ **đổi size trong 7 ngày** kể từ khi nhận ní ❤️ Sản phẩm còn mới, chưa giặt là đổi được ngay!";
        }
        if (input.contains("đổi trong bao lâu") || input.contains("thời hạn đổi") || input.contains("mấy ngày đổi")) {
            return "Thời hạn đổi hàng là **7 ngày** kể từ ngày nhận ní ❤️ Ní kiểm tra sớm nha, quá 7 ngày mình không hỗ trợ được!";
        }
        if (input.contains("mất phí") || input.contains("phí đổi") || input.contains("tốn tiền đổi")) {
            return "Đổi size/màu thì **ní chịu ship 1 chiều** về shop ní ❤️ Lỗi do shop thì shop chịu ship 2 chiều luôn!";
        }
        if (input.contains("quy trình") || input.contains("đổi như thế nào") || input.contains("trả như thế nào")) {
            return "Quy trình đổi hàng ní:\\n"
                + "1. Nhắn shop ảnh sản phẩm + lý do đổi\\n"
                + "2. Shop xác nhận và gửi địa chỉ\\n"
                + "3. Ní gửi hàng về shop\\n"
                + "4. Shop kiểm tra và gửi hàng mới trong **1–2 ngày** ❤️";
        }
        if (input.contains("lỗi") || input.contains("hỏng") || input.contains("sai mẫu") || input.contains("sai màu")) {
            return "Lỗi do shop → **đổi mới hoặc hoàn tiền 100%**, ship 2 chiều shop chịu hết ní ❤️ Chụp ảnh lỗi gửi mình nha!";
        }
        if (input.contains("hoàn tiền") || input.contains("refund")) {
            return "Shop hoàn tiền **100%** nếu lỗi do shop ní ❤️ Chuyển khoản lại trong **24h** sau khi nhận hàng hoàn!";
        }
        if (input.contains("bảo hành")) {
            return "Sản phẩm VennShop **bảo hành lỗi vải/đường may 30 ngày** ní ❤️ Trong thời gian này phát hiện lỗi đổi ngay nha!";
        }
        return "Shop hỗ trợ đổi size **7 ngày**, hoàn tiền **100%** nếu lỗi shop ní ❤️ Ní cần hỗ trợ gì cụ thể?";
    }

    // ========================================================
    //  7. ĐẶT HÀNG & THANH TOÁN
    // ========================================================

    private String tuVanDatHang(String input) {
        if (input.contains("đặt hàng như thế nào") || input.contains("mua như thế nào") || input.contains("cách đặt") || input.contains("order như thế nào")) {
            return "Đặt hàng cực dễ ní ❤️ Chọn sản phẩm → chọn size/màu → **Thêm vào giỏ** → điền địa chỉ → chọn thanh toán → xác nhận là xong!";
        }
        if (input.contains("thanh toán bằng gì") || input.contains("hình thức thanh toán") || input.contains("trả bằng gì")) {
            return "Shop nhận: **COD** (tiền mặt khi nhận), **chuyển khoản**, **Momo**, **ZaloPay**, **VNPay**, **Visa/Mastercard** ní ❤️";
        }
        if (input.contains("chuyển khoản")) {
            return "Dạ shop nhận chuyển khoản ní ❤️ Sau khi đặt hàng mình gửi thông tin tài khoản ngay nha!";
        }
        if (input.contains("momo") || input.contains("zalopay") || input.contains("vnpay")) {
            return "Shop nhận **Momo, ZaloPay, VNPay** đều được ní ❤️ Tiện lợi và xác nhận đơn nhanh!";
        }
        if (input.contains("trả sau") || input.contains("trả góp")) {
            return "Hiện shop chưa hỗ trợ trả góp ní ❤️ Nhưng có **COD** — nhận hàng mới trả tiền, rất an toàn nha!";
        }
        if (input.contains("đặt cọc") || input.contains("cần cọc") || input.contains("cọc không")) {
            return "Đơn thường **không cần đặt cọc** ní ❤️ Chỉ pre-order mới cần đặt cọc 50% nha!";
        }
        if (input.contains("pre-order") || input.contains("đặt trước")) {
            return "Shop nhận **pre-order** ní ❤️ Đặt cọc 50%, nhận hàng sau **2–3 tuần**. Ní muốn pre-order mẫu nào?";
        }
        if (input.contains("hủy") || input.contains("cancel") || input.contains("hủy được không")) {
            return "Ní có thể **hủy đơn trong 2 tiếng đầu** sau khi đặt ní ❤️ Sau khi shop đóng gói/đã ship thì không hủy được nữa, nhắn mình ngay nếu cần!";
        }
        return "Shop nhận đặt hàng qua web/fanpage/nhắn tin ní ❤️ Thanh toán COD, chuyển khoản, Momo, ZaloPay đều được!";
    }

    // ========================================================
    //  8. THÔNG TIN SHOP & UY TÍN
    // ========================================================

    private String tuVanThongTinShop(String input) {
        if (input.contains("địa chỉ") || input.contains("ở đâu") || input.contains("cửa hàng")) {
            return "VennShop có cửa hàng tại **TP.HCM** ní ❤️ Nhắn inbox fanpage để lấy địa chỉ chi tiết và đặt lịch ghé nha!";
        }
        if (input.contains("chi nhánh") || input.contains("nhiều cửa hàng")) {
            return "Hiện VennShop có **1 cửa hàng chính tại TP.HCM** và bán online toàn quốc ní ❤️";
        }
        if (input.contains("giờ") || input.contains("mở cửa") || input.contains("đóng cửa") || input.contains("giờ bán")) {
            return "Cửa hàng mở **8h–21h** mỗi ngày ní ❤️ Chat online thì mình rep 24/7 nha!";
        }
        if (input.contains("bán sỉ") || input.contains("sỉ") || input.contains("đại lý")) {
            return "Shop có bán sỉ từ **10 sản phẩm** trở lên ní ❤️ Nhắn fanpage để được báo giá sỉ tốt nhất nha!";
        }
        if (input.contains("uy tín") || input.contains("lừa đảo") || input.contains("tin không") || input.contains("tốt không")) {
            return "VennShop hoạt động **3+ năm**, hàng nghìn đơn thành công ní ❤️ Xem feedback thật của khách trên fanpage để an tâm nha!";
        }
        if (input.contains("feedback") || input.contains("review") || input.contains("đánh giá") || input.contains("khách mặc")) {
            return "Xem **ảnh và video khách thật** tại fanpage VennShop hoặc TikTok @VennShop ní ❤️ Toàn feedback xịn!";
        }
        if (input.contains("fanpage") || input.contains("facebook") || input.contains("instagram") || input.contains("tiktok")) {
            return "Follow VennShop trên **Facebook, Instagram, TikTok** để cập nhật outfit mới và săn sale ní ❤️";
        }
        return "VennShop uy tín 3+ năm, giao hàng toàn quốc, đổi trả 7 ngày ní ❤️ Ní cần hỗ trợ gì thêm?";
    }

    // ========================================================
    //  9. CHẤT LIỆU & BẢO QUẢN
    // ========================================================

    private String tuVanChatLieu(String input) {
        if (input.contains("giặt") || input.contains("bảo quản")) {
            return "Giặt máy/tay nước lạnh **30 độ**, lộn trái, không chất tẩy mạnh ní ❤️ Phần in không vò mạnh nha!";
        }
        if (input.contains("sấy")) {
            return "Hạn chế sấy máy ní ❤️ Phơi tự nhiên giữ form và màu bền hơn. Nếu sấy thì dùng nhiệt thấp nha!";
        }
        if (input.contains("phai") || input.contains("co rút")) {
            return "Vải đã qua xử lý **pre-shrunk**, co rút rất ít và màu bền ní ❤️ Giặt lạnh là ổn nhất!";
        }
        if (input.contains("mùa hè") || input.contains("nóng") || input.contains("mỏng") || input.contains("thoáng")) {
            return "Mùa hè chọn **áo thun** hoặc **sơ mi linen** mỏng mát ní ❤️ Hoodie phù hợp phòng điều hoà hơn nha!";
        }
        if (input.contains("mùa đông") || input.contains("lạnh") || input.contains("dày") || input.contains("ấm")) {
            return "Mùa đông thì **hoodie nỉ bông** và **bomber** giữ ấm rất tốt ní ❤️ Layer thêm áo trong là ổn nhất!";
        }
        if (input.contains("hoodie"))  return "Hoodie dùng **cotton 80% + polyester 20%** — dày, mềm, không xù ní ❤️";
        if (input.contains("jeans"))   return "Jeans dùng **denim 100% cotton** co giãn nhẹ, bền màu và thoáng ní ❤️";
        if (input.contains("sơ mi"))   return "Sơ mi có **cotton** (mềm mát) và **linen** (siêu thoáng mùa hè) ní ❤️";
        return "Vải VennShop chọn lọc kỹ, thoáng và bền màu ní ❤️ Ní muốn hỏi chất liệu sản phẩm nào cụ thể?";
    }

    // ========================================================
    //  10. PHỐI ĐỒ & STYLE
    // ========================================================

    private String tuVanStyle(String input) {
        if (input.contains("đi học")) {
            return "Đi học mặc **áo thun oversize + jeans + giày thể thao** là chuẩn ní ❤️ Thoải mái và năng động!";
        }
        if (input.contains("đi làm") || input.contains("công sở")) {
            return "Đi làm smart-casual: **sơ mi + quần kaki** hoặc **áo thun tuckin + jeans thẳng** rất đẹp ní ❤️";
        }
        if (input.contains("đi tiệc") || input.contains("sự kiện") || input.contains("party")) {
            return "Đi tiệc: **bomber + áo thun trơn + jeans đen + giày da trắng** là cực xịn ní ❤️";
        }
        if (input.contains("mùa này") || input.contains("thời tiết")) {
            return "Mùa này VennShop gợi ý **hoodie nhẹ** hoặc **sơ mi layering** với áo trong ní ❤️ Vừa trendy vừa ấm!";
        }
        if (input.contains("mẫu hot") || input.contains("bán chạy") || input.contains("nhiều người mua")) {
            return "Đang bán chạy nhất: **Hoodie Zip Navy**, **Quần Baggy Be**, **Bomber Xanh Rêu** ní ❤️ Cả 3 siêu trendy!";
        }
        if (input.contains("gợi ý") || input.contains("outfit")) {
            return "Gợi ý outfit VennShop ní ❤️\\n"
                + "- **Streetwear**: Hoodie đen + Baggy be + Chunky sneaker\\n"
                + "- **Casual**: Thun trắng + Jeans xanh + Giày trắng\\n"
                + "- **Smart casual**: Sơ mi be + Kaki nâu + Loafer\\n"
                + "Ní thích phong cách nào?";
        }
        if (input.contains("gầy") || input.contains("đầy người")) {
            return "Người gầy nên chọn **oversize hoodie + baggy** ❤️ Kẻ sọc ngang và layering giúp trông đầy hơn ní!";
        }
        if (input.contains("béo") || input.contains("thon")) {
            return "**Tone tối + form thẳng đứng** giúp trông thon hơn ní ❤️ Tránh họa tiết to và màu sáng ở phần muốn che nhé!";
        }
        if (input.contains("thấp") || input.contains("lùn") || input.contains("cao hơn")) {
            return "Người thấp chọn **high waist + tuck in** để tôn chiều cao ní ❤️ Đồng màu từ trên xuống cũng tạo cảm giác cao hơn!";
        }
        if (input.contains("streetwear") || input.contains("street")) {
            return "Streetwear: **hoodie + baggy/cargo + chunky sneaker** ní ❤️ Thêm bomber ngoài là hoàn hảo. Đen + trắng + 1 màu accent là chuẩn!";
        }
        if (input.contains("phối") || input.contains("mix") || input.contains("mặc với")) {
            if (input.contains("hoodie")) return "Hoodie phối **baggy + chunky sneaker** (street) hoặc tuckin **jeans skinny** để tôn dáng ní ❤️";
            if (input.contains("cargo"))  return "Cargo phối **áo thun oversize hoặc sơ mi bỏ ngoài** ní ❤️ Belt thắt chéo là điểm nhấn!";
            if (input.contains("jeans"))  return "Jeans phối được với mọi thứ ní ❤️ Classic nhất: áo thun trắng + jeans xanh!";
            if (input.contains("bomber")) return "Bomber phối **áo thun trơn + jeans/jogger** ní ❤️ Màu bomber tương phản với áo trong là xịn nhất!";
            if (input.contains("sơ mi"))  return "Sơ mi tuckin hoặc bỏ ngoài đều đẹp ní ❤️ Tuckin + kaki = smart casual cực chuẩn!";
        }
        return "Ní muốn gợi ý theo **phong cách** (street, casual...) hay theo **dáng người** (gầy, béo, thấp...)? ❤️";
    }

    // ========================================================
    //  UTILS
    // ========================================================

    private String extractProductKeyword(String input) {
        input = input.toLowerCase();
        if (input.contains("hoodie nỉ bông") || input.contains("nỉ bông")) return "nỉ bông";
        if (input.contains("hoodie cyber") || input.contains("cyber"))     return "cyber";
        if (input.contains("hoodie zip") || input.contains("zip"))         return "zip";
        if (input.contains("hoodie"))                                        return "hoodie";
        if (input.contains("sơ mi linen") || input.contains("linen"))      return "linen";
        if (input.contains("sơ mi"))                                         return "sơ mi";
        if (input.contains("bomber") || input.contains("áo khoác"))        return "bomber";
        if (input.contains("varsity"))                                       return "varsity";
        if (input.contains("baggy"))                                         return "baggy";
        if (input.contains("cargo"))                                         return "cargo";
        if (input.contains("jeans") || input.contains("quần bò"))          return "jeans";
        if (input.contains("kaki"))                                          return "kaki";
        if (input.contains("thun") || input.contains("tee") || input.contains("oversize")) return "thun";
        if (input.contains("quần"))                                          return "quần";
        if (input.contains("áo"))                                            return "áo";
        return "hoodie";
    }

    private String buildSuggestionList(List<SanPham> products, int limit) {
        StringBuilder sb = new StringBuilder();
        int count = Math.min(limit, products.size());
        for (int i = 0; i < count; i++) {
            SanPham sp = products.get(i);
            String giaVnd = String.format("%,.0f", sp.getGia()) + "đ";
            if (i > 0) sb.append("||");
            sb.append(sp.getId()).append("|").append(sp.getTen()).append("|").append(giaVnd).append("|").append(sp.getHinhanh());
        }
        return sb.toString();
    }

    private String escapeJson(String text) {
        if (text == null) return "";
        return text.replace("\\", "\\\\")
                   .replace("\"", "\\\"")
                   .replace("\n", "\\n")
                   .replace("\r", "\\r");
    }
}