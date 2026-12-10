#!/bin/sh
# The aligned allocation operators (operator new/delete taking std::align_val_t)
# are part of the C++17 ABI. macOS programs and frameworks link them from
# libc++abi.dylib, so the library has to export them.
#
#   aligned-new-delete.sh <path-to-libc++abi.dylib>
#
# The nothrow-less new and new[] live in the __lcxx_override section, which nm
# lists as S; the rest are in __text (T).
#
# Exits non-zero when any of the operators is missing. The sized aligned delete
# (__ZdlPvmSt11align_val_t) is the one Xcode's CarbonCore asks for.
set -u

LIB=${1:?usage: aligned-new-delete.sh <libc++abi.dylib>}
NM=${NM:-llvm-nm}

fails=0
check() {
	if "$NM" "$LIB" 2>/dev/null | grep -qE "[TS] $1\$"; then
		echo "ok   $1"
	else
		echo "FAIL $1"
		fails=$((fails + 1))
	fi
}

check __ZnwmSt11align_val_t
check __ZnamSt11align_val_t
check __ZnwmSt11align_val_tRKSt9nothrow_t
check __ZnamSt11align_val_tRKSt9nothrow_t
check __ZdlPvSt11align_val_t
check __ZdaPvSt11align_val_t
check __ZdlPvmSt11align_val_t
check __ZdaPvmSt11align_val_t
check __ZdlPvSt11align_val_tRKSt9nothrow_t
check __ZdaPvSt11align_val_tRKSt9nothrow_t

if [ "$fails" -ne 0 ]; then
	echo "$fails aligned allocation operator(s) missing"
	exit 1
fi

echo "all aligned allocation operators are exported"
