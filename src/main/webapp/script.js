//1. DỮ LIỆU SẢN PHẨM GIẢM GIÁ
const VENN_SALE_DATA = [
    { 
        id: 18, 
        ten: "Quần Baggy Streetwear", 
        gia: "350.000đ", 
        giaCu: "500.000đ", 
        anh: "/Vennshop/images/quanbabysweat.jpg",  // ← sửa
        isSale: true, 
        mota: "Quần ống rộng phong cách streetwear, vải denim bền bỉ." 
    },
	{ 
	    id: 35, // Đã đổi thành 35 theo ý ní
	    ten: "Áo Hoodie Cyber", 
	    gia: "420.000đ", 
	    giaCu: "600.000đ", 
	    // Sửa đường dẫn ảnh placeholder thành ảnh thật trong thư mục images
	    anh: "/Vennshop/images/aohoodiecyber.jpg", 
	    isSale: true, 
	    mota: "Áo hoodie nỉ bông cao cấp, giữ ấm cực tốt." 
	},
	{ 
	    id: 36, 
	    ten: "Áo Varsity Classic 2024", 
	    gia: "450.000đ", 
	    giaCu: "890.000đ", 
	    // Tên file ảnh mới của ní
	    anh: "/Vennshop/images/aobemberneon.jpg", 
	    isSale: true, 
	    mota: "Áo khoác bóng chày phối tay da cao cấp, lót chần bông giữ ấm." 
	}
];

// 2. HÀM MỞ POPUP SALE
function openSale() {
    const container = document.getElementById("sale-items-list");
    const modal = document.getElementById("saleListModal");
    if(!container || !modal) return;

    container.innerHTML = ""; 

    const sourceData = (typeof VENN_SALE_DATA !== 'undefined') ? VENN_SALE_DATA : 
                       ((typeof listProducts !== 'undefined') ? listProducts : []);

    if (!sourceData || sourceData.length === 0) {
        container.innerHTML = `<p style="color:white; text-align:center;">Không tìm thấy dữ liệu!</p>`;
    } else {
        let html = "";
        sourceData.forEach((sp) => {
            if(sp.isSale) {
                const name = sp.ten || sp.name || "Sản phẩm không tên";
                const price = sp.gia || sp.price || "Liên hệ";
                const oldPrice = sp.giaCu || sp.oldPrice || ""; 
                const img = sp.anh || sp.img || "https://placehold.co/120";

                // Đã xóa dòng const desc ở đây để hết vạch vàng

                html += `
                <div class="sale-items-row" style="display: flex; align-items: center; gap: 20px; width: 100%; margin-bottom: 15px; background: rgba(255,255,255,0.05); padding: 15px; border-radius: 20px; border: 1px solid rgba(255,255,255,0.1);">
                    <img src="${img}" style="width:80px; height:80px; object-fit: cover; border-radius: 15px;">
                    <div class="sale-info" style="flex: 1; text-align: left;">
                        <h4 style="color: #fff !important; font-size: 1.1rem; margin: 0 0 5px 0;">${name}</h4>
                        <div class="price-group" style="display: flex; align-items: center; gap: 10px;">
                            <span class="current-price" style="color: #00f0ff !important; font-weight: bold; font-size: 1.2rem;">${price}</span>
                            ${oldPrice ? `<span class="old-price-text" style="color: #666; text-decoration: line-through; font-size: 0.9rem;">${oldPrice}</span>` : ''}
                        </div>
                    </div>
                    <button class="btn-buy-now-quick" style="background: transparent; border: 1px solid #00f0ff; color: #00f0ff; padding: 8px 15px; border-radius: 12px; cursor: pointer; font-weight: bold; transition: 0.3s;" 
                            onclick="closeSale(); openModal('buy', ${sp.id})">
                        MUA NGAY
                    </button>
                </div>`;
            }
        });
        container.innerHTML = html || `<p style="color:white;">Không có sản phẩm nào đang giảm giá!</p>`;
    }
    modal.style.display = "flex";
}

function closeSale() {
    document.getElementById("saleListModal").style.display = "none";
}


