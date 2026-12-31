/// Runs the self-test, a little in each frame, so that a browser doesn't think it hangs
passed = 0;
failed = 0;
lines = "";
stage = 0;
stage_name = "";
ended = false;
began = get_timer();
stages = [["the reader starts", t_start], ["other programs' files", t_reads], ["shapes", t_shapes], ["texts", t_texts], ["pictures", t_pictures], ["links", t_links], ["the same everywhere", t_same], ["mistakes", t_wrong], ["speed", t_speed]];
t_log($"GMPDF {PDF_VERSION}, GameMaker {GM_runtime_version}, os {os_type}, browser {os_browser}, compiled {code_is_compiled()}");
// a test that nobody watches must not wait at a message box
exception_unhandled_handler(function(_e) {
	show_debug_message("[GMPDF autotest] FAIL unhandled: " + string(_e.longMessage));
	return 1;
});
