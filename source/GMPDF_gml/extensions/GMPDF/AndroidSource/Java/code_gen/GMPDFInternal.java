package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMPDFBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMPDFInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMPDF_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMPDF_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE____pdf_native_version()
    {
        return __EXT_JNI____pdf_native_version();
    }
    public double __EXT_NATIVE____pdf_native_start(String folder)
    {
        return __EXT_JNI____pdf_native_start(folder);
    }
    public double __EXT_NATIVE____pdf_native_state()
    {
        return __EXT_JNI____pdf_native_state();
    }
    public double __EXT_NATIVE____pdf_native_open(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____pdf_native_open(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____pdf_native_close(double document)
    {
        return __EXT_JNI____pdf_native_close(document);
    }
    public double __EXT_NATIVE____pdf_native_pages(double document)
    {
        return __EXT_JNI____pdf_native_pages(document);
    }
    public String __EXT_NATIVE____pdf_native_size(double document, double page)
    {
        return __EXT_JNI____pdf_native_size(document, page);
    }
    public double __EXT_NATIVE____pdf_native_render(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____pdf_native_render(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE____pdf_native_text(double document, double page)
    {
        return __EXT_JNI____pdf_native_text(document, page);
    }
    public String __EXT_NATIVE____pdf_native_search(double document, double page, String words, double flags)
    {
        return __EXT_JNI____pdf_native_search(document, page, words, flags);
    }
    public String __EXT_NATIVE____pdf_native_links(double document, double page)
    {
        return __EXT_JNI____pdf_native_links(document, page);
    }
    public String __EXT_NATIVE____pdf_native_marks(double document)
    {
        return __EXT_JNI____pdf_native_marks(document);
    }
    public String __EXT_NATIVE____pdf_native_info(double document)
    {
        return __EXT_JNI____pdf_native_info(document);
    }
    public double __EXT_NATIVE____pdf_native_end()
    {
        return __EXT_JNI____pdf_native_end();
    }
}