/* ============================================================================
 * FILE: assets/js/ban-ve.js
 * MỤC ĐÍCH: Xử lý logic chọn ghế, tính tiền realtime, chọn combo & sản phẩm bán lẻ
 * ============================================================================ */

const POS_STATE = {
    selectedSeats: [],  // [{ maGhe, tenGhe, loaiGhe, gia }]
    selectedCombos: {}, // { [itemKey]: { itemKey, maCombo, maSP, tenCombo, gia, soLuong, isProduct } }
    basePrice: 0
};

document.addEventListener('DOMContentLoaded', function () {
    const cartEl = document.getElementById('posMiniCart');
    if (cartEl && cartEl.dataset.basePrice) {
        POS_STATE.basePrice = parseFloat(cartEl.dataset.basePrice) || 0;
    }

    // Xóa cờ đã thanh toán cũ khi quay lại quy trình bán vé
    sessionStorage.removeItem('pos_is_paid');

    // Nếu quay về bước 1 hoặc đổi sang suất chiếu khác -> xóa ghế & nháp thanh toán cũ để không bị dính suất trước
    const urlParams = new URLSearchParams(window.location.search);
    const currentMaSuat = urlParams.get('maSuat') || '';
    const savedMaSuat = sessionStorage.getItem('pos_ma_suat') || '';
    if (!currentMaSuat || (savedMaSuat && savedMaSuat !== currentMaSuat)) {
        sessionStorage.removeItem('pos_selected_seats');
        sessionStorage.removeItem('pos_checkout_draft');
        sessionStorage.removeItem('pos_fnb_search');
    }
    if (currentMaSuat) {
        sessionStorage.setItem('pos_ma_suat', currentMaSuat);
    } else {
        sessionStorage.removeItem('pos_ma_suat');
    }

    // Lưu URL trang POS đang thao tác để giữ nguyên trang khi thoát ra và quay lại
    sessionStorage.setItem('pos_active_url', window.location.pathname + window.location.search);

    initStoredState();
    renderCart();

    // Khôi phục từ khóa tìm kiếm F&B nếu đang ở bước 3
    const fnbSearchEl = document.getElementById('fnbSearchInput');
    if (fnbSearchEl) {
        const savedSearch = sessionStorage.getItem('pos_fnb_search');
        if (savedSearch) {
            fnbSearchEl.value = savedSearch;
            searchFnbItems(savedSearch);
        }
    }

    // Bảo vệ bước 3: Nếu vào bước 3 có suất chiếu mà chưa chọn ghế -> quay lại bước 2.
    // Nếu đang ở chế độ mua bắp nước lẻ (fnbOnly=1 hoặc không có maSuat) -> cho phép chọn F&B độc lập!
    const isFnbOnlyMode = urlParams.get('fnbOnly') === '1' || (urlParams.get('step') === '3' && !currentMaSuat);
    if (window.location.search.includes('step=3') && !isFnbOnlyMode) {
        const storedSeats = sessionStorage.getItem('pos_selected_seats');
        if (!storedSeats || JSON.parse(storedSeats).length === 0) {
            alert('⚠️ Quý khách/Thu ngân chưa chọn ghế ngồi! Vui lòng chọn ghế trước khi chọn bắp nước.');
            goToStep(2);
        }
    }
});

/**
 * 1. Chuyển bước trong quy trình POS
 */
function goToStep(step) {
    const params = new URLSearchParams(window.location.search);
    params.set('step', step);
    window.location.href = window.location.pathname + '?' + params.toString();
}

/**
 * Kiểm tra bắt buộc phải chọn ghế và kiểm tra ghế/combo còn hợp lệ trước khi sang bước tiếp theo
 */
