


// 2. HÀM MỞ POPUP SALE
function openSale() {
    const container = document.getElementById("sale-items-list");
    const modal = document.getElementById("saleListModal");

    if (!container || !modal) return;

    container.innerHTML = "<p style='color:white;text-align:center;'>Đang tải...</p>";

    fetch("GetFlashSale")
        .then(response => response.json())
        .then(data => {

            if (!data || data.length === 0) {
                container.innerHTML = `<p style="color:white;text-align:center;">Không có sản phẩm nào đang giảm giá!</p>`;
                return;
            }

            let html = "";

			data.forEach(sp => {
			    const name     = sp.ten      || "Sản phẩm";
			    const giaSale  = Number(sp.giaSale).toLocaleString('vi-VN') + "đ";  // giá NHỎ
			    const giaGoc   = Number(sp.giaGoc).toLocaleString('vi-VN')  + "đ";  // giá LỚN gạch ngang
			    const percent  = sp.giamgia  || 0;
			    const img      = sp.anh      || "https://placehold.co/120";

				html += `
				    <div class="sale-items-row" style="position: relative; display: flex; align-items: center; gap: 15px; margin-bottom: 15px; padding: 10px; border: 1px solid #333; border-radius: 15px;">
				        
				        ${percent > 0 ? `
				            <div style="position:absolute; top: -5px; left: -5px; background:red; color:white;
				                        padding:4px 8px; border-radius:8px; font-size:0.8rem; font-weight:bold; z-index: 10;">
				                -${percent}%
				            </div>` : ""}

				        <img src="${img}" style="width:80px; height:80px; object-fit:cover; border-radius:15px;">

				        <div style="flex:1; text-align:left;">
				            <h4 style="color:#fff; font-size:1.1rem; margin:0 0 5px 0;">${name}</h4>
				            <div style="display:flex; align-items:center; gap:10px;">
				                <span style="color:#00f0ff; font-weight:bold; font-size:1.2rem;">${giaSale}</span>
				                ${percent > 0 ? `<span style="color:#666; text-decoration:line-through; font-size:0.9rem;">${giaGoc}</span>` : ""}
				            </div>
				        </div>

				        <button style="background:transparent; border:1px solid #00f0ff; color:#00f0ff;
				                       padding:8px 15px; border-radius:12px; cursor:pointer; font-weight:bold;"
				                onclick="closeSale(); openModal('buy', ${sp.id}, ${sp.variantId})">
				            MUA NGAY
				        </button>
				    </div>`;
				});

            container.innerHTML = html;
        })
        .catch(err => {
            console.error(err);
            container.innerHTML = `<p style="color:red;text-align:center;">Lỗi tải dữ liệu!</p>`;
        });

    modal.style.display = "flex";
}

function closeSale() {
    document.getElementById("saleListModal").style.display = "none";
}


// ══════════════════════════════════════════════════════════════════
// 3. BIẾN TOÀN CỤC — lưu trữ dữ liệu biến thể của sản phẩm đang xem
// ══════════════════════════════════════════════════════════════════
let currentProductVariants = [];  // [{mauId, sizeId, soluong, gia, anh}, ...]
let _colorDataMap = {};           // {mauId: {hinhanh, gia}} — tra nhanh ảnh & giá theo màu
let _currentProductBaseImg = "";  // ảnh gốc fallback


