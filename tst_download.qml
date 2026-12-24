// Run with: QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tst_download.qml
import QtQuick
import QtTest
import "download.js" as Download

TestCase {
  name: "Download"

  function test_safeName_data() {
    return [
      { tag: "plain", input: "photo 1.jpg", expected: "photo 1.jpg" },
      { tag: "traversal", input: "../../.bashrc", expected: "bashrc" },
      { tag: "backslash", input: "..\\..\\x.txt", expected: "x.txt" },
      { tag: "dots", input: "..", expected: "download" },
      { tag: "empty", input: "", expected: "download" },
      { tag: "control", input: "a\n\u202eb.txt", expected: "ab.txt" }
    ]
  }
  function test_safeName(data) { compare(Download.safeName(data.input), data.expected) }

  function test_longNameKeepsExtension() {
    const name = Download.safeName("x".repeat(400) + ".jpeg")
    compare(name.length, 60)
    verify(name.endsWith(".jpeg"))
  }

  function test_shellSyntaxStaysOneArgument() {
    const name = "a\"; $(touch pwned) `id`.txt"
    const args = Download.command("/home/u", "http://127.0.0.1:1/f", name)
    compare(args[0], "curl")
    compare(args[args.indexOf("--output") + 1], "/home/u/Downloads/" + name)
    compare(args[args.length - 1], "http://127.0.0.1:1/f")
  }
}
