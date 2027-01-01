# All emoji for the launcher: [emoji, name, other words], in the order of Unicode
{
  runCommand,
  python3,
  unicode-emoji,
  cldr-annotations,
}:
runCommand "emoji.json" { nativeBuildInputs = [ python3 ]; } ''
  python3 ${./emoji.py} ${unicode-emoji}/share/unicode/emoji/emoji-test.txt \
    ${cldr-annotations}/share/unicode/cldr/common/annotations/en.xml > $out
''
