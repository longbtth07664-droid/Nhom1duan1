import util.GiuChoCombo;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;
public class ComboReservationCheck {
    static void check(boolean ok,String message){if(!ok)throw new AssertionError(message);}
    static void rejected(Runnable action){try{action.run();throw new AssertionError("Expected shortage");}catch(IllegalArgumentException expected){}}
    public static void main(String[] args)throws Exception{
        AtomicLong clock=new AtomicLong();
        GiuChoCombo service=new GiuChoCombo(clock::get,120000);
        Map<Integer,Integer> physical=new HashMap<>(Map.of(1,10,2,10));
        service.reserve("session:tab1",()->physical,Map.of(1,1,2,1));
        check(service.snapshot(()->physical).equals(Map.of(1,9,2,9)),"Before save, both products 10 -> 9");
        check(physical.equals(Map.of(1,10,2,10)),"Draft must not change physical stock");
        service.reserve("session:tab1",()->physical,Map.of(1,1,2,1));
        check(service.snapshot(()->physical).get(1)==9,"Heartbeat idempotent");
        service.reserve("session:tab2",()->physical,Map.of(1,9));
        rejected(()->service.reserve("session:tab3",()->physical,Map.of(1,1)));
        check(service.own("otherSession").isEmpty(),"Session isolation");
        service.release("session:tab2");
        service.reserve("session:tab1",()->physical,Map.of(1,2));
        check(service.snapshot(()->physical).equals(Map.of(1,8,2,10)),"Change count and uncheck restore stock");
        try {service.save("session:tab1",()->physical,Map.of(1,2),()->{throw new IllegalArgumentException("SQL rollback");});}catch(IllegalArgumentException expected){}
        check(service.snapshot(()->physical).get(1)==8,"Failed save keeps original reservation");
        service.save("session:tab1",()->physical,Map.of(1,2),()->{physical.put(1,8);return true;});
        check(service.snapshot(()->physical).get(1)==8 && service.own("session").isEmpty(),"Successful save consumes once");
        rejected(()->service.save("session:tab1",()->physical,Map.of(1,2),()->{throw new AssertionError("Duplicate must not commit");}));
        service.reserve("session:abandoned",()->physical,Map.of(2,4));
        clock.set(120000);
        check(service.snapshot(()->physical).get(2)==10,"Expired draft releases stock");
        service.reserve("late:tab",()->physical,Map.of(2,1),1);
        service.release("late:tab",3);
        service.reserve("late:tab",()->physical,Map.of(2,1),2);
        check(service.snapshot(()->physical).get(2)==10,"Late request cannot resurrect canceled draft");
        AtomicInteger wins=new AtomicInteger();CountDownLatch start=new CountDownLatch(1);
        List<Thread> threads=new ArrayList<>();
        for(int i=0;i<2;i++){final String key="race:"+i;Thread t=new Thread(()->{try{start.await();service.reserve(key,()->Map.of(1,1),Map.of(1,1));wins.incrementAndGet();}catch(IllegalArgumentException expected){}catch(Exception e){throw new RuntimeException(e);}});threads.add(t);t.start();}
        start.countDown();for(Thread t:threads)t.join();
        check(wins.get()==1,"Only one tab reserves last unit");
        System.out.println("PASS: pre-save 10 -> 9, quantity changes, uncheck, cancel, expiry, concurrency, session isolation, save once, save failure.");
    }
}
