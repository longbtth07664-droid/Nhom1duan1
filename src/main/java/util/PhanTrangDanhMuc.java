package util;

import jakarta.servlet.http.HttpServletRequest;
import java.util.List;

public final class PhanTrangDanhMuc {
    private static final int PAGE_SIZE = 10;

    private PhanTrangDanhMuc() {}

    public static <T> void apply(HttpServletRequest req, String attribute, List<T> items) {
        int total = items.size();
        int pages = Math.max(1, (int) Math.ceil((double) total / PAGE_SIZE));
        int page = 1;
        try {
            page = Integer.parseInt(req.getParameter("page"));
        } catch (NumberFormatException ignored) {
            // Tham số trống hoặc sai định dạng trở về trang đầu.
        }
        page = Math.max(1, Math.min(page, pages));
        int start = (page - 1) * PAGE_SIZE;
        req.setAttribute(attribute, items.subList(start, Math.min(start + PAGE_SIZE, total)));
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", pages);
        req.setAttribute("totalItems", total);
        req.setAttribute("startIndex", start);
    }
}