function kiemTraGheVaChuyenBuoc(nextUrl, checkCombo) {
    if (!POS_STATE.selectedSeats || POS_STATE.selectedSeats.length === 0) {
        alert('⚠️ Vui lòng click chọn ít nhất 1 ghế ngồi trên sơ đồ trước khi tiếp tục!');
        return false;
    }

    const params = new URLSearchParams(window.location.search);
    let maSuat = params.get('maSuat');
    if (!maSuat && nextUrl) {
        try {
            maSuat = new URL(nextUrl, window.location.origin).searchParams.get('maSuat');
        } catch (e) {}
    }

    if (!maSuat) {
        window.location.href = nextUrl;
        return true;
    }

    const seatIds = POS_STATE.selectedSeats.map(s => s.maGhe).join(',');
    const ctx = window.location.pathname.replace(/\/ban-ve.*$/, '');
    let checkUrl = ctx + '/ban-ve?action=checkSeats&maSuat=' + encodeURIComponent(maSuat) + '&seatIds=' + encodeURIComponent(seatIds);

    if (checkCombo && POS_STATE.selectedCombos) {
        const comboList = Object.values(POS_STATE.selectedCombos)
            .filter(c => c && c.soLuong > 0)
            .map(c => (c.isProduct ? ('s_' + c.maSP) : ('c_' + c.maCombo)) + ':' + c.soLuong + ':' + c.gia)
            .join(',');
        if (comboList) {
            checkUrl += '&comboItems=' + encodeURIComponent(comboList);
        }
    }

    fetch(checkUrl)
        .then(r => r.json())
        .then(data => {
            if (data && data.ok === false) {
                alert('⚠️ ' + data.message);
                const reloadParams = new URLSearchParams(window.location.search);
                reloadParams.set('maSuat', maSuat);
                if (data.comboError) {
                    sessionStorage.removeItem('pos_selected_combos');
                    reloadParams.set('step', '3');
                } else {
                    sessionStorage.removeItem('pos_selected_seats');
                    reloadParams.set('step', '2');
                }
                window.location.href = ctx + '/ban-ve?' + reloadParams.toString();
            } else {
                window.location.href = nextUrl;
            }
        })
        .catch(() => {
            window.location.href = nextUrl;
        });

    return false;
}

function proceedToCombo(nextUrl) {
    return kiemTraGheVaChuyenBuoc(nextUrl, false);
}

function proceedToCheckout(nextUrl) {
    return kiemTraGheVaChuyenBuoc(nextUrl, true);
}

function proceedToFnbCheckout(nextUrl) {
    const comboList = Object.values(POS_STATE.selectedCombos || {})
        .filter(c => c && c.soLuong > 0);
    if (comboList.length === 0) {
        alert('⚠️ Vui lòng chọn ít nhất 1 món bắp nước hoặc combo trước khi thanh toán!');
        return false;
    }

    const comboItems = comboList
        .map(c => (c.isProduct ? ('s_' + c.maSP) : ('c_' + c.maCombo)) + ':' + c.soLuong + ':' + c.gia)
        .join(',');
    const ctx = window.location.pathname.replace(/\/ban-ve.*$/, '');
    const checkUrl = ctx + '/ban-ve?action=checkSeats&comboItems=' + encodeURIComponent(comboItems);

    fetch(checkUrl)
        .then(r => r.json())
        .then(data => {
            if (data && data.ok === false) {
                alert('⚠️ ' + data.message);
                sessionStorage.removeItem('pos_selected_combos');
                window.location.reload();
            } else {
                window.location.href = nextUrl;
            }
        })
        .catch(() => {
            window.location.href = nextUrl;
        });
    return false;
}

/**
 * 2. Xử lý click chọn / hủy chọn ghế ngồi
 */
function toggleSeat(seatEl) {
    if (seatEl.classList.contains('sold') || seatEl.classList.contains('disabled')) {
        return;
    }

    const maGhe = seatEl.dataset.maghe;
    const tenGhe = seatEl.dataset.tenghe;
    const loaiGhe = seatEl.dataset.loaighe;
    const gia = parseFloat(seatEl.dataset.gia) || 0;

    const existingIndex = POS_STATE.selectedSeats.findIndex(s => s.maGhe === maGhe);

    if (existingIndex >= 0) {
        POS_STATE.selectedSeats.splice(existingIndex, 1);
        seatEl.classList.remove('selected');
    } else {
        POS_STATE.selectedSeats.push({ maGhe, tenGhe, loaiGhe, gia });
        seatEl.classList.add('selected');
    }

    sessionStorage.setItem('pos_selected_seats', JSON.stringify(POS_STATE.selectedSeats));
    renderCart();
}

/**
 * 3. Xử lý tăng / giảm số lượng Combo & Sản phẩm bán lẻ dùng chung
 */
