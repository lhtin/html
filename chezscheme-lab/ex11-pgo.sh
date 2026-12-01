#!/bin/sh
# 例 11: 用 profile 数据驱动循环展开（$loop-unroll-limit 只对 profile 中的热循环生效）
#   第 1 步: 宿主机上带 source profile 编译并运行, 导出 sum.pd
#   第 2 步: 加载 RV64 交叉编译补丁和 sum.pd, 生成 RV64 代码
# 用法: CHEZ_DIR=/path/to/ChezScheme ./ex11-pgo.sh
set -e
cd "$(dirname "$0")"
CHEZ_DIR=${CHEZ_DIR:-/tmp/ChezScheme}
CHEZ_HOST=${CHEZ_HOST:-$(ls -d "$CHEZ_DIR"/t*/bin 2>/dev/null | head -1 | xargs dirname | xargs basename)}
export SCHEMEHEAPDIRS="$CHEZ_DIR/$CHEZ_HOST/boot/$CHEZ_HOST"
SCHEME="$CHEZ_DIR/$CHEZ_HOST/bin/$CHEZ_HOST/scheme"
WORK=$(mktemp -d)
cat > "$WORK/sum.ss" <<'EOF'
(define (sum n)
  (let loop ([i 0] [acc 0])
    (if (fx= i n) acc (loop (fx+ i 1) (fx+ acc i)))))
EOF
cd "$WORK"

"$SCHEME" -q <<'EOF'
(parameterize ([compile-profile 'source] [optimize-level 3] [compile-file-message #f])
  (compile-file "sum.ss" "sum-prof.so"))
(load "sum-prof.so")
(sum 100000)
(profile-dump-data "sum.pd")
(printf "第 1 步完成: 已导出 sum.pd\n")
EOF

CHEZ_XPATCH="$CHEZ_DIR/xc-trv64le/s/xpatch" "$SCHEME" -q <<'EOF'
(load (getenv "CHEZ_XPATCH"))
(profile-load-data "sum.pd")
(parameterize ([optimize-level 3] [compile-file-message #f] [print-gensym #f]
               [#%$loop-unroll-limit 1]
               [#%$assembly-output (current-output-port)])
  (compile-file "sum.ss" "sum-rv64.so"))
EOF
rm -rf "$WORK"
