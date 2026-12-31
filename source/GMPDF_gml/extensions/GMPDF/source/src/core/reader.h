// The reader: documents by number, everything else as JSON. No GameMaker in here.
#pragma once
#include <cstddef>
#include <cstdint>
#include <string>

namespace gmpdf
{
bool available();
double open(const std::uint8_t* data, std::size_t bytes, const std::string& password);
bool close(double document);
double pages(double document);
std::string size(double document, double page);
bool render(double document, double page, double width, double height, double paper, std::uint8_t* out, std::size_t bytes);
std::string text(double document, double page);
std::string search(double document, double page, const std::string& words, int flags);
std::string links(double document, double page);
std::string marks(double document);
std::string info(double document);
void end();
}
