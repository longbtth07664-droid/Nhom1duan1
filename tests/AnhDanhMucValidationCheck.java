import util.AnhDanhMuc;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;
import java.io.*;
import java.lang.reflect.*;
import java.nio.file.*;
import java.awt.image.BufferedImage;
import javax.imageio.ImageIO;

public class AnhDanhMucValidationCheck {
    static void check(boolean ok,String message) { if(!ok)throw new AssertionError(message); }
    static HttpServletRequest request(Part part, Exception failure) {
        return (HttpServletRequest) Proxy.newProxyInstance(AnhDanhMucValidationCheck.class.getClassLoader(),new Class[]{HttpServletRequest.class},(p,m,a)->{
            if(m.getName().equals("getContentType"))return "multipart/form-data; boundary=test";
            if(m.getName().equals("getParts") || m.getName().equals("getPart")) {
                if(failure!=null)throw failure;
                return m.getName().equals("getParts") ? java.util.List.of(part) : part;
            }
            throw new UnsupportedOperationException(m.getName());
        });
    }
    static Part part(byte[] bytes,long declaredSize) {
        return (Part) Proxy.newProxyInstance(AnhDanhMucValidationCheck.class.getClassLoader(),new Class[]{Part.class},(p,m,a)->{
            if(m.getName().equals("getSize"))return declaredSize;
            if(m.getName().equals("getInputStream"))return new ByteArrayInputStream(bytes);
            if(m.getName().equals("getSubmittedFileName"))return "misnamed.jpg";
            throw new UnsupportedOperationException(m.getName());
        });
    }
    static void reject(HttpServletRequest req) throws Exception {
        try { AnhDanhMuc.luu(req);throw new AssertionError("Bad upload accepted"); }
        catch(IllegalArgumentException expected) {}
    }
    public static void main(String[] args) throws Exception {
        int[] status={0};
        HttpServletResponse response=(HttpServletResponse)Proxy.newProxyInstance(AnhDanhMucValidationCheck.class.getClassLoader(),new Class[]{HttpServletResponse.class},(p,m,a)->{if(m.getName().equals("sendError")){status[0]=(Integer)a[0];return null;}throw new UnsupportedOperationException(m.getName());});
        check(!AnhDanhMuc.docForm(request(null,new IllegalStateException("limit")),response) && status[0]==413,"Oversized multipart returns 413 before reading fields");
        check(!AnhDanhMuc.docForm(request(null,new ServletException("broken")),response) && status[0]==400,"Broken multipart returns 400");
        reject(request(null,new ServletException("broken")));
        reject(request(part(new byte[1],AnhDanhMuc.GIOI_HAN_TEP+1),null));
        reject(request(part("fake.png".getBytes(),8),null));
        check(AnhDanhMuc.luu(request(null,null))==null,"No selected file remains optional");
        ByteArrayOutputStream bytes=new ByteArrayOutputStream();
        ImageIO.write(new BufferedImage(8,8,BufferedImage.TYPE_INT_RGB),"png",bytes);
        Path dir=Files.createTempDirectory(Path.of("target"),"upload-validation-");
        String previous=System.getProperty("cinemax.anh.dir");
        System.setProperty("cinemax.anh.dir",dir.toAbsolutePath().toString());
        try {
            String name=AnhDanhMuc.luu(request(part(bytes.toByteArray(),bytes.size()),null));
            check(name.endsWith(".png") && Files.exists(dir.resolve(name)),"Store actual image format instead of submitted extension");
            AnhDanhMuc.huyTepMoi(name);
        } finally {
            if(previous==null)System.clearProperty("cinemax.anh.dir");else System.setProperty("cinemax.anh.dir",previous);
            Files.delete(dir);
        }
        System.out.println("PASS: multipart size/parse errors, no silent upload failure, optional file, fake image and actual image format.");
    }
}
