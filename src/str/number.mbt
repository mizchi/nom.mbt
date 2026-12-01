///|
/// Parse a signed integer (ASCII)
pub fn int(input : StringView) -> @nom.IResult[StringView, Int32] {
  let parser = @nom.map_res(
    @nom.pair(@nom.opt(one_of2('+', '-')), digit1),
    pair => {
      let sign = pair.0
      let digits = pair.1
      try {
        let value = @string.parse_int(digits)
        Ok(if sign is Some('-') { -value } else { value })
      } catch {
        _ => Err(())
      }
    },
    @nom.ErrorKind::MapRes,
  )
  parser(input)
}
