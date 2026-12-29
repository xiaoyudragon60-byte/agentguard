///|
fn is_deny(d : Decision) -> Bool {
  match d {
    Deny(_) => true
    _ => false
  }
}

///|
test "1 valid read_file is allowed" {
  let d = validate_tool_call(
    "read_file",
    Obj([("path", Str("notes.txt")), ("max_lines", Int(100))]),
  )
  assert_eq(d, Allow)
}

///|
test "2 missing path is denied with field path" {
  let d = validate_tool_call("read_file", Obj([("max_lines", Int(100))]))
  assert_true(is_deny(d))
}

///|
test "3 wrong path type is denied" {
  let d = validate_tool_call("read_file", Obj([("path", Int(123))]))
  assert_true(is_deny(d))
}

///|
test "4 path traversal is denied" {
  let d = validate_tool_call(
    "read_file",
    Obj([("path", Str("../../etc/passwd"))]),
  )
  assert_true(is_deny(d))
}

///|
test "5 absolute path is denied" {
  let d = validate_tool_call("read_file", Obj([("path", Str("/etc/passwd"))]))
  assert_true(is_deny(d))
}

///|
test "6 max_lines out of range is denied" {
  let d = validate_tool_call(
    "read_file",
    Obj([("path", Str("a.txt")), ("max_lines", Int(5000))]),
  )
  assert_true(is_deny(d))
}

///|
test "7 unknown field is denied" {
  let d = validate_tool_call(
    "read_file",
    Obj([("path", Str("a.txt")), ("sudo", Bool(true))]),
  )
  assert_true(is_deny(d))
}

///|
test "8 unsupported encoding is denied" {
  let d = validate_tool_call(
    "read_file",
    Obj([("path", Str("a.txt")), ("encoding", Str("utf-16"))]),
  )
  assert_true(is_deny(d))
}

///|
test "9 delete_file requires approval" {
  let d = validate_tool_call("delete_file", Obj([("path", Str("a.txt"))]))
  assert_true(
    match d {
      RequireApproval(_) => true
      _ => false
    },
  )
}

///|
test "10 nested option type error is denied" {
  let d = validate_tool_call(
    "read_file",
    Obj([("path", Str("a.txt")), ("options", Obj([("recursive", Str("yes"))]))]),
  )
  assert_true(is_deny(d))
}
