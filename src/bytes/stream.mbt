///|
/// Streaming buffer for BytesView parsers
#derive(Debug, Eq)
pub struct Stream {
  buf : Bytes
}

///|
pub impl Show for Stream with fn output(self, logger) {
  logger.write_string("{buf: ")
  logger.write_object(self.buf)
  logger.write_char('}')
}

///|
/// Create an empty stream buffer
pub fn Stream::new() -> Stream {
  { buf: Default::default(), }
}

///|
/// Create a stream from an existing buffer
pub fn Stream::from_bytes(buf : Bytes) -> Stream {
  { buf, }
}

///|
/// View the current buffered input
pub fn Stream::view(self : Stream) -> BytesView {
  self.buf[:]
}

///|
/// Check whether the buffer is empty
pub fn Stream::is_empty(self : Stream) -> Bool {
  self.buf.length() == 0
}

///|
/// Append a new chunk to the buffer
pub fn Stream::feed(self : Stream, chunk : BytesView) -> Stream {
  if chunk.length() == 0 {
    self
  } else if self.buf.length() == 0 {
    { buf: chunk.to_owned(), }
  } else {
    { buf: self.buf + chunk.to_owned(), }
  }
}

///|
/// Run a parser on the buffer, advancing it on success
pub fn[O] Stream::parse(
  self : Stream,
  parser : @nom.Parser[BytesView, O],
) -> (@nom.IResult[BytesView, O], Stream) {
  let input = self.buf[:]
  match parser(input) {
    Ok((value, rest)) => {
      let remaining = rest.to_owned()
      let rest_view = remaining[:]
      (Ok((value, rest_view)), { buf: remaining, })
    }
    Err(err) => (Err(err), self)
  }
}
