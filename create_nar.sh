#!/usr/bin/env bash

# - - - - - - - - - -

NAME="demo_ghost"

# - - - - - - - - - -

set -e

workdir=$(realpath "$(dirname "${0}")")
pushd "${workdir}" > /dev/null

# Cleanup
rm -rf 'zig-out'

# Build
zig build -Drelease

# Copy files to a temporary directory
tempdir=$(mktemp -d)
cp -R 'public/.' "${tempdir}/"
cp -R '.ukagaka' "${tempdir}/"
cp -R 'zig-out/lib/.' "${tempdir}/ghost/master/"

# Create updates.txt
updates=$(mktemp)
pushd "${tempdir}" > /dev/null
echo 'charset,UTF-8' > "${updates}"
while IFS= read -r -d '' f
do
    echo -e "file,${f#./}\x01$(md5sum "${f}" | awk '{print $1}')\x01size=$(wc -c "${f}" | awk '{print $1}')\x01" >> "${updates}"
done < <(find . -type f -print0)
mv "${updates}" 'updates.txt'
cp 'updates.txt' 'ghost/master/'

# Create .nar
zip -r9 "${workdir}/${NAME}.nar" .

# Cleanup
rm -r "${tempdir}"

popd > /dev/null
popd > /dev/null
