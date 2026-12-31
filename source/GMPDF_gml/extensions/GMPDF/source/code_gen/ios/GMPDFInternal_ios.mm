// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMPDFInternal_ios.h"
#import "native/GMPDFInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMPDFInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMPDFInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE____pdf_native_version
{
    return __EXT_NATIVE____pdf_native_version();
}
- (double)__EXT_NATIVE____pdf_native_start:(char*)folder
{
    return __EXT_NATIVE____pdf_native_start(folder);
}
- (double)__EXT_NATIVE____pdf_native_state
{
    return __EXT_NATIVE____pdf_native_state();
}
- (double)__EXT_NATIVE____pdf_native_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____pdf_native_open(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____pdf_native_close:(double)document
{
    return __EXT_NATIVE____pdf_native_close(document);
}
- (double)__EXT_NATIVE____pdf_native_pages:(double)document
{
    return __EXT_NATIVE____pdf_native_pages(document);
}
- (char*)__EXT_NATIVE____pdf_native_size:(double)document arg1:(double)page
{
    return __EXT_NATIVE____pdf_native_size(document, page);
}
- (double)__EXT_NATIVE____pdf_native_render:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____pdf_native_render(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE____pdf_native_text:(double)document arg1:(double)page
{
    return __EXT_NATIVE____pdf_native_text(document, page);
}
- (char*)__EXT_NATIVE____pdf_native_search:(double)document arg1:(double)page arg2:(char*)words arg3:(double)flags
{
    return __EXT_NATIVE____pdf_native_search(document, page, words, flags);
}
- (char*)__EXT_NATIVE____pdf_native_links:(double)document arg1:(double)page
{
    return __EXT_NATIVE____pdf_native_links(document, page);
}
- (char*)__EXT_NATIVE____pdf_native_marks:(double)document
{
    return __EXT_NATIVE____pdf_native_marks(document);
}
- (char*)__EXT_NATIVE____pdf_native_info:(double)document
{
    return __EXT_NATIVE____pdf_native_info(document);
}
- (double)__EXT_NATIVE____pdf_native_end
{
    return __EXT_NATIVE____pdf_native_end();
}
- (double)__EXT_NATIVE__GMPDF_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMPDF_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

