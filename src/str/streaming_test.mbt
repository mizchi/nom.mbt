///|
test "string tag incomplete" {
  let input = "ab"[:]
  match @str.tag("abc"[:])(input) {
    Err(@nom.Err::Incomplete(@nom.Needed::Size(3))) => assert_true(true)
    _ => fail("expected incomplete")
  }
}

///|
test "string take incomplete" {
  let input = "ab"[:]
  match @str.take(3)(input) {
    Err(@nom.Err::Incomplete(@nom.Needed::Size(3))) => assert_true(true)
    _ => fail("expected incomplete")
  }
}

///|
test "take checks UTF-16 boundaries" {
  let input = "🌙abc"[:]
  match @str.take(1)(input) {
    Err(@nom.Err::Error(error)) => assert_eq(error.kind, @nom.ErrorKind::Take)
    _ => fail("expected the split surrogate pair to be rejected")
  }
  match @str.take(2)(input) {
    Ok((prefix, rest)) => {
      assert_eq(prefix, "🌙"[:])
      assert_eq(rest, "abc"[:])
    }
    _ => fail("expected both UTF-16 code units")
  }
}
