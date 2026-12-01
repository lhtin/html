#!/bin/sh
# 用法: CHEZ_DIR=/path/to/ChezScheme ./run.sh ex1-fxplus.ss
#   CHEZ_DIR  : Chez Scheme 源码树 (已 make 且 make bootquick XM=trv64le)
#   CHEZ_HOST : 宿主机 machine type, 默认自动探测 (如 tarm64osx、ta6le)
set -e
cd "$(dirname "$0")"
CHEZ_DIR=${CHEZ_DIR:-/tmp/ChezScheme}
CHEZ_HOST=${CHEZ_HOST:-$(ls -d "$CHEZ_DIR"/t*/bin 2>/dev/null | head -1 | xargs dirname | xargs basename)}
export CHEZ_XPATCH="$CHEZ_DIR/xc-trv64le/s/xpatch"
export SCHEMEHEAPDIRS="$CHEZ_DIR/$CHEZ_HOST/boot/$CHEZ_HOST"
exec "$CHEZ_DIR/$CHEZ_HOST/bin/$CHEZ_HOST/scheme" -q rv64-lab.ss "$1" < /dev/null 2>&1