// ══════════════════════════════════════════════════════════════════
// 4. MỞ MODAL — load dữ liệu từ Servlet rồi render
// ══════════════════════════════════════════════════════════════════
function openModal(mode, id) {
    const popup = document.getElementById("productPopup");

    fetch('ProductDetailServlet?id=' + id)
        .then(res => res.json())
        .then(data => {
            if (!data.tensp) return;

            // ── Lưu trữ dữ liệu toàn cục ──
            popup.setAttribute('data-current-id', id);
            currentProductVariants   = data.variants || [];
            _currentProductBaseImg   = data.hinhanh  || "";

            // ✅ Cập nhật map: Lưu thêm giamgia
            _colorDataMap = {};
            (data.listMau || []).forEach(m => {
                _colorDataMap[m.id] = {
                    hinhanh: m.hinhanh || data.hinhanh,
                    gia:     m.gia     || data.gia,
                    giamgia: m.giamgia || 0  // Thêm dòng này
                };
            });

            // ── Thông tin cơ bản ──
            document.getElementById("modal-title").innerText = data.tensp;
            document.getElementById("modal-desc").innerText  = data.mota || "Đang cập nhật...";

            // ── Đổ danh sách Màu ──
            const colorSelect = document.getElementById("modal-color");
            colorSelect.innerHTML = (data.listMau || []).map(m =>
                `<option value="${m.id}">${m.ten}</option>`
            ).join('');

            // ── Render ảnh + giá cho màu đầu tiên ──
            if (data.listMau && data.listMau.length > 0) {
                const firstMau = data.listMau[0];
                
                // ✅ Tính giá sale cho màu đầu tiên
                let giaHienThi = firstMau.gia;
                if (firstMau.giamgia > 0) {
                    giaHienThi = Math.round(firstMau.gia * (100 - firstMau.giamgia) / 100);
                }
                
                document.getElementById("modal-price").innerText =
                    Number(giaHienThi).toLocaleString('vi-VN') + "đ";

                _applyColorChange(firstMau.id, data.hinhanh);
            } else {
                document.getElementById("modal-img").src = "images/" + (data.hinhanh || "");
                document.getElementById("modal-price").innerText = Number(data.gia).toLocaleString('vi-VN') + "đ";
            }

            // ── Lắng nghe đổi màu ──
            colorSelect.onchange = function () {
                const selectedMau = _colorDataMap[this.value];
                
                // ✅ Tính lại giá sale khi người dùng chọn màu khác
                let giaHienThi = selectedMau.gia;
                if (selectedMau.giamgia > 0) {
                    giaHienThi = Math.round(selectedMau.gia * (100 - selectedMau.giamgia) / 100);
                }
                
                document.getElementById("modal-price").innerText =
                    Number(giaHienThi).toLocaleString('vi-VN') + "đ";

                _applyColorChange(this.value, data.hinhanh);
            };

            // ── Footer hành động ──
            const footer = document.getElementById("modal-action-footer");
            if (!IS_LOGGED_IN) {
                footer.innerHTML = `<button class="btn-main-action" style="background:#ffc107;color:#000;"
                    onclick="window.location.href='login.jsp'">ĐĂNG NHẬP ĐỂ MUA</button>`;
            } else {
                footer.innerHTML = mode === 'buy'
                    ? `<button class="btn-main-action" onclick="goToCheckout()">THANH TOÁN</button>`
                    : `<button class="btn-main-action" onclick="addToCart()">THÊM VÀO GIỎ</button>`;
            }

            popup.style.display = "flex";
        })
        .catch(err => console.error("openModal error:", err));
}


// ══════════════════════════════════════════════════════════════════
// 5. ĐỔI ẢNH + GIÁ + SIZE KHI CHỌN MÀU
// ══════════════════════════════════════════════════════════════════
function _applyColorChange(mauId, fallbackImg) {
    const colorInfo = _colorDataMap[mauId] || {};
    const imgFile   = colorInfo.hinhanh || fallbackImg || _currentProductBaseImg || "";
    const giaGoc    = colorInfo.gia;
    const giamGia   = colorInfo.giamgia || 0; // ✅ Lấy thêm % giảm từ map

    // 1. Đổi ảnh — có hiệu ứng fade mượt mà
    const imgEl = document.getElementById("modal-img");
    imgEl.style.transition = "opacity 0.22s ease";
    imgEl.style.opacity = "0";
    setTimeout(() => {
        imgEl.src = imgFile
            ? "images/" + imgFile
            : "https://placehold.co/400x400?text=No+Image";
        imgEl.style.opacity = "1";
    }, 220);

    // 2. Đổi giá — ✅ Tính toán giá Sale trước khi hiển thị
    const priceEl = document.getElementById("modal-price");
    if (giaGoc !== undefined && giaGoc !== null && giaGoc > 0) {
        let giaThucTe = giaGoc;
        
        if (giamGia > 0) {
            // Công thức tính giá sale
            giaThucTe = Math.round(giaGoc * (100 - giamGia) / 100);
            
            // (Tùy chọn) Nếu muốn hiện giá gốc gạch ngang bên cạnh giá sale:
            // priceEl.innerHTML = `<span style="color:#00f0ff;">${Number(giaThucTe).toLocaleString('vi-VN')}đ</span> 
            //                      <span style="text-decoration:line-through; font-size:0.8em; color:#888; margin-left:8px;">${Number(giaGoc).toLocaleString('vi-VN')}đ</span>`;
        }
        
        priceEl.innerText = Number(giaThucTe).toLocaleString('vi-VN') + "đ";
    }

    // 3. Cập nhật danh sách size theo màu vừa chọn
    updateAvailableSizes(mauId);
}


