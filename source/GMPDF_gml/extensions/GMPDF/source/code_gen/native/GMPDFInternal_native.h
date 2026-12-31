// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
}


namespace gm_structs
{

}

namespace gm::wire::codec
{
}

namespace gm::wire::details
{
}

std::string __pdf_native_version();
double __pdf_native_start(std::string_view folder);
double __pdf_native_state();
double __pdf_native_open(gm::wire::GMBuffer file, double bytes, std::string_view password);
double __pdf_native_close(double document);
double __pdf_native_pages(double document);
std::string __pdf_native_size(double document, double page);
double __pdf_native_render(double document, double page, double width, double height, double paper, gm::wire::GMBuffer pixels, double bytes);
std::string __pdf_native_text(double document, double page);
std::string __pdf_native_search(double document, double page, std::string_view words, double flags);
std::string __pdf_native_links(double document, double page);
std::string __pdf_native_marks(double document);
std::string __pdf_native_info(double document);
void __pdf_native_end();
