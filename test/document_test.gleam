import document
import gleam/list
import gleam/string

fn repeated_a(count: Int) -> String {
  list.repeat("a", count) |> string.concat
}

pub fn safe_name_handles_empty_unicode_and_ascii_uppercase_test() {
  assert document.safe_name("") == ""
  assert document.safe_name("   ") == ""
  assert document.safe_name("ñandú 🚀.pdf") == "_and_ _.pdf"
  assert document.safe_name("ABC-123_test.pdf") == "ABC-123_test.pdf"
}

pub fn safe_name_neutralizes_path_traversal_test() {
  let cleaned = document.safe_name("../etc/passwd")

  assert cleaned == "_.__etc_passwd"
  assert !string.contains(cleaned, "/")
  assert !string.contains(cleaned, "\\")
  assert !string.contains(cleaned, "..")
}

pub fn safe_name_truncates_long_names_test() {
  assert document.safe_name(repeated_a(130)) == repeated_a(120)
}

pub fn cast_code_validation_edges_test() {
  assert !document.is_valid_cast_code("")
  assert document.is_valid_cast_code("abcABC123-_")
  assert document.is_valid_cast_code(repeated_a(32))
  assert !document.is_valid_cast_code(repeated_a(33))
  assert !document.is_valid_cast_code("../abc")
  assert !document.is_valid_cast_code("ñandú🚀")
  assert !document.is_valid_cast_code("has space")
}

pub fn lower_extension_edge_cases_test() {
  assert document.lower_extension("") == ""
  assert document.lower_extension("archive.TAR.GZ") == "archive.TAR.gz"
  assert document.lower_extension("ñandú.PPTX") == "ñandú.pptx"
  assert document.lower_extension("../TALK.PDF") == "../TALK.pdf"
  assert document.lower_extension("no-extension") == "no-extension"
}

pub fn document_view_filename_edge_cases_test() {
  assert document.view_filename("") == ""
  assert document.view_filename("talk.pdf") == "talk.html"
  assert document.view_filename("slides.pptx") == "slides.html"
  assert document.view_filename("ñandú 🚀.pdf") == "ñandú 🚀.html"
  assert document.view_filename("../talk.pdf") == "../talk.html"
  assert document.view_filename("TALK.PDF") == "TALK.PDF"
}

pub fn control_qr_path_hashes_empty_input_test() {
  assert document.control_qr_path("")
    == "./qr/control/e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855.png"
}

pub fn control_qr_path_never_embeds_unicode_or_traversal_input_test() {
  let unicode_path = document.control_qr_path("ñandú🚀")
  let traversal_path = document.control_qr_path("../secret")
  let expected_length =
    string.length("./qr/control/") + 64 + string.length(".png")

  assert string.starts_with(unicode_path, "./qr/control/")
  assert string.ends_with(unicode_path, ".png")
  assert string.length(unicode_path) == expected_length
  assert !string.contains(unicode_path, "ñandú")

  assert string.starts_with(traversal_path, "./qr/control/")
  assert string.ends_with(traversal_path, ".png")
  assert string.length(traversal_path) == expected_length
  assert !string.contains(traversal_path, "../secret")
  assert !string.contains(traversal_path, "..")
}