// ══════════════════════════════════════════════════════════════════
// 6. LỌC SIZE THEO MÀU ĐANG CHỌN
// ══════════════════════════════════════════════════════════════════
function updateAvailableSizes(selectedColorId) {
    const sizeSelect = document.getElementById("modal-size");
    sizeSelect.innerHTML = "";

    const sizesForColor = currentProductVariants.filter(v => v.mauId == selectedColorId);

    if (sizesForColor.length === 0) {
        sizeSelect.innerHTML = '<option value="0" disabled>Hết hàng màu này</option>';
        return;
    }

    sizesForColor.forEach(variant => {
        const option   = document.createElement("option");
        option.value   = variant.sizeId;
        const sizeName = getTenSizeById(variant.sizeId);

        if (variant.soluong <= 0) {
            option.disabled     = true;
            option.textContent  = sizeName + " (Hết hàng)";
            option.style.color  = "#888";
        } else {
            option.textContent = sizeName + " (Còn " + variant.soluong + ")";
        }
        sizeSelect.appendChild(option);
    });
}

function getTenSizeById(id) {
    const sizeId  = parseInt(id);
    const sizeMap = { 1: "S", 2: "M", 3: "L", 4: "XL", 9: "XXL" };
    return sizeMap[sizeId] || "Size " + sizeId;
}


// ══════════════════════════════════════════════════════════════════
// 7. ĐÓNG POPUP
// ══════════════════════════════════════════════════════════════════
function closePopup() {
    const popup = document.getElementById("productPopup");
    if (popup) {
        popup.style.display = "none";
        const qtyInput = document.getElementById("modal-qty");
        if (qtyInput) qtyInput.value = 1;
    }
}


// ══════════════════════════════════════════════════════════════════
// 8. THÊM VÀO GIỎ
// ══════════════════════════════════════════════════════════════════
function addToCart() {
    if (typeof IS_LOGGED_IN === 'undefined' || !IS_LOGGED_IN) {
        alert("Vui lòng đăng nhập để thực hiện chức năng này!");
        window.location.href = "login.jsp";
        return;
    }

    const popup   = document.getElementById("productPopup");
    const productId   = popup.getAttribute("data-current-id");
    const qty         = parseInt(document.getElementById("modal-qty").value) || 1;
    const colorSelect = document.getElementById("modal-color");
    const sizeSelect  = document.getElementById("modal-size");

    if (colorSelect.selectedIndex === -1 || sizeSelect.selectedIndex === -1) {
        alert("Vui lòng chọn màu và size ní ơi!");
        return;
    }

    const colorId = parseInt(colorSelect.value) || 0;
    const sizeId  = sizeSelect.value;

    showToast("Đã thêm vào giỏ hàng!");
    setTimeout(() => { if (typeof closePopup === "function") closePopup(); }, 500);

    fetch('AddToCartServlet', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: 'productId=' + productId +
              '&sizeId='   + sizeId    +
              '&mauId='    + colorId   +
              '&quantity=' + qty
    })
    .then(res => res.json())
    .then(data => {
        if (data.status === "success") {
            const badge = document.getElementById("cart-badge");
            if (badge) {
                let currentCount  = parseInt(badge.innerText) || 0;
                badge.innerText   = currentCount + qty;
                badge.style.display = "flex";
                badge.style.transform = "scale(1.5)";
                badge.style.transition = "0.3s";
                setTimeout(() => { badge.style.transform = "scale(1)"; }, 300);
            }
        }
    })
    .catch(err => console.error("❌ Lỗi kết nối Servlet:", err));
}

