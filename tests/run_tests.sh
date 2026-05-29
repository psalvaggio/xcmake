#!/usr/bin/env bash

set -eou pipefail

cd "$(dirname "$0")"

failed=0
for t in $(find . -name "test_*.cmake"); do
  echo "$t"
  cmake -P "$t" || failed=1
  echo ""
done

if [ $failed -ne 0 ]; then
  echo "Unit test failures!"
  exit 1
else
  echo "Unit tests passed!"
fi
