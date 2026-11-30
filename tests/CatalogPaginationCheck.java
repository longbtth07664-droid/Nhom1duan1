import jakarta.servlet.http.HttpServletRequest;
import java.lang.reflect.Proxy;
import java.util.*;
import java.util.stream.Collectors;
import java.util.stream.IntStream;
import util.PhanTrangDanhMuc;

public class CatalogPaginationCheck {
    public static void main(String[] args) {
        check(null, 25, 1, 10, 0);
        check("2", 25, 2, 10, 10);
        check("999", 25, 3, 5, 20);
        check("-2", 25, 1, 10, 0);
        check("abc", 25, 1, 10, 0);
        check("999999999999999999", 25, 1, 10, 0);
        check("2", 0, 1, 0, 0);
        check("3", 20, 2, 10, 10);
        System.out.println("PASS: pagination boundaries, invalid pages, empty results and row offsets.");
    }

    private static void check(String page, int total, int expectedPage, int count, int offset) {
        Map<String, Object> attributes = new HashMap<>();
        HttpServletRequest request = (HttpServletRequest) Proxy.newProxyInstance(
            CatalogPaginationCheck.class.getClassLoader(), new Class<?>[]{HttpServletRequest.class},
            (proxy, method, args) -> {
                if (method.getName().equals("getParameter")) return page;
                if (method.getName().equals("setAttribute")) attributes.put((String) args[0], args[1]);
                return null;
            });
        List<Integer> items = IntStream.range(0, total).boxed().collect(Collectors.toList());
        PhanTrangDanhMuc.apply(request, "items", items);
        List<?> result = (List<?>) attributes.get("items");
        if (!attributes.get("currentPage").equals(expectedPage)
                || !attributes.get("totalItems").equals(total)
                || !attributes.get("totalPages").equals(Math.max(1, (total + 9) / 10))
                || !attributes.get("startIndex").equals(offset)
                || result.size() != count
                || (count > 0 && !result.get(0).equals(offset))) {
            throw new AssertionError("Unexpected pagination for page=" + page + ", total=" + total);
        }
    }
}
