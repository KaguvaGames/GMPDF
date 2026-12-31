package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMPDFBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMPDF");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMPDF_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI____pdf_native_version();
    public static native double __EXT_JNI____pdf_native_start(String folder);
    public static native double __EXT_JNI____pdf_native_state();
    public static native double __EXT_JNI____pdf_native_open(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____pdf_native_close(double document);
    public static native double __EXT_JNI____pdf_native_pages(double document);
    public static native String __EXT_JNI____pdf_native_size(double document, double page);
    public static native double __EXT_JNI____pdf_native_render(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI____pdf_native_text(double document, double page);
    public static native String __EXT_JNI____pdf_native_search(double document, double page, String words, double flags);
    public static native String __EXT_JNI____pdf_native_links(double document, double page);
    public static native String __EXT_JNI____pdf_native_marks(double document);
    public static native String __EXT_JNI____pdf_native_info(double document);
    public static native double __EXT_JNI____pdf_native_end();
}