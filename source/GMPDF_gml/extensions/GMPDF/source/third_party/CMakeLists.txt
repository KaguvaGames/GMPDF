cmake_minimum_required(VERSION 3.18)
# PDFium's three headers only: its library is opened while the game runs (src/core/pdfium_load.cpp).
add_library(ext_third_party INTERFACE)
target_include_directories(ext_third_party SYSTEM INTERFACE "${CMAKE_CURRENT_LIST_DIR}/pdfium")
if(UNIX AND NOT APPLE)
  target_link_libraries(ext_third_party INTERFACE ${CMAKE_DL_LIBS})
endif()
