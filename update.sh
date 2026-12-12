#!/bin/bash
set -e
rm -f Packages Packages.bz2 Packages.gz
dpkg-scanpackages -m ./debs /dev/null > Packages
bzip2 -fk Packages
gzip -fk Packages
echo "Indice repo aggiornato!"
