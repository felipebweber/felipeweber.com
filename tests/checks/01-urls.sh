# Every URL the site published before the redesign still exists.
while IFS= read -r url; do
  [ -n "$url" ] && assert_file "$REAL" "$url"
done < "$ROOT/tests/baseline-urls.txt"
