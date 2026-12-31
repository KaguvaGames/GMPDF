// Finds PDFium's library: beside our own one on computers, in the app on phones.
#include "pdfium_table.h"
#include <string>
#if defined(_WIN32)
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#else
#include <dlfcn.h>
#endif

namespace gmpdf
{
namespace
{
Pdfium table;
bool tried = false;

#if defined(_WIN32)
void* open_library()
{
    HMODULE own = nullptr;
    GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, reinterpret_cast<LPCWSTR>(&tried), &own);
    std::wstring path(32768, L'\0');
    path.resize(GetModuleFileNameW(own, &path[0], 32768));
    path = path.substr(0, path.find_last_of(L"\\/") + 1) + L"pdfium.dll";
    return LoadLibraryExW(path.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
}
void* find(void* library, const char* name) { return reinterpret_cast<void*>(GetProcAddress(static_cast<HMODULE>(library), name)); }
#else
void* open_library()
{
#if defined(__APPLE__)
    const char* names[] = {"libpdfium.dylib", "@rpath/pdfium.framework/pdfium", "@executable_path/Frameworks/pdfium.framework/pdfium"};
#else
    const char* names[] = {"libpdfium.so"};
#endif
    Dl_info own;
    if (dladdr(&tried, &own) && own.dli_fname)
    {
        std::string path = own.dli_fname;
        const auto cut = path.find_last_of('/');
        if (cut != std::string::npos)
            if (void* l = dlopen((path.substr(0, cut + 1) + names[0]).c_str(), RTLD_NOW | RTLD_LOCAL))
                return l;
    }
    for (const char* n : names)
        if (void* l = dlopen(n, RTLD_NOW | RTLD_LOCAL))
            return l;
    return nullptr;
}
void* find(void* library, const char* name) { return dlsym(library, name); }
#endif
}

const Pdfium& pdfium()
{
    if (tried)
        return table;
    tried = true;
    void* l = open_library();
    if (!l)
        return table;
    bool all = true;
#define X(f) \
    table.f = reinterpret_cast<decltype(table.f)>(find(l, #f)); \
    all = all && table.f;
    GMPDF_FUNCTIONS(X)
#undef X
    if (!all)
        return table;
    FPDF_LIBRARY_CONFIG config{};
    config.version = 2;
    table.FPDF_InitLibraryWithConfig(&config);
    table.ready = true;
    return table;
}

void pdfium_end()
{
    if (table.ready)
        table.FPDF_DestroyLibrary();
    table.ready = false;
}
}
