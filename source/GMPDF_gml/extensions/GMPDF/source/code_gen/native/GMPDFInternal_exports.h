// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMPDF_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE____pdf_native_version();
GMEXPORT double __EXT_NATIVE____pdf_native_start(char* folder);
GMEXPORT double __EXT_NATIVE____pdf_native_state();
GMEXPORT double __EXT_NATIVE____pdf_native_open(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____pdf_native_close(double document);
GMEXPORT double __EXT_NATIVE____pdf_native_pages(double document);
GMEXPORT char* __EXT_NATIVE____pdf_native_size(double document, double page);
GMEXPORT double __EXT_NATIVE____pdf_native_render(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT char* __EXT_NATIVE____pdf_native_text(double document, double page);
GMEXPORT char* __EXT_NATIVE____pdf_native_search(double document, double page, char* words, double flags);
GMEXPORT char* __EXT_NATIVE____pdf_native_links(double document, double page);
GMEXPORT char* __EXT_NATIVE____pdf_native_marks(double document);
GMEXPORT char* __EXT_NATIVE____pdf_native_info(double document);
GMEXPORT double __EXT_NATIVE____pdf_native_end();

