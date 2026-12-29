#!/bin/sh

tiling_revamped_dir=$(cd "$(dirname "$0")" && pwd)
"${tiling_revamped_dir}/bin/tiling-revamped" apply
