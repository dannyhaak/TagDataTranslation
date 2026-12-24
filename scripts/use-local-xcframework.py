"""Point the binary target of a Package.swift at an XCFramework next to it."""
import re
import sys

path = sys.argv[1]
text = open(path).read()
text, count = re.subn(
    r'(?m)^( *)(?://.*\n *)?url: "[^"]*",\n *checksum: "[^"]*"',
    r'\1path: "TagDataTranslation.xcframework"',
    text,
)
if count != 1:
    sys.exit("expected exactly one binary target")
open(path, "w").write(text)
