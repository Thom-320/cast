import deck

fn remote_html(code: String) -> String {
  "<script data-cast-code='" <> code <> "'></script>"
}

pub fn view_filename_rewrites_lowercase_pdf_and_pptx_test() {
  assert deck.view_filename("talk.pdf") == "talk.html"
  assert deck.view_filename("slides.pptx") == "slides.html"
}

pub fn view_filename_handles_empty_unicode_and_traversal_strings_test() {
  assert deck.view_filename("") == ""
  assert deck.view_filename("ñandú 🚀.pdf") == "ñandú 🚀.html"
  assert deck.view_filename("../talk.pdf") == "../talk.html"
}

pub fn view_filename_leaves_uppercase_extensions_unchanged_test() {
  assert deck.view_filename("TALK.PDF") == "TALK.PDF"
  assert deck.view_filename("SLIDES.PPTX") == "SLIDES.PPTX"
}

pub fn view_filename_leaves_other_extensions_unchanged_test() {
  assert deck.view_filename("talk.html") == "talk.html"
  assert deck.view_filename("notes.txt") == "notes.txt"
  assert deck.view_filename("no-extension") == "no-extension"
}

pub fn code_in_extracts_empty_unicode_and_traversal_strings_test() {
  let assert Ok("") = deck.code_in(remote_html(""))
  let assert Ok("ñandú🚀") = deck.code_in(remote_html("ñandú🚀"))
  let assert Ok("../secret") = deck.code_in(remote_html("../secret"))
}

pub fn code_in_extracts_the_first_code_test() {
  let assert Ok("first") =
    deck.code_in(remote_html("first") <> remote_html("second"))
}

pub fn code_in_rejects_missing_unterminated_and_double_quoted_codes_test() {
  let assert Error(Nil) = deck.code_in("")
  let assert Error(Nil) = deck.code_in("<html>no remote</html>")
  let assert Error(Nil) =
    deck.code_in("<script data-cast-code='unterminated")
  let assert Error(Nil) =
    deck.code_in("<script data-cast-code=\"double\"></script>")
}