// 3. HÀM MỞ MODAL CHI TIẾT
function openModal(mode, id) {
    const popup = document.getElementById("productPopup");
    
    fetch('ProductDetailServlet?id=' + id)
        .then(res => {
            if (!res.ok) throw new Error("Servlet error");
            return res.json();
        })
        .then(data => {
            if(!data.tensp) {
                alert("Không tìm thấy dữ liệu cho ID: " + id);
                return;
            }

            // Lưu ID vào một thuộc tính tạm để addToCart có thể lấy
            popup.setAttribute('data-current-id', id);

            document.getElementById("modal-title").innerText = data.tensp;
            document.getElementById("modal-price").innerText = data.gia.toLocaleString('vi-VN') + "đ";
            document.getElementById("modal-img").src = "images/" + data.hinhanh;
            document.getElementById("modal-desc").innerText = data.mota || "Đang cập nhật...";

			// Đổ Màu
			const colorSelect = document.getElementById("modal-color");
			colorSelect.innerHTML = ""; 
			if (data.listMau && data.listMau.length > 0) {
			    // QUAN TRỌNG: m.id phải nằm trong value
			    colorSelect.innerHTML = data.listMau.map(m => 
			        `<option value="${m.id}">${m.ten}</option>`
			    ).join('');
			}

			// Đổ Size
			const sizeSelect = document.getElementById("modal-size");
			sizeSelect.innerHTML = ""; 
			if (data.listSize && data.listSize.length > 0) {
			    // Truy cập s.id cho value và s.ten cho nội dung hiển thị
			    sizeSelect.innerHTML = data.listSize.map(s => 
			        `<option value="${s.id}">${s.ten}</option>`
			    ).join('');
			} else {
			    sizeSelect.innerHTML = '<option value="0">Freesize</option>';
			}

			const footer = document.getElementById("modal-action-footer");

			if (!IS_LOGGED_IN) {
			    footer.innerHTML = `
			        <button class="btn-main-action" style="background: #ffc107; color: #000;" 
			                onclick="window.location.href='login.jsp'">
			            ĐĂNG NHẬP ĐỂ MUA
			        </button>`;
			} else {
			    // Nếu đã đăng nhập thì hiện nút bình thường
			    footer.innerHTML = mode === 'buy' 
			        ? `<button class="btn-main-action" onclick="goToCheckout()">THANH TOÁN</button>`
			        : `<button class="btn-main-action" onclick="addToCart()">THÊM VÀO GIỎ</button>`;
			}

            popup.style.display = "flex";
        })
        .catch(err => {
            console.error(err);
            alert("Lỗi hệ thống: Servlet chưa phản hồi hoặc sai ID sản phẩm!");
        });
}
function closePopup() {
    const popup = document.getElementById("productPopup");
    if (popup) {
        popup.style.display = "none";
        // Reset lại số lượng về 1 cho lần sau
        const qtyInput = document.getElementById("modal-qty");
        if (qtyInput) qtyInput.value = 1;
    }
}

function addToCart() {
    // 1. Kiểm tra đăng nhập (Giữ nguyên của ní)
    if (typeof IS_LOGGED_IN === 'undefined' || !IS_LOGGED_IN) {
        alert("Vui lòng đăng nhập để thực hiện chức năng này!");
        window.location.href = "login.jsp";
        return;
    }

    // 2. LẤY DỮ LIỆU TỪ MODAL (Giữ nguyên)
    const popup = document.getElementById("productPopup");
    var productId = popup.getAttribute("data-current-id");
    var qty = parseInt(document.getElementById("modal-qty").value) || 1;

    // 3. LẤY ID MÀU VÀ ID SIZE (Giữ nguyên)
    var colorSelect = document.getElementById("modal-color");
    var sizeSelect = document.getElementById("modal-size");
    
    if (colorSelect.selectedIndex === -1 || sizeSelect.selectedIndex === -1) {
        alert("Vui lòng chọn màu và size ní ơi!");
        return;
    }

    var colorId = parseInt(colorSelect.value) || 0;
    var sizeId = sizeSelect.value; 

    // 4. HIỆU ỨNG THÔNG BÁO & ĐÓNG POPUP (Đưa lên trước cho mượt)
    showToast("Đã thêm vào giỏ hàng!");
    setTimeout(function() {
        if(typeof closePopup === "function") closePopup();
    }, 500);

    // 5. BẮN LÊN HỆ THỐNG DATABASE VÀ ÉP NHẢY SỐ (QUAN TRỌNG NHẤT)
    fetch('AddToCartServlet', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: 'productId=' + productId + 
              '&sizeId=' + sizeId + 
              '&mauId=' + colorId + 
              '&quantity=' + qty
    })
    .then(res => res.json())
    .then(data => {
        if(data.status === "success") {
            console.log("✅ Hệ thống đã nhận hàng!");
            
            // --- ĐOẠN CODE "PHÙ THỦY" LÀM NHẢY SỐ ---
            var badge = document.getElementById("cart-badge");
            if (badge) {
				// Lấy số hiện tại đang hiển thị trên web
				                let currentCount = parseInt(badge.innerText) || 0;
				                
				                // Cộng thêm số lượng khách vừa chọn vào
				                badge.innerText = currentCount + qty;
                
                // Hiện badge lên nếu đang ẩn (số 0)
                badge.style.display = "flex";
                
                // Thêm hiệu ứng nảy nhẹ cho lăng kính
                badge.style.transform = "scale(1.5)";
                badge.style.transition = "0.3s";
                setTimeout(() => {
                    badge.style.transform = "scale(1)";
                }, 300);
            }
        }
    })
    .catch(err => console.error("❌ Lỗi kết nối Servlet: ", err));
}

