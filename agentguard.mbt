///|
/// A JSON-like value produced by an LLM tool call, before execution.
#derive(Eq, Debug)
pub(all) enum Value {
  Null
  Bool(Bool)
  Int(Int32)
  Str(String)
  Obj(Array[(String, Value)])
}

///|
/// Three-level policy decision. Deny / RequireApproval carry an
/// LLM-friendly message with a field path and a fix suggestion.
#derive(Eq, Debug)
pub(all) enum Decision {
  Allow
  RequireApproval(String)
  Deny(String)
}

///|
fn get_field(fields : Array[(String, Value)], name : String) -> Value? {
  for field in fields {
    if field.0 == name {
      return Some(field.1)
    }
  }
  None
}

///|
fn is_allowed(name : String, allowed : Array[String]) -> Bool {
  for item in allowed {
    if item == name {
      return true
    }
  }
  false
}

///|
fn check_unknown(
  fields : Array[(String, Value)],
  allowed : Array[String],
  prefix : String,
) -> Decision? {
  for field in fields {
    if !is_allowed(field.0, allowed) {
      return Some(
        Deny(
          "\{prefix}.\{field.0}: unknown field; remove it or check the tool schema",
        ),
      )
    }
  }
  None
}

///|
fn check_path(fields : Array[(String, Value)]) -> Decision? {
  match get_field(fields, "path") {
    None =>
      Some(Deny("$.path: missing required field; add a relative file path"))
    Some(Str(path)) =>
      if path == "" {
        Some(Deny("$.path: path must not be empty; provide a file path"))
      } else if path.has_prefix("/") || path.has_prefix("\\") {
        Some(
          Deny(
            "$.path: absolute paths are not allowed; use a path relative to the workspace",
          ),
        )
      } else if path.contains("..") {
        Some(
          Deny("$.path: path traversal is not allowed; remove \"..\" segments"),
        )
      } else {
        None
      }
    Some(_) =>
      Some(Deny("$.path: expected string; pass the file path as a string"))
  }
}

///|
fn check_read_options(fields : Array[(String, Value)]) -> Decision? {
  match get_field(fields, "max_lines") {
    None => ()
    Some(Int(n)) =>
      if n < 1 || n > 1000 {
        return Some(Deny("$.max_lines: must be between 1 and 1000; got \{n}"))
      }
    Some(_) => return Some(Deny("$.max_lines: expected integer; e.g. 100"))
  }
  match get_field(fields, "encoding") {
    None => ()
    Some(Str(enc)) =>
      if enc != "utf-8" && enc != "ascii" && enc != "gbk" {
        return Some(
          Deny(
            "$.encoding: unsupported encoding \"\{enc}\"; use one of utf-8, ascii, gbk",
          ),
        )
      }
    Some(_) => return Some(Deny("$.encoding: expected string; e.g. \"utf-8\""))
  }
  match get_field(fields, "options") {
    None => None
    Some(Obj(opts)) =>
      match check_unknown(opts, ["recursive"], "$.options") {
        Some(d) => Some(d)
        None =>
          match get_field(opts, "recursive") {
            None => None
            Some(Bool(_)) => None
            Some(_) =>
              Some(
                Deny("$.options.recursive: expected boolean; use true or false"),
              )
          }
      }
    Some(_) => Some(Deny("$.options: expected object"))
  }
}

///|
/// Validate one tool call before execution.
/// MVP scope: `read_file` (schema + safety) and `delete_file`
/// (always requires human approval after schema checks).
pub fn validate_tool_call(tool : String, args : Value) -> Decision {
  let fields = match args {
    Obj(fields) => fields
    _ => return Deny("$: tool arguments must be an object")
  }
  if tool == "read_file" {
    match
      check_unknown(fields, ["path", "max_lines", "encoding", "options"], "$") {
      Some(d) => return d
      None => ()
    }
    match check_path(fields) {
      Some(d) => return d
      None => ()
    }
    match check_read_options(fields) {
      Some(d) => d
      None => Allow
    }
  } else if tool == "delete_file" {
    match check_unknown(fields, ["path"], "$") {
      Some(d) => return d
      None => ()
    }
    match check_path(fields) {
      Some(d) => d
      None =>
        RequireApproval(
          "$.path: delete_file is destructive; a human must approve before execution",
        )
    }
  } else {
    Deny("$: unknown tool \"\{tool}\"; check the available tool list")
  }
}

///|
pub fn format_decision(d : Decision) -> String {
  match d {
    Allow => "Allow"
    RequireApproval(reason) => "RequireApproval(\{reason})"
    Deny(reason) => "Deny(\{reason})"
  }
}
