#!/bin/bash

# Pass DreamDaemon output through unchanged, prefixing "BUG:" lines with a timestamp.
# Flushes after every line so nothing is held back if the server crashes.
exec awk '
  /^BUG:/ { print strftime("[%H:%M:%S] ") $0; fflush(); next }
          { print; fflush() }
'
