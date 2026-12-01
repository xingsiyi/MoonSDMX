///|
test "JSON input depth remains bounded independently of Core parser options" {
  let limits = Limits::standard()
  let mut text = "0"
  for _ in 0..<24 {
    text = "[" + text + "]"
  }
  ignore(parse_bounded_json(text, limits))
  assert_true(
    try {
      ignore(parse_bounded_json("[" + text + "]", limits))
      false
    } catch {
      Limit(resource="JSON nesting depth", maximum=24) => true
      _ => false
    },
  )
  ignore(parse_bounded_json("{\"text\":\"[[[\\\"{{{\",\"tail\":[]}", limits))
  assert_true(
    try {
      ignore(parse_bounded_json("{\"a\":1,\"a\":2}", limits))
      false
    } catch {
      _ => true
    },
  )
}
