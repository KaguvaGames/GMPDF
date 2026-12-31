// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

// #####################################################################
// # Constructors
// #####################################################################

// #####################################################################
// # Codecs
// #####################################################################

// #####################################################################
// # Functions
// #####################################################################

// Skipping function __pdf_native_version (no wrapper is required)


// Skipping function __pdf_native_start (no wrapper is required)


// Skipping function __pdf_native_state (no wrapper is required)


/**
 * @param {Id.Buffer} _file
 * @param {Real} _bytes
 * @param {String} _password
 * @returns {Real}
 */
function __pdf_native_open(_file, _bytes, _password)
{
    var __available__ = __GMPDF_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _file, type: Buffer
    if (!buffer_exists(_file)) show_error($"{_GMFUNCTION_} :: _file expected Id.Buffer", true);
    __GMPDF_queue_buffer(buffer_get_address(_file), buffer_get_size(_file));

    // param: _bytes, type: Float64
    if (!is_numeric(_bytes)) show_error($"{_GMFUNCTION_} :: _bytes expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _bytes);

    // param: _password, type: String
    if (!is_string(_password)) show_error($"{_GMFUNCTION_} :: _password expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_password));
    buffer_write(__args_buffer__, buffer_string, _password);

    var __return_value__ = ____pdf_native_open(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __pdf_native_close (no wrapper is required)


// Skipping function __pdf_native_pages (no wrapper is required)


// Skipping function __pdf_native_size (no wrapper is required)


/**
 * @param {Real} _document
 * @param {Real} _page
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _paper
 * @param {Id.Buffer} _pixels
 * @param {Real} _bytes
 * @returns {Real}
 */
function __pdf_native_render(_document, _page, _width, _height, _paper, _pixels, _bytes)
{
    var __available__ = __GMPDF_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _document, type: Float64
    if (!is_numeric(_document)) show_error($"{_GMFUNCTION_} :: _document expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _document);

    // param: _page, type: Float64
    if (!is_numeric(_page)) show_error($"{_GMFUNCTION_} :: _page expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _page);

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _paper, type: Float64
    if (!is_numeric(_paper)) show_error($"{_GMFUNCTION_} :: _paper expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _paper);

    // param: _pixels, type: Buffer
    if (!buffer_exists(_pixels)) show_error($"{_GMFUNCTION_} :: _pixels expected Id.Buffer", true);
    __GMPDF_queue_buffer(buffer_get_address(_pixels), buffer_get_size(_pixels));

    // param: _bytes, type: Float64
    if (!is_numeric(_bytes)) show_error($"{_GMFUNCTION_} :: _bytes expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _bytes);

    var __return_value__ = ____pdf_native_render(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __pdf_native_text (no wrapper is required)


// Skipping function __pdf_native_search (no wrapper is required)


// Skipping function __pdf_native_links (no wrapper is required)


// Skipping function __pdf_native_marks (no wrapper is required)


// Skipping function __pdf_native_info (no wrapper is required)


// Skipping function __pdf_native_end (no wrapper is required)


/// @ignore
function __GMPDF_get_decoders()
{
    static __decoders__ = [];
    return __decoders__;
}
/// @ignore
function __GMPDF_is_available()
{
    static __available__ = extension_exists("GMPDF");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export __pdf_native_open, __pdf_native_render