function goToCheckout() {
    addToCart();
    setTimeout(() => { window.location.href = "cart.jsp"; }, 600);
}

function showToast(msg) {
    const toast = document.createElement("div");
    toast.style.cssText = `
        position:fixed; bottom:30px; right:30px; z-index:9999;
        background:rgba(0,240,255,0.15); backdrop-filter:blur(15px);
        border:1px solid #00f0ff; color:white;
        padding:15px 25px; border-radius:12px;
        box-shadow:0 10px 30px rgba(0,0,0,0.5);
    `;
    toast.innerHTML = `✔ ${msg}`;
    document.body.appendChild(toast);
    setTimeout(() => { toast.remove(); }, 2500);
}


// ══════════════════════════════════════════════════════════════════
// 9. BỘ LỌC SẢN PHẨM
// ══════════════════════════════════════════════════════════════════
function filterByCategory(category, sectionId) {
    const section = document.getElementById(sectionId);
    if (!section) return;

    const filterButtons = section.querySelectorAll('.filter-item, .category-item');
    const products      = section.querySelectorAll('.product-item');

    filterButtons.forEach(btn => {
        const btnAction = btn.getAttribute('onclick') || "";
        const icon      = btn.querySelector('i');
        if (btnAction.includes(`'${category}'`)) {
            btn.style.background  = "linear-gradient(135deg, #00f0ff, #0072ff)";
            btn.style.color       = "#ffffff";
            btn.style.borderColor = "#00f0ff";
            btn.style.boxShadow   = "0 0 20px rgba(0,240,255,0.8)";
            btn.style.transform   = "translateY(-3px) scale(1.05)";
            btn.style.fontWeight  = "800";
            btn.classList.add('active');
            if (icon) { icon.style.color = "#ffffff"; icon.style.textShadow = "0 0 10px #fff"; }
        } else {
            btn.style.background  = "";
            btn.style.color       = "";
            btn.style.borderColor = "";
            btn.style.boxShadow   = "";
            btn.style.transform   = "";
            btn.style.fontWeight  = "";
            btn.classList.remove('active');
            if (icon) { icon.style.color = ""; icon.style.textShadow = ""; }
        }
    });

    products.forEach(product => {
        const productCat = product.getAttribute('data-category');
        if (category === 'all' || productCat === category) {
            product.style.display   = "block";
            product.style.animation = "fadeInUp 0.4s ease forwards";
        } else {
            product.style.display = "none";
        }
    });
}

const _style = document.createElement('style');
_style.innerHTML = `
    @keyframes fadeInUp {
        from { opacity:0; transform:translateY(20px); }
        to   { opacity:1; transform:translateY(0); }
    }
    .category-item { transition:all 0.3s ease; }
    .category-item:hover { transform:scale(1.05); }
`;
document.head.appendChild(_style);


// ══════════════════════════════════════════════════════════════════
// 10. POPUP ĐỌC THÊM BLOG
// ══════════════════════════════════════════════════════════════════
function openBlog(title, content, img) {
    document.getElementById("modalBlogTitle").innerText      = title;
    document.getElementById("modalBlogBody").innerHTML       = content;
    document.getElementById("modalBlogImg").src              = img;
    document.getElementById("blogModal").style.display       = "block";
    document.getElementById("blogModal").scrollTop           = 0;
    document.body.style.overflow                             = "hidden";
}

function closeBlog() {
    document.getElementById("blogModal").style.display = "none";
    document.body.style.overflow = "auto";
}

window.onclick = function (event) {
    if (event.target == document.getElementById("blogModal")) closeBlog();
};


