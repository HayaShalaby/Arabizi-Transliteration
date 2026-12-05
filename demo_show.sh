#!/bin/bash
cd "$(dirname "$0")"
bash demo.sh "$@" 2>/dev/null | grep -- ' -> ' | python -c "import sys,arabic_reshaper;from bidi.algorithm import get_display;[print(get_display(arabic_reshaper.reshape(l.rstrip()))) for l in sys.stdin]"
