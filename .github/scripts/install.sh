#!/bin/sh
set -eu

prefix=${1:?prefix required}
tool=${2:?tool required}
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "${root}"

mkdir -p "${prefix}/share/${tool}" "${prefix}/bin" "${prefix}/share/man/man1" "${prefix}/share/bash-completion/completions" "${prefix}/share/zsh/site-functions" "${prefix}/share/fish/vendor_completions.d"
rm -rf "${prefix}/share/${tool}/bin" "${prefix}/share/${tool}/lib"
cp -R bin lib "${prefix}/share/${tool}/"
cp -f "man/${tool}.1" "${prefix}/share/man/man1/${tool}.1"
cp -f "completions/${tool}.bash" "${prefix}/share/bash-completion/completions/${tool}"
cp -f "completions/_${tool}" "${prefix}/share/zsh/site-functions/_${tool}"
cp -f "completions/${tool}.fish" "${prefix}/share/fish/vendor_completions.d/${tool}.fish"
printf '%s\n' '#!/bin/sh' "exec \"${prefix}/share/${tool}/bin/${tool}\" \"\$@\"" >"${prefix}/bin/${tool}"
chmod 755 "${prefix}/bin/${tool}"