// ══════════════════════════════════════════════════════════════════
// 11. CHATBOT
// ══════════════════════════════════════════════════════════════════
(function () {
    function now() {
        const d = new Date();
        return ('0' + d.getHours()).slice(-2) + ':' + ('0' + d.getMinutes()).slice(-2);
    }

    window.lmToggle = function () {
        const p     = document.getElementById('lm-popup');
        const badge = document.getElementById('lm-badge');
        const icon  = document.getElementById('lm-fab-icon');
        const open  = p.classList.toggle('lm-open');
        icon.textContent = open ? '✕' : '✦';
        if (badge) badge.style.display = 'none';
    };

    window.lmCat = function (el, key) {
        document.querySelectorAll('.lm-cp').forEach(p => p.classList.remove('lm-active'));
        el.classList.add('lm-active');
        document.getElementById('lm-txt').value = el.textContent.trim();
        lmSend();
    };

    window.lmSug = function (el) {
        const txt = el.textContent.replace(/^[^\wàáảãạăắặẳẵằâấầẩẫậèéẹẻẽêếềệểễìíịỉĩòóọỏõôốồổỗộơớờởỡợùúụủũưứừửữựỳýỵỷỹđ]/gi, '').trim();
        document.getElementById('lm-txt').value = txt;
        lmSend();
    };

    window.lmSend = function () {
        const inp = document.getElementById('lm-txt');
        const txt = inp.value.trim();
        if (!txt) return;

        appendUser(txt);
        inp.value = '';

        const sugs = document.getElementById('lm-sugs');
        if (sugs) sugs.style.display = 'none';

        const typingId = 'lmt' + Math.random().toString(36).slice(2);
        showTyping(typingId);

        fetch('/Vennshop/VennAIController?message=' + encodeURIComponent(txt))
            .then(res => res.json())
            .then(data => {
                setTimeout(() => {
                    removeTyping(typingId);
                    const replyMsg  = data.reply || "Ní ơi, đợi xíu hệ thống đang quét dữ liệu nhé...";
                    let productData = null;
                    if (data.action === "show_products" && data.suggestions) {
                        const p = data.suggestions.split('|');
                        if (p.length >= 3) {
                            productData = { id: p[0], name: p[1], price: p[2], img: p[3] || "" };
                        }
                    }
                    addBot(replyMsg, productData);
                }, 1000);
            })
            .catch(() => {
                setTimeout(() => {
                    removeTyping(typingId);
                    addBot("Hệ thống đang bận, ní đợi xíu nhé! 🛠️", null);
                }, 1000);
            });
    };

    function appendUser(txt) {
        const msgs = document.getElementById('lm-msgs');
        const d    = document.createElement('div');
        d.className = 'lm-msg lm-user';
        d.innerHTML = '<div class="lm-mav">👤</div>'
            + '<div class="lm-bw"><div class="lm-bbl">' + txt + '</div>'
            + '<span class="lm-time">' + now() + '</span></div>';
        msgs.appendChild(d);
        msgs.scrollTop = msgs.scrollHeight;
    }

    function addBot(txt, product) {
        const msgs = document.getElementById('lm-msgs');
        const d    = document.createElement('div');
        d.className = 'lm-msg lm-bot';
        let pc = '';
        if (product && product.id) {
            const rawImg    = product.img || "";
            const imgPath   = rawImg.startsWith('http') || rawImg.startsWith('/')
                ? rawImg
                : rawImg.startsWith('images/')
                    ? rawImg
                    : 'images/' + rawImg;
            const productId = parseInt(product.id, 10);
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

    function showTyping(id) {
        const msgs = document.getElementById('lm-msgs');
        const d    = document.createElement('div');
        d.id = id; d.className = 'lm-msg lm-bot';
        d.innerHTML = '<div class="lm-mav">✦</div>'
            + '<div class="lm-bw"><div class="lm-bbl lm-typing"><span></span><span></span><span></span></div></div>';
        msgs.appendChild(d);
        msgs.scrollTop = msgs.scrollHeight;
    }

    function removeTyping(id) {
        const e = document.getElementById(id);
        if (e) e.remove();
    }
})();