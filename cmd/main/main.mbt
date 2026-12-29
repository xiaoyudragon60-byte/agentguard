///|
/// Runnable example: one allowed call and one blocked traversal.
/// Run with `moon run cmd/main` from the project root.
fn main {
  let ok = @lib.validate_tool_call(
    "read_file",
    @lib.Obj([("path", @lib.Str("notes.txt")), ("max_lines", @lib.Int(100))]),
  )
  println("read_file notes.txt -> \{@lib.format_decision(ok)}")
  let bad = @lib.validate_tool_call(
    "read_file",
    @lib.Obj([("path", @lib.Str("../../etc/passwd"))]),
  )
  println("read_file ../../etc/passwd -> \{@lib.format_decision(bad)}")
}