// Hàm thanh toán cũng giữ nguyên bản mượt của ní
function goToCheckout(){
    addToCart();
    // Đợi 1 xíu cho kịp lưu rồi mới chuyển trang
    setTimeout(function(){
        window.location.href="cart.jsp";
    }, 600);
}

	function showToast(msg){

	const toast=document.createElement("div");

	toast.style.cssText=`
	position:fixed;
	bottom:30px;
	right:30px;
	z-index:9999;
	background:rgba(0,240,255,0.15);
	backdrop-filter:blur(15px);
	border:1px solid #00f0ff;
	color:white;
	padding:15px 25px;
	border-radius:12px;
	box-shadow:0 10px 30px rgba(0,0,0,0.5);
	`;

	toast.innerHTML=`✔ ${msg}`;

	document.body.appendChild(toast);

	setTimeout(()=>{
	toast.remove();
	},2500);
	}
	//Bộ lọc sản phẩm 
	function filterByCategory(category) {
	    // 1. Lấy tất cả sản phẩm
	    const products = document.querySelectorAll('.product-item');
	    const categories = document.querySelectorAll('.category-item');
	    const filterButtons = document.querySelectorAll('.filter-item');

	    // 2. Hiệu ứng active cho nút danh mục
	    categories.forEach(item => {
	        item.classList.remove('active-category'); // Xóa class cũ
	        // Kiểm tra nếu nội dung hoặc thuộc tính khớp thì thêm hiệu ứng sáng
	        if (item.getAttribute('onclick').includes(category)) {
	            item.style.border = "1px solid #00f0ff";
	            item.style.boxShadow = "0 0 15px rgba(0, 240, 255, 0.3)";
	        } else {
	            item.style.border = "1px solid rgba(255, 255, 255, 0.1)";
	            item.style.boxShadow = "none";
	        }
	    });
	    filterButtons.forEach(btn => {
	        // Lấy nội dung trong thuộc tính onclick để so sánh
	        const action = btn.getAttribute('onclick') || "";
	        if (action.includes(`'${category}'`)) {
	            btn.classList.add('active');
	        } else {
	            btn.classList.remove('active');
	        }
	    });
	    // 3. Lọc sản phẩm
	    products.forEach(product => {
	        const productCat = product.getAttribute('data-category');
	        
	        if (category === 'all' || productCat === category) {
	            product.style.display = "block"; // Hiện sản phẩm
	            product.style.animation = "fadeInUp 0.4s ease forwards";
	        } else {
	            product.style.display = "none"; // Ẩn sản phẩm
	        }
	    });
	}

	// Thêm hiệu ứng CSS cho mượt mà
	const style = document.createElement('style');
	style.innerHTML = `
	    @keyframes fadeInUp {
	        from { opacity: 0; transform: translateY(20px); }
	        to { opacity: 1; transform: translateY(0); }
	    }
	    .category-item { transition: all 0.3s ease; }
	    .category-item:hover { transform: scale(1.05); }
	`;
	document.head.appendChild(style);
	
	//popu đọc thêm 
	function openBlog(title, content, img) {
    document.getElementById("modalBlogTitle").innerText = title;
    document.getElementById("modalBlogBody").innerHTML = content;
    document.getElementById("modalBlogImg").src = img;
    document.getElementById("blogModal").style.display = "flex";
 // Đổi sang block để khung nội dung có thể dãn dài theo trang
    document.getElementById("blogModal").style.display = "block";
    
    // Luôn bắt đầu từ đầu bài viết khi mở
    document.getElementById("blogModal").scrollTop = 0;
    
    // Khóa cuộn trang chính
    document.body.style.overflow = "hidden";
}

function closeBlog() {
    document.getElementById("blogModal").style.display = "none";
    document.body.style.overflow = "auto";
}

// Click ra ngoài thì đóng
window.onclick = function(event) {
    if (event.target == document.getElementById("blogModal")) {
        closeBlog();
    }
}









