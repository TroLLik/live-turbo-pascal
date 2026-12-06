#!/bin/sh
# Build LIVE.PAS with Free Pascal (brew install fpc; needs XQuartz)
cd "$(dirname "$0")" && mkdir -p build &&
fpc -Mtp -Fucompat -Fl/opt/X11/lib -FEbuild -olive LIVE.PAS && echo "run: ./build/live"
