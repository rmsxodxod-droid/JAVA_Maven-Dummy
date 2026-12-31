#!/usr/bin/env bash
# Build the pinned, patched public source as a separate local Maven package.
# License: MIT (see the repository LICENSE.txt).
set -euo pipefail
here=$(CDPATH='' cd "$(dirname "$0")" && pwd)
mkdir -p "$here/target"
work=$(mktemp -d "$here/target/source.XXXXXX")
src="$work/commons-numbers-core-1.3-sources.jar"
curl --fail --location --silent --show-error \
    https://repo1.maven.org/maven2/org/apache/commons/commons-numbers-core/1.3/commons-numbers-core-1.3-sources.jar -o "$src"
if ! printf '%s  %s\n' 29f2fefc97a8c5ff6e00b68d8727a4a65f2c485c8c0f2432d044746c0fa10823 "$src" | sha256sum --check --status; then
    echo "The source archive does not match Apache Commons Numbers Core 1.3." >&2
    exit 1
fi
java="$work/src/main/java"
resources="$work/src/main/resources"
mkdir -p "$java" "$resources"
unzip -q "$src" 'org/apache/commons/numbers/core/*.java' -d "$java"
unzip -q "$src" META-INF/LICENSE META-INF/NOTICE -d "$resources"

# Check all extracted files before making the local change.
if [ "$(find "$java" -type f -name '*.java' | wc -l)" -ne 11 ]; then
    echo "Expected exactly eleven source files." >&2
    exit 1
fi
(
    cd "$java"
    sha256sum --check <<'HASHES'
eb9ca5b24d6ad47c40277320747b435f3fd6e2fe6726338f6840f513de4c9f4f  org/apache/commons/numbers/core/Addition.java
d91985cfe81eb2a9e44fe195cd84909d5a29f7336c23e5cd23242eded572da5d  org/apache/commons/numbers/core/ArithmeticUtils.java
6e9667b937efdf9c359346cff007f6564c09ed10d5f62239b153f5ff0ba0bb93  org/apache/commons/numbers/core/DD.java
6332070b7e840117e8df5b87dd95a319b0de9a196a287d93c5371e01ed406e77  org/apache/commons/numbers/core/DDMath.java
764c15aeedd55642a487a8f4bce09f8a5c9911f927da1b2dc1e3fc9dde162908  org/apache/commons/numbers/core/ExtendedPrecision.java
fc5d9939f49fb67ba73bbd786edbec5b25362bd0583b17260800bac4543307f0  org/apache/commons/numbers/core/Multiplication.java
1233659ffe96c90a2610741c73c8f943a90b351164d06caaf13eeab3a7566113  org/apache/commons/numbers/core/NativeOperators.java
6dd301cad47e9c4f57adff1a64427ed6d0b1edad47e00e371bfee6e28668d1bf  org/apache/commons/numbers/core/Norm.java
3759a89fe8cdc0f2c23867388a710fe5ae1e703389789e8267de745095794a00  org/apache/commons/numbers/core/Precision.java
2c22b2f4211b8847628d6eedfa6296b7dae32e52f54d6f2ca5615d92d04bc833  org/apache/commons/numbers/core/Sum.java
4e2b0c4d62412820382402bb80a3641a20f12a98d4316f75b352d6df7c85320e  org/apache/commons/numbers/core/package-info.java
HASHES
)
(
    cd "$resources"
    sha256sum --check <<'HASHES'
c71d239df91726fc519c6eb72d318ec65820627232b2f796219e87dcf35d0ab4  META-INF/LICENSE
4433a818613bed8897391295e3ca83d093733d85cf1b4a37c4eaead08224727e  META-INF/NOTICE
HASHES
)
# Apply to the extracted source tree, not the dummy repository.
(
    cd "$here"
    prefix="target/$(basename "$work")/src/main/java"
    git apply --check --directory="$prefix" label-parts.patch
    git apply --directory="$prefix" label-parts.patch
    git apply --reverse --check --directory="$prefix" label-parts.patch
)
cp "$here/pom.xml" "$work/pom.xml"
mvn -q "$@" -f "$work/pom.xml" install
