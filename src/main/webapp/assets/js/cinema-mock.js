/* ============================================================================
 * FILE: assets/js/cinema-mock.js
 * MỤC ĐÍCH: Xử lý các tương tác giao diện DÙNG CHUNG toàn hệ thống (sidebar & modal).
 * ============================================================================ */

/**
 * Đóng/mở thanh menu bên trái khi xem trên màn hình nhỏ / điện thoại (<= 768px).
 */
function toggleSidebar() {
    const sidebar = document.getElementById('sidebar');
    if (sidebar) {
        sidebar.classList.toggle('open');
    }
}

/**
 * Đóng/mở menu con (dropdown) ở thanh menu bên trái.
 */
function toggleSubmenu(btn) {
    const group = btn.closest('.nav-group');
    if (!group) return;
    group.classList.toggle('open');
}

/**
 * Tự động làm sáng mục đang chọn trên sidebar menu và mở menu con theo URL trang hiện tại.
 */
function initSidebarHighlight() {
    const sidebar = document.getElementById('sidebar');
    if (!sidebar) return;

    const currentPath = window.location.pathname.toLowerCase();

    sidebar.querySelectorAll('.nav-item, .nav-subitem').forEach((el) => el.classList.remove('active'));
    sidebar.querySelectorAll('.nav-group').forEach((group) => group.classList.remove('open'));

    let matchedItem = null;

    if (currentPath.includes('/check-in')) {
        matchedItem = sidebar.querySelector('a[href*="/check-in"]');
    } else if (currentPath.includes('/hoa-don')) {
        matchedItem = sidebar.querySelector('a[href*="/hoa-don"]');
    } else if (currentPath.includes('/thanh-toan') || currentPath.includes('/ban-ve')) {
        matchedItem = sidebar.querySelector('a[href*="/ban-ve"]');
    } else if (currentPath.includes('/the-loai')) {
        matchedItem = sidebar.querySelector('a[href*="/the-loai"]');
    } else if (currentPath.includes('/dinh-dang')) {
        matchedItem = sidebar.querySelector('a[href*="/dinh-dang"]');
    } else if (currentPath.includes('/phim')) {
        matchedItem = sidebar.querySelector('a[href*="/phim"]');
    } else if (currentPath.includes('/phong-chieu')) {
        matchedItem = sidebar.querySelector('a[href*="/phong-chieu"]');
    } else if (currentPath.includes('/ghe')) {
        matchedItem = sidebar.querySelector('a[href*="/ghe"]');
    } else if (currentPath.includes('/suat-chieu')) {
        matchedItem = sidebar.querySelector('a[href*="/suat-chieu"]');
    } else if (currentPath.includes('/quan-ly-san-pham')) {
        matchedItem = sidebar.querySelector('a[href*="/quan-ly-san-pham"]');
    } else if (currentPath.includes('/quan-ly-combo')) {
        matchedItem = sidebar.querySelector('a[href*="/quan-ly-combo"]');
    } else if (currentPath.includes('/khach-hang')) {
        matchedItem = sidebar.querySelector('a[href*="/khach-hang"]');
    } else if (currentPath.includes('/nhan-vien')) {
        matchedItem = sidebar.querySelector('a[href*="/nhan-vien"]');
    } else if (currentPath.includes('/tai-khoan')) {
        matchedItem = sidebar.querySelector('a[href*="/tai-khoan"]');
    } else if (currentPath.includes('/thong-ke') || currentPath.endsWith('/') || currentPath.endsWith('/menuadmin.jsp')) {
        matchedItem = sidebar.querySelector('a[href*="/thong-ke"]') || sidebar.querySelector('a[href*="menuadmin.jsp"]');
    }

    if (matchedItem) {
        matchedItem.classList.add('active');
        const parentGroup = matchedItem.closest('.nav-group');
        if (parentGroup) {
            parentGroup.classList.add('open');
        }
    }
}

/**
 * Hiển thị một cửa sổ pop-up (modal) theo id bằng cách thêm class "open".
 */
function openModal(id) {
    const modal = document.getElementById(id);
    if (modal) {
        modal.classList.add('open');
    }
}

/**
 * Đóng cửa sổ pop-up (modal) theo id bằng cách gỡ class "open".
 */
function closeModal(id) {
    const modal = document.getElementById(id);
    if (modal) {
        modal.classList.remove('open');
        if (id === 'detailPhimModal' && typeof stopDetailMedia === 'function') {
            stopDetailMedia();
        }
    }
}

/**
 * Khởi tạo các sự kiện dùng chung sau khi trang HTML/JSP tải xong:
 * 1. Highlight menu bên trái khi bấm link.
 * 2. Bấm ra ngoài vùng tối của pop-up hoặc bấm phím Esc để đóng pop-up.
 */
function initGlobalUI() {
    initSidebarHighlight();

    const links = document.querySelectorAll('.sidebar-menu a.nav-item, .sidebar-menu a.nav-subitem');
    links.forEach((link) => {
        link.addEventListener('click', (e) => {
            links.forEach((l) => l.classList.remove('active'));
            link.classList.add('active');

            const href = link.getAttribute('href') || '';
            // Nếu đang dở đơn POS (/ban-ve hoặc /thanh-toan) và bấm lại menu Bán vé -> quay đúng trang đang thao tác
            if (/\/ban-ve(\?.*)?$/.test(href) && !href.includes('?')) {
                try {
                    const isPaid = sessionStorage.getItem('pos_is_paid') === 'true';
                    const savedPosUrl = sessionStorage.getItem('pos_active_url');
                    const currentUrl = window.location.pathname + window.location.search;
                    if (!isPaid && savedPosUrl && (savedPosUrl.includes('/ban-ve') || savedPosUrl.includes('/thanh-toan'))) {
                        if (savedPosUrl !== currentUrl) {
                            e.preventDefault();
                            window.location.href = savedPosUrl;
                            return;
                        }
                    }
                } catch (err) {}
            }

            // Khi đăng xuất thì xóa nháp POS của phiên làm việc
            if (href.includes('/logout')) {
                try {
                    sessionStorage.removeItem('pos_active_url');
                    sessionStorage.removeItem('pos_ma_suat');
                    sessionStorage.removeItem('pos_selected_seats');
                    sessionStorage.removeItem('pos_selected_combos');
                    sessionStorage.removeItem('pos_fnb_search');
                    sessionStorage.removeItem('pos_checkout_draft');
                    sessionStorage.removeItem('pos_is_paid');
                } catch (err) {}
            }
        });
    });

    document.querySelectorAll('.modal-backdrop').forEach((backdrop) => {
        backdrop.addEventListener('click', (e) => {
            if (e.target === backdrop) {
                closeModal(backdrop.id);
            }
        });
    });

    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') {
            document.querySelectorAll('.modal-backdrop.open').forEach((m) => closeModal(m.id));
        }
    });
}

document.addEventListener('DOMContentLoaded', initGlobalUI);
