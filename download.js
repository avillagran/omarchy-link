.pragma library

// The phone chooses the file name, so treat it as untrusted: keep only its last
// path component, without control or bidirectional characters or leading dots.
function safeName(name) {
  const base = String(name || "").split(/[\/\\]/).pop()
    .replace(/[\u0000-\u001f\u007f-\u009f\u061c\u200e\u200f\u2028-\u202e\u2066-\u2069]/g, "")
    .replace(/^[.\s]+/, "")
    .trim()
  // File systems limit names to 255 bytes; 60 UTF-16 units leave room for
  // multi-byte text and the numeric suffix added by --no-clobber.
  if (base.length <= 60) return base || "download"
  const dot = base.lastIndexOf(".")
  const ext = dot > 0 && base.length - dot <= 12 ? base.slice(dot) : ""
  return base.slice(0, 60 - ext.length) + ext
}

// Argument vector for Process. No shell is involved, so nothing is expanded.
function command(home, url, name) {
  return ["curl", "--silent", "--show-error", "--fail", "--globoff",
    "--proto", "=http", "--create-dirs", "--no-clobber",
    "--output", home + "/Downloads/" + safeName(name), "--url", url]
}