function changeItemQty(key, id, ten, gia, isProduct, delta, maxStock) {
    const curQty = POS_STATE.selectedCombos[key] ? POS_STATE.selectedCombos[key].soLuong : 0;
    if (delta > 0 && typeof maxStock === 'number' && !isNaN(maxStock)) {
        if (maxStock <= 0) {
            alert((isProduct ? 'Sản phẩm "' : 'Combo "') + ten + '" hiện đã hết hàng trong kho!');
            return;
        }
        if (curQty + delta > maxStock) {
            alert((isProduct ? 'Sản phẩm "' : 'Combo "') + ten + '" chỉ còn ' + maxStock + ' trong kho!');
            return;
        }
    }

    if (!POS_STATE.selectedCombos[key]) {
        POS_STATE.selectedCombos[key] = {
            itemKey: key,
            maCombo: isProduct ? null : parseInt(id),
            maSP: isProduct ? parseInt(id) : null,
            tenCombo: ten,
            gia: parseFloat(gia) || 0,
            soLuong: 0,
            isProduct: !!isProduct
        };
    }

    POS_STATE.selectedCombos[key].soLuong += delta;

    if (POS_STATE.selectedCombos[key].soLuong <= 0) {
        delete POS_STATE.selectedCombos[key];
    }

    updateItemCounterUI(key);
    sessionStorage.setItem('pos_selected_combos', JSON.stringify(POS_STATE.selectedCombos));
    renderCart();
}

function updateItemCounterUI(key) {
    const qty = POS_STATE.selectedCombos[key] ? POS_STATE.selectedCombos[key].soLuong : 0;
    const el = document.getElementById('item-qty-' + key);
    if (el) el.textContent = qty;

    if (key.startsWith('combo_')) {
        const legacyEl = document.getElementById('combo-qty-' + key.replace('combo_', ''));
        if (legacyEl) legacyEl.textContent = qty;
    }

    // Cập nhật hiển thị tồn kho tạm thời trên giao diện (chỉ trừ thật khi bấm thanh toán)
    const stockBadge = document.getElementById('stock-badge-' + key);
    const plusBtn = document.getElementById('btn-plus-' + key);
    if (stockBadge) {
        const maxStock = parseInt(stockBadge.getAttribute('data-max') || '0', 10);
        const prefix = stockBadge.getAttribute('data-prefix') || '';
        const tempLeft = Math.max(0, maxStock - qty);

        if (maxStock <= 0) {
            stockBadge.textContent = 'Hết hàng';
            stockBadge.style.background = '#fee2e2';
            stockBadge.style.color = '#dc2626';
        } else if (qty === 0) {
            stockBadge.textContent = prefix + 'Còn ' + maxStock;
            stockBadge.style.background = '';
            stockBadge.style.color = '';
        } else if (tempLeft === 0) {
            stockBadge.textContent = 'Hết tạm (giữ ' + qty + ')';
            stockBadge.style.background = '#fee2e2';
            stockBadge.style.color = '#dc2626';
        } else {
            stockBadge.textContent = 'Tạm còn ' + tempLeft + ' (giữ ' + qty + ')';
            stockBadge.style.background = '#fef3c7';
            stockBadge.style.color = '#b45309';
        }

        if (plusBtn) {
            const disablePlus = (maxStock <= 0 || tempLeft <= 0);
            plusBtn.disabled = disablePlus;
            plusBtn.style.opacity = disablePlus ? '0.4' : '';
            plusBtn.style.cursor = disablePlus ? 'not-allowed' : '';
        }
    }
}

/**
 * Tăng / giảm gói Combo
 */
function changeComboQty(maCombo, tenCombo, gia, delta, maxStock) {
    changeItemQty('combo_' + maCombo, maCombo, tenCombo, gia, false, delta, maxStock);
}

/**
 * Tăng / giảm sản phẩm bán lẻ (Bắp / Nước ngọt / Đồ ăn vặt)
 */
function changeSanPhamQty(maSP, tenSP, gia, delta, maxStock) {
    changeItemQty('sp_' + maSP, maSP, tenSP, gia, true, delta, maxStock);
}

/**
 * Tìm kiếm nhanh combo & sản phẩm bán lẻ theo từ khóa
 */
function searchFnbItems(query) {
    try {
        sessionStorage.setItem('pos_fnb_search', query || '');
    } catch (e) {}
    const q = (query || '').toLowerCase().trim();
    const cards = document.querySelectorAll('.combo-card[data-search]');
    let countComboVisible = 0;
    let countSpVisible = 0;

    cards.forEach(card => {
        const searchText = (card.getAttribute('data-search') || '').toLowerCase();
        const matches = !q || searchText.includes(q);
        card.style.display = matches ? '' : 'none';

        if (matches) {
            if (card.classList.contains('is-combo-item')) countComboVisible++;
            if (card.classList.contains('is-sp-item')) countSpVisible++;
        }
    });

    // Ẩn/hiện tiêu đề mục nếu không có kết quả phù hợp
    const secCombos = document.getElementById('sectionCombos');
    const secProducts = document.getElementById('sectionProducts');
    const noResultMsg = document.getElementById('fnbNoResultMsg');

    if (secCombos) {
        secCombos.style.display = (countComboVisible > 0 || !q) ? 'block' : 'none';
    }
    if (secProducts) {
        secProducts.style.display = (countSpVisible > 0 || !q) ? 'block' : 'none';
    }
    if (noResultMsg) {
        noResultMsg.style.display = (q && countComboVisible === 0 && countSpVisible === 0) ? 'block' : 'none';
    }
}

