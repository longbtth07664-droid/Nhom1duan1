package util;

import entity.ChiTietCombo;
import java.util.*;

/** Chênh lệch nguyên liệu của toàn bộ combo còn tồn; không tính lại combo đã bán. */
public final class DieuChinhKhoCombo {
    private DieuChinhKhoCombo() {}
    public static Map<Integer,Integer> chenhLech(List<ChiTietCombo> previous,List<ChiTietCombo> next,int stock,int added) {
        long total=(long)stock+added;
        if(stock<0 || added<0 || total>Integer.MAX_VALUE)throw new IllegalArgumentException("Số lượng combo vượt giới hạn.");
        Map<Integer,Long> delta=new TreeMap<>();
        for(ChiTietCombo ct:previous)delta.merge(ct.getMaSP(),-(long)ct.getSoLuong()*stock,Long::sum);
        for(ChiTietCombo ct:next){
            if(ct.getSoLuong()<1)throw new IllegalArgumentException("Số lượng sản phẩm phải từ 1.");
            delta.merge(ct.getMaSP(),(long)ct.getSoLuong()*total,Long::sum);
        }
        Map<Integer,Integer> result=new LinkedHashMap<>();
        delta.forEach((id,n)->{
            if(n>Integer.MAX_VALUE || n< -Integer.MAX_VALUE)throw new IllegalArgumentException("Số lượng nguyên liệu vượt giới hạn.");
            if(n!=0)result.put(id,n.intValue());
        });
        return result;
    }
    public static Map<Integer,Integer> canThem(Map<Integer,Integer> delta){
        Map<Integer,Integer> result=new LinkedHashMap<>();
        delta.forEach((id,n)->{if(n>0)result.put(id,n);});
        return result;
    }
}
