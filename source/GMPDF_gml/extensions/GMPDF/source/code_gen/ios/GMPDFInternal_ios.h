// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMPDFInternal : NSObject
- (char*)__EXT_NATIVE____pdf_native_version;
- (double)__EXT_NATIVE____pdf_native_start:(char*)folder;
- (double)__EXT_NATIVE____pdf_native_state;
- (double)__EXT_NATIVE____pdf_native_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____pdf_native_close:(double)document;
- (double)__EXT_NATIVE____pdf_native_pages:(double)document;
- (char*)__EXT_NATIVE____pdf_native_size:(double)document arg1:(double)page;
- (double)__EXT_NATIVE____pdf_native_render:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (char*)__EXT_NATIVE____pdf_native_text:(double)document arg1:(double)page;
- (char*)__EXT_NATIVE____pdf_native_search:(double)document arg1:(double)page arg2:(char*)words arg3:(double)flags;
- (char*)__EXT_NATIVE____pdf_native_links:(double)document arg1:(double)page;
- (char*)__EXT_NATIVE____pdf_native_marks:(double)document;
- (char*)__EXT_NATIVE____pdf_native_info:(double)document;
- (double)__EXT_NATIVE____pdf_native_end;
- (double)__EXT_NATIVE__GMPDF_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