/**
 * 4. Khôi phục trạng thái từ sessionStorage
 */
function initStoredState() {
    try {
        const storedSeats = sessionStorage.getItem('pos_selected_seats');
        const hasSeatMap = document.querySelectorAll('.pos-seat').length > 0;
        if (storedSeats) {
            const parsedSeats = JSON.parse(storedSeats);
            if (hasSeatMap) {
                POS_STATE.selectedSeats = [];
                parsedSeats.forEach(s => {
                    const el = document.querySelector(`.pos-seat[data-maghe="${s.maGhe}"]`);
                    if (el && !el.classList.contains('sold') && !el.classList.contains('disabled')) {
                        el.classList.add('selected');
                        POS_STATE.selectedSeats.push({
                            maGhe: el.dataset.maghe,
                            tenGhe: el.dataset.tenghe,
                            loaiGhe: el.dataset.loaighe,
                            gia: parseFloat(el.dataset.gia) || 0
                        });
                    }
                });
                sessionStorage.setItem('pos_selected_seats', JSON.stringify(POS_STATE.selectedSeats));
            } else {
                POS_STATE.selectedSeats = parsedSeats;
            }
        }

        const storedCombos = sessionStorage.getItem('pos_selected_combos');
        if (storedCombos) {
            const parsed = JSON.parse(storedCombos);
            const isFnbStep = !!(document.getElementById('sectionCombos') || document.getElementById('sectionProducts'));
            // Chuẩn hóa dữ liệu cũ nếu lưu theo maCombo trực tiếp
            Object.keys(parsed).forEach(k => {
                const item = parsed[k];
                const key = item.itemKey || (k.startsWith('combo_') || k.startsWith('sp_') ? k : ('combo_' + (item.maCombo || k)));

                // Nếu đang ở bước 3 và món này không còn trên giao diện (đã hết hàng / ngừng bán) -> loại khỏi giỏ
                if (isFnbStep && !document.getElementById('stock-badge-' + key)) {
                    return;
                }

                let qty = parseInt(item.soLuong) || 0;
                if (isFnbStep) {
                    const badge = document.getElementById('stock-badge-' + key);
                    const maxStock = badge ? (parseInt(badge.getAttribute('data-max') || '0', 10) || 0) : 0;
                    if (maxStock <= 0) return;
                    if (qty > maxStock) qty = maxStock;
                }
                if (qty <= 0) return;

                POS_STATE.selectedCombos[key] = {
                    itemKey: key,
                    maCombo: item.maCombo !== undefined ? item.maCombo : (!item.isProduct ? parseInt(k) : null),
                    maSP: item.maSP !== undefined ? item.maSP : (item.isProduct ? parseInt(k) : null),
                    tenCombo: item.tenCombo || item.ten || '',
                    gia: parseFloat(item.gia) || 0,
                    soLuong: qty,
                    isProduct: !!item.isProduct
                };
                updateItemCounterUI(key);
            });
            if (isFnbStep) {
                sessionStorage.setItem('pos_selected_combos', JSON.stringify(POS_STATE.selectedCombos));
            }
        }
    } catch (e) {
        console.error('Lỗi khôi phục trạng thái giỏ vé:', e);
    }
}

/**
 * 5. Cập nhật giao diện Chi tiết hóa đơn bên phải (Real-time Mini Cart)
 */
