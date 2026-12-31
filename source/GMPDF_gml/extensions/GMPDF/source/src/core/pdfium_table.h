// The functions of PDFium that GMPDF calls, found in its library while the game runs: nothing breaks when the library is missing.
#pragma once
#include "fpdfview.h"
#include "fpdf_doc.h"
#include "fpdf_text.h"

#define GMPDF_FUNCTIONS(X) \
    X(FPDF_InitLibraryWithConfig) X(FPDF_DestroyLibrary) X(FPDF_LoadMemDocument64) X(FPDF_GetLastError) X(FPDF_CloseDocument) \
    X(FPDF_GetPageCount) X(FPDF_GetPageSizeByIndexF) X(FPDF_LoadPage) X(FPDF_ClosePage) X(FPDF_GetPageWidthF) X(FPDF_GetPageHeightF) \
    X(FPDF_PageToDevice) X(FPDFBitmap_CreateEx) X(FPDFBitmap_FillRect) X(FPDFBitmap_Destroy) X(FPDF_RenderPageBitmap) \
    X(FPDFText_LoadPage) X(FPDFText_ClosePage) X(FPDFText_CountChars) X(FPDFText_GetText) X(FPDFText_CountRects) X(FPDFText_GetRect) \
    X(FPDFText_FindStart) X(FPDFText_FindNext) X(FPDFText_GetSchResultIndex) X(FPDFText_GetSchCount) X(FPDFText_FindClose) \
    X(FPDFLink_Enumerate) X(FPDFLink_GetDest) X(FPDFLink_GetAction) X(FPDFLink_GetAnnotRect) X(FPDFAction_GetType) X(FPDFAction_GetDest) \
    X(FPDFAction_GetURIPath) X(FPDFDest_GetDestPageIndex) X(FPDFBookmark_GetFirstChild) X(FPDFBookmark_GetNextSibling) \
    X(FPDFBookmark_GetTitle) X(FPDFBookmark_GetDest) X(FPDFBookmark_GetAction) X(FPDF_GetMetaText)

namespace gmpdf
{
#define X(f) decltype(&::f) f = nullptr;
struct Pdfium
{
    GMPDF_FUNCTIONS(X)
    bool ready = false;
};
#undef X
// The table, with the library loaded and started; ready is false when that didn't work
const Pdfium& pdfium();
void pdfium_end();
}
