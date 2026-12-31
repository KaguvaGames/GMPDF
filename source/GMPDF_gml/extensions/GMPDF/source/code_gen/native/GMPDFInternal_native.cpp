// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMPDFInternal_native.h"
#include "GMPDFInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMPDF_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE____pdf_native_version()
{
    static std::string __result;
    __result = __pdf_native_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____pdf_native_start(char* folder)
{
    auto&& __result = __pdf_native_start(folder);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____pdf_native_state()
{
    auto&& __result = __pdf_native_state();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____pdf_native_open(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: file, type: Buffer
    gm::wire::GMBuffer file = __buffer_queue.front();
    __buffer_queue.pop();

    // field: bytes, type: Float64
    double bytes = gm::wire::codec::readValue<double>(__br);

    // field: password, type: String
    std::string_view password = gm::wire::codec::readValue<std::string_view>(__br);

    auto&& __result = __pdf_native_open(file, bytes, password);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____pdf_native_close(double document)
{
    auto&& __result = __pdf_native_close(static_cast<double>(document));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____pdf_native_pages(double document)
{
    auto&& __result = __pdf_native_pages(static_cast<double>(document));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____pdf_native_size(double document, double page)
{
    static std::string __result;
    __result = __pdf_native_size(static_cast<double>(document), static_cast<double>(page));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____pdf_native_render(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: document, type: Float64
    double document = gm::wire::codec::readValue<double>(__br);

    // field: page, type: Float64
    double page = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: paper, type: Float64
    double paper = gm::wire::codec::readValue<double>(__br);

    // field: pixels, type: Buffer
    gm::wire::GMBuffer pixels = __buffer_queue.front();
    __buffer_queue.pop();

    // field: bytes, type: Float64
    double bytes = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __pdf_native_render(document, page, width, height, paper, pixels, bytes);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____pdf_native_text(double document, double page)
{
    static std::string __result;
    __result = __pdf_native_text(static_cast<double>(document), static_cast<double>(page));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____pdf_native_search(double document, double page, char* words, double flags)
{
    static std::string __result;
    __result = __pdf_native_search(static_cast<double>(document), static_cast<double>(page), words, static_cast<double>(flags));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____pdf_native_links(double document, double page)
{
    static std::string __result;
    __result = __pdf_native_links(static_cast<double>(document), static_cast<double>(page));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____pdf_native_marks(double document)
{
    static std::string __result;
    __result = __pdf_native_marks(static_cast<double>(document));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____pdf_native_info(double document)
{
    static std::string __result;
    __result = __pdf_native_info(static_cast<double>(document));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____pdf_native_end()
{
    __pdf_native_end();
    return 0;
}

