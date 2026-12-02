package util;

import java.util.*;
import java.util.function.LongSupplier;
import java.util.function.Supplier;

/** Giữ chỗ bản nháp trong một Tomcat; không sửa tồn vật lý trước khi lưu.
 * Khởi động lại giải phóng bản nháp, không mất nguyên liệu.
 */
public final class GiuChoCombo {
    public static final GiuChoCombo INSTANCE = new GiuChoCombo(System::currentTimeMillis, 120_000);
    private final LongSupplier clock;
    private final long ttl;
    private final Map<String, Hold> holds = new HashMap<>();
    private static final class Hold {
        final Map<Integer,Integer> items;
        final long expires;
        final long revision;
        Hold(Map<Integer,Integer> items,long expires,long revision) { this.items=new HashMap<>(items);this.expires=expires;this.revision=revision; }
    }
    public GiuChoCombo(LongSupplier clock,long ttl) { this.clock=clock;this.ttl=ttl; }
    private void clean() { holds.values().removeIf(h -> h.expires<=clock.getAsLong()); }
    public synchronized Map<Integer,Integer> available(Map<Integer,Integer> stock,String except) {
        clean();
        Map<Integer,Integer> result=new LinkedHashMap<>(stock);
        holds.forEach((key,h)-> { if(!key.equals(except)) h.items.forEach((id,n)->
            result.computeIfPresent(id,(k,value)->Math.max(0,value-n))); });
        return result;
    }
    public synchronized Map<Integer,Integer> snapshot(Supplier<Map<Integer,Integer>> stock) {
        return available(stock.get(),null);
    }
    private void check(String key,Map<Integer,Integer> stock,Map<Integer,Integer> items) {
        Map<Integer,Integer> free=available(stock,key);
        items.forEach((id,n)-> {
            if(n==null || n<1 || n>free.getOrDefault(id,0))
                throw new IllegalArgumentException("Sản phẩm "+id+" không đủ tồn khả dụng. Hãy giảm số lượng hoặc hủy bản nháp khác.");
        });
    }
    public synchronized void reserve(String key,Supplier<Map<Integer,Integer>> stock,Map<Integer,Integer> items) {
        reserve(key,stock,items,System.nanoTime());
    }
    public synchronized void reserve(String key,Supplier<Map<Integer,Integer>> stock,Map<Integer,Integer> items,long revision) {
        clean();
        if(holds.containsKey(key) && holds.get(key).revision>=revision)return;
        check(key,stock.get(),items);
        if(!holds.containsKey(key) && holds.size()>=2000) throw new IllegalArgumentException("Có quá nhiều bản nháp đang mở.");
        holds.put(key,new Hold(items,clock.getAsLong()+ttl,revision));
    }
    public synchronized void release(String key) { release(key,System.nanoTime()); }
    public synchronized void release(String key,long revision) {
        reserve(key,Collections::emptyMap,Collections.emptyMap(),revision);
    }
    public synchronized Map<String,Map<Integer,Integer>> own(String session) {
        clean();
        Map<String,Map<Integer,Integer>> result=new LinkedHashMap<>();
        holds.forEach((key,h)-> { if(!h.items.isEmpty() && key.startsWith(session+":")) result.put(key.substring(session.length()+1),new HashMap<>(h.items)); });
        return result;
    }
    public synchronized boolean save(String key,Supplier<Map<Integer,Integer>> stock,Map<Integer,Integer> items,Supplier<Boolean> commit) {
        clean();
        if(!key.endsWith(":legacy") && holds.containsKey(key) && holds.get(key).revision==Long.MAX_VALUE)
            throw new IllegalArgumentException("Bản nháp đã kết thúc. Hãy tải lại trang.");
        check(key,stock.get(),items);
        boolean saved=commit.get();
        if(saved) holds.put(key,new Hold(Collections.emptyMap(),clock.getAsLong()+ttl,Long.MAX_VALUE));
        return saved;
    }
}
