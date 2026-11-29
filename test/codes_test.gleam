import codes
import document
import gleam/dict
import gleam/string

pub fn generated_cast_code_is_six_valid_characters_test() {
  let code = codes.generate_cast_code(dict.new())

  assert string.length(code) == 6
  assert document.is_valid_cast_code(code)
}

pub fn generated_cast_code_is_not_a_store_key_test() {
  let store =
    dict.from_list([
      #("taken1", #("user", "file.pdf")),
      #("../unicode-ñ", #("user", "other.pdf")),
    ])
  let code = codes.generate_cast_code(store)

  assert !dict.has_key(store, code)
  assert string.length(code) == 6
}