function renderCart() {
    const seatNamesText = document.getElementById('cartSeatNamesText');
    const seatCountLabel = document.getElementById('cartSeatCountLabel');
    const seatTotalText = document.getElementById('cartSeatTotalText');
    const combosListEl = document.getElementById('cartCombosList');
    const totalAmountEl = document.getElementById('cartTotalAmount');

    let totalTienVe = 0;
    let totalTienCombo = 0;

    // A. Cập nhật ghế đã chọn
    if (seatNamesText && seatTotalText) {
        if (POS_STATE.selectedSeats.length === 0) {
            seatNamesText.textContent = 'Chưa chọn';
            seatNamesText.classList.remove('text-pink');
            if (seatCountLabel) seatCountLabel.textContent = 'Tiền vé (0 vé):';
            seatTotalText.textContent = '0 đ';
        } else {
            const names = POS_STATE.selectedSeats.map(s => s.tenGhe).join(', ');
            seatNamesText.textContent = names;
            seatNamesText.classList.add('text-pink');

            POS_STATE.selectedSeats.forEach(s => totalTienVe += s.gia);
            if (seatCountLabel) {
                seatCountLabel.textContent = `Tiền vé (${POS_STATE.selectedSeats.length} vé):`;
            }
            seatTotalText.textContent = formatVND(totalTienVe);
        }
    }

    // B. Cập nhật Combo & Sản phẩm lẻ đã chọn
    if (combosListEl) {
        const itemKeys = Object.keys(POS_STATE.selectedCombos);
        if (itemKeys.length === 0) {
            combosListEl.innerHTML = '<div style="color:#94a3b8; font-size:12px; font-style:italic;">Chưa chọn bắp nước / combo</div>';
        } else {
            let html = '';
            itemKeys.forEach(k => {
                const c = POS_STATE.selectedCombos[k];
                const subTotal = c.gia * c.soLuong;
                totalTienCombo += subTotal;
                const badge = c.isProduct
                    ? '<span style="font-size:10px; background:#e0f2fe; color:#0369a1; padding:1px 5px; border-radius:4px; margin-right:4px; font-weight:600;">Lẻ</span>'
                    : '<span style="font-size:10px; background:#fce7f3; color:#db2777; padding:1px 5px; border-radius:4px; margin-right:4px; font-weight:600;">Combo</span>';
                html += `
                    <div class="cart-line-row">
                        <span class="label-light"><strong>${c.soLuong}x</strong> ${badge}${c.tenCombo}:</span>
                        <span class="value-bold">${formatVND(subTotal)}</span>
                    </div>
                `;
            });
            combosListEl.innerHTML = html;
        }
    }

    // C. Tổng thanh toán
    const grandTotal = totalTienVe + totalTienCombo;
    if (totalAmountEl) {
        totalAmountEl.textContent = formatVND(grandTotal);
    }

    // D. Nút chuyển tiếp sang bước 3 (Kiểm tra ghế) & nút thanh toán F&B độc lập
    const hasSeats = POS_STATE.selectedSeats && POS_STATE.selectedSeats.length > 0;
    const hasCombos = Object.values(POS_STATE.selectedCombos || {}).some(c => c && c.soLuong > 0);
    const btnStep2Combo = document.getElementById('btnContinueToCombo');
    const btnCartCombo = document.getElementById('btnCartProceedToCombo');
    const btnFnbCheckout = document.getElementById('btnCartProceedFnbCheckout');

    [btnStep2Combo, btnCartCombo].forEach(btn => {
        if (btn) {
            if (!hasSeats) {
                btn.classList.add('disabled-btn');
                btn.style.opacity = '0.55';
                btn.style.cursor = 'not-allowed';
                btn.title = 'Vui lòng chọn ít nhất 1 ghế ngồi trên sơ đồ để tiếp tục';
            } else {
                btn.classList.remove('disabled-btn');
                btn.style.opacity = '1';
                btn.style.cursor = 'pointer';
                btn.title = '';
            }
        }
    });

    if (btnFnbCheckout) {
        if (!hasCombos) {
            btnFnbCheckout.classList.add('disabled-btn');
            btnFnbCheckout.style.opacity = '0.55';
            btnFnbCheckout.style.cursor = 'not-allowed';
            btnFnbCheckout.title = 'Vui lòng chọn ít nhất 1 món bắp nước / combo';
        } else {
            btnFnbCheckout.classList.remove('disabled-btn');
            btnFnbCheckout.style.opacity = '1';
            btnFnbCheckout.style.cursor = 'pointer';
            btnFnbCheckout.title = '';
        }
    }
}

function formatVND(number) {
    return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(number);
}

function resetBooking(contextPath, selectedNgay) {
    if (confirm('Làm mới đơn và bắt đầu giao dịch bán vé mới?')) {
        sessionStorage.removeItem('pos_active_url');
        sessionStorage.removeItem('pos_ma_suat');
        sessionStorage.removeItem('pos_selected_seats');
        sessionStorage.removeItem('pos_selected_combos');
        sessionStorage.removeItem('pos_fnb_search');
        sessionStorage.removeItem('pos_checkout_draft');
        sessionStorage.removeItem('pos_is_paid');
        window.location.href = contextPath + '/ban-ve?ngayChieu=' + encodeURIComponent(selectedNgay || '');
    }
}
