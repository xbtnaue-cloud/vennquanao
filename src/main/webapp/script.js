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
	function filterByCategory(category, sectionId) {
	    // 1. CHỈ TÌM TRONG VÙNG ĐANG BẤM (ví dụ: #new-arrival-section)
	    const section = document.getElementById(sectionId);
	    if (!section) return;

	    // 2. Lấy TẤT CẢ các nút trong vùng này để xử lý bật/tắt đèn
	    const filterButtons = section.querySelectorAll('.filter-item, .category-item');
	    const products = section.querySelectorAll('.product-item');

	    filterButtons.forEach(btn => {
	        // Lấy nội dung lệnh onclick của nút để so sánh
	        const btnAction = btn.getAttribute('onclick') || "";
	        const icon = btn.querySelector('i');

	        // KIỂM TRA: Nút này có phải là nút vừa được bấm không?
	        if (btnAction.includes(`'${category}'`)) {
	            // THẮP SÁNG NÚT ĐƯỢC CHỌN
	            btn.style.background = "linear-gradient(135deg, #00f0ff, #0072ff)";
	            btn.style.color = "#ffffff"; 
	            btn.style.borderColor = "#00f0ff";
	            btn.style.boxShadow = "0 0 20px rgba(0, 240, 255, 0.8)";
	            btn.style.transform = "translateY(-3px) scale(1.05)";
	            btn.style.fontWeight = "800";
	            btn.classList.add('active'); // Giữ class active cho chắc

	            if (icon) {
	                icon.style.color = "#ffffff";
	                icon.style.textShadow = "0 0 10px #fff";
	            }
	        } else {
	            // TẮT ĐÈN CÁC NÚT CÒN LẠI (Bao gồm cả nút "Tất cả" nếu không được chọn)
	            btn.style.background = "";
	            btn.style.color = "";
	            btn.style.borderColor = "";
	            btn.style.boxShadow = "";
	            btn.style.transform = "";
	            btn.style.fontWeight = "";
	            btn.classList.remove('active');

	            if (icon) {
	                icon.style.color = ""; // Trả màu icon về mặc định của CSS
	                icon.style.textShadow = "";
	            }
	        }
	    });

	    // 3. LỌC SẢN PHẨM (Chỉ lọc trong vùng này)
	    products.forEach(product => {
	        const productCat = product.getAttribute('data-category');
	        if (category === 'all' || productCat === category) {
	            product.style.display = "block";
	            product.style.animation = "fadeInUp 0.4s ease forwards";
	        } else {
	            product.style.display = "none";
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


// chat bot hiện 
function toggleChat() {
    const box = document.getElementById("chat-box");
    // Kiểm tra xem phần tử có tồn tại không để tránh lỗi thêm
    if (!box) return; 

    if (box.style.display === "none" || box.style.display === "") {
        box.style.display = "block";
        setTimeout(() => {
            box.classList.add("show");
        }, 10);
    } else {
        box.classList.remove("show");
        setTimeout(() => {
            box.style.display = "none";
        }, 500);
    }
}

(function(){
  var FLOWS = {
    'outfit hôm nay': [
      {text:'✨ Bạn cần outfit cho dịp nào — đi làm, dạo phố, hay hẹn hò?', delay:900},
      {text:'Gợi ý tinh tế nhất tuần này:', delay:1700,
       product:{emoji:'👗',name:'Váy Linen Tối Giản',price:'485.000 ₫',badge:'Bestseller'}}
    ],
    'hàng mới về': [
      {text:'🆕 Bộ sưu tập mới vừa về! Nổi bật nhất:', delay:800,
       product:{emoji:'👔',name:'Áo Sơ Mi Lụa Trắng',price:'620.000 ₫',badge:'Mới về'}},
      {text:'Muốn xem thêm áo, quần hay váy?', delay:1700}
    ],
    'đơn hàng': [{text:'📦 Vui lòng cho tôi mã đơn hàng (dạng LM-XXXXXX) để tra cứu nhé!', delay:900}],
    'đổi trả': [{text:'📋 Đổi trong <strong>7 ngày</strong> · Còn nguyên tem · Miễn phí đổi size lần đầu · Hoàn tiền 100% nếu lỗi shop.', delay:900}],
    'ao': [
      {text:'👔 Mục áo có <strong>48 sản phẩm</strong>. Hot nhất:', delay:800,
       product:{emoji:'🧥',name:'Blazer Dáng Rộng',price:'890.000 ₫',badge:'Trending'}}
    ],
    'quan': [
      {text:'👖 Quần đang sale đến 30%:', delay:800,
       product:{emoji:'👖',name:'Quần Ống Rộng Kẻ Sọc',price:'420.000 ₫',badge:'-20%'}}
    ],
    'vay': [
      {text:'👗 Váy &amp; Đầm — thanh lịch nhất shop:', delay:800,
       product:{emoji:'👗',name:'Đầm Midi Floral',price:'750.000 ₫',badge:'Mới nhất'}}
    ],
    'sale': [
      {text:'🔥 <strong>12 sản phẩm</strong> đang sale đến 40%:', delay:700,
       product:{emoji:'🛍',name:'Set Bộ Cổ V Pastel',price:'408.000 ₫',badge:'-40%'}}
    ],
    'default': [
      {text:'Cảm ơn bạn! Tôi đang tìm thông tin phù hợp ✨', delay:900},
      {text:'Bạn có thể hỏi về sản phẩm, size, phong cách hoặc đơn hàng nhé 💛', delay:1750}
    ]
  };

  function now(){
    var d=new Date();
    return ('0'+d.getHours()).slice(-2)+':'+('0'+d.getMinutes()).slice(-2);
  }

  window.lmToggle = function(){
    var p = document.getElementById('lm-popup');
    var badge = document.getElementById('lm-badge');
    var icon = document.getElementById('lm-fab-icon');
    var open = p.classList.toggle('lm-open');
    
    // Sửa chỗ này: Khi đóng (open = false) thì hiện ✦ thay vì cái túi xách
    icon.textContent = open ? '✕' : '✦'; 
    
    if(badge) badge.style.display = 'none';
  };

  // Sửa hàm Category
  window.lmCat = function(el, key) {
      document.querySelectorAll('.lm-cp').forEach(function(p){ p.classList.remove('lm-active'); });
      el.classList.add('lm-active');
      document.getElementById('lm-txt').value = el.textContent.trim();
      lmSend(); // Gọi hàm gửi lên Servlet
  };

  // Sửa hàm Suggestion
  window.lmSug = function(el) {
      // Lấy chữ bỏ emoji
      var txt = el.textContent.replace(/^[^\wàáảãạăắặẳẵằâấầẩẫậèéẹẻẽêếềệểễìíịỉĩòóọỏõôốồổỗộơớờởỡợùúụủũưứừửữựỳýỵỷỹđ]/gi,'').trim();
      document.getElementById('lm-txt').value = txt;
      lmSend(); // Gọi hàm gửi lên Servlet
  };

  window.lmSend = function() {
      var inp = document.getElementById('lm-txt');
      var txt = inp.value.trim();
      if (!txt) return;

      // 1. Hiện tin nhắn của ní và xóa ô nhập
      appendUser(txt);
      inp.value = '';
      
      // Ẩn gợi ý
      var sugs = document.getElementById('lm-sugs');
      if(sugs) sugs.style.display = 'none';

      // 2. HIỆN HIỆU ỨNG ĐANG SOẠN TIN (Ba dấu chấm nhảy múa)
      var typingId = 'lmt' + Math.random().toString(36).slice(2);
      showTyping(typingId);

      // 3. GỌI SERVER NHƯNG ĐỢI 1 GIÂY MỚI HIỆN
      fetch('/Vennshop/VennAIController?message=' + encodeURIComponent(txt))
          .then(function(res) { return res.json(); })
		  .then(function(data) {
		      // Ép đợi 1 giây cho chuyên nghiệp
		      setTimeout(function() {
		          removeTyping(typingId);
		          
		          // Kiểm tra an toàn: Nếu server trả về rỗng thì gán câu mặc định
		          var replyMsg = data.reply || "Ní ơi, đợi xíu hệ thống đang quét dữ liệu nhé...";
		          var productData = null;

		          if (data.action === "show_products" && data.suggestions) {
		              var p = data.suggestions.split('|');
		              // Đảm bảo mảng p có đủ phần tử mới gán
		              if(p.length >= 3) {
		                  productData = { 
		                      id: p[0], name: p[1], price: p[2], img: p[3] || "" 
		                  };
		              }
		          }

		          // Gọi hàm hiện tin nhắn
		          addBot(replyMsg, productData);
		      }, 1000);
		  })
          .catch(function(err) {
              setTimeout(function() {
                  removeTyping(typingId);
                  addBot("Hệ thống đang bận, ní đợi xíu nhé! 🛠️", null);
              }, 1000);
          });
  };

  function appendUser(txt){
    var msgs=document.getElementById('lm-msgs');
    var d=document.createElement('div');
    d.className='lm-msg lm-user';
    d.innerHTML='<div class="lm-mav">👤</div><div class="lm-bw"><div class="lm-bbl">'+txt+'</div><span class="lm-time">'+now()+'</span></div>';
    msgs.appendChild(d);
    msgs.scrollTop=msgs.scrollHeight;
  }

  function runFlow(flow){
    var delay=0;
    flow.forEach(function(step){
      var id='lmt'+Math.random().toString(36).slice(2);
      setTimeout(function(){showTyping(id);},delay+80);
      setTimeout(function(){
        removeTyping(id);
        addBot(step.text,step.product);
      },delay+step.delay);
      delay+=step.delay+260;
    });
  }

  function addBot(txt, product) {
      var msgs = document.getElementById('lm-msgs');
      var d = document.createElement('div');
      d.className = 'lm-msg lm-bot';
      var pc = '';
      
      if (product && product.id) {
          // FIX: Chuẩn hóa đường dẫn ảnh — tránh images/images/...
          var rawImg = product.img || "";
          var imgPath;
          if (rawImg.startsWith('http') || rawImg.startsWith('/')) {
              imgPath = rawImg; // URL đầy đủ hoặc path tuyệt đối
          } else if (rawImg.startsWith('images/')) {
              imgPath = rawImg; // Đã có tiền tố images/
          } else {
              imgPath = 'images/' + rawImg; // Chỉ thêm khi chưa có
          }

          // FIX: Ép id về số nguyên để openModal nhận đúng
          var productId = parseInt(product.id, 10);

          pc = '<div class="lm-pcard" style="background:rgba(255,255,255,0.1);border:1px solid rgba(255,255,255,0.2);border-radius:15px;overflow:hidden;margin-top:10px;">'
             + '<div style="height:120px;background:#fff;"><img src="' + imgPath + '" style="width:100%;height:100%;object-fit:cover;" onerror="this.src=\'https://placehold.co/200x120\'"></div>'
             + '<div style="padding:12px;">'
             + '<h4 style="color:#fff;font-size:14px;margin-bottom:5px;">' + product.name + '</h4>'
             + '<span style="color:#c9a96e;font-weight:bold;display:block;margin-bottom:10px;">' + product.price + '</span>'
             + '<button style="width:100%;padding:8px;background:#c9a96e;color:#fff;border:none;border-radius:8px;cursor:pointer;" '
             + 'onclick="lmToggle(); openModal(\'buy\',' + productId + ')">Xem chi tiết →</button>'
             + '</div></div>';
      }
      
      d.innerHTML = '<div class="lm-mav">✦</div>'
                  + '<div class="lm-bw"><div class="lm-bbl">' + txt + pc + '</div>'
                  + '<span class="lm-time">' + now() + '</span></div>';
      msgs.appendChild(d);
      msgs.scrollTop = msgs.scrollHeight;
  }

  function showTyping(id){
    var msgs=document.getElementById('lm-msgs');
    var d=document.createElement('div');
    d.id=id; d.className='lm-msg lm-bot';
    d.innerHTML='<div class="lm-mav">✦</div><div class="lm-bw"><div class="lm-bbl lm-typing"><span></span><span></span><span></span></div></div>';
    msgs.appendChild(d); msgs.scrollTop=msgs.scrollHeight;
  }
  function removeTyping(id){ var e=document.getElementById(id); if(e)e.remove(); }
})();
