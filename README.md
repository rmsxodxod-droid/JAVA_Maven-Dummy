# JAVA-Maven-Dummy based on

[jenkins-docs/simple-java-maven-app: For an introductory tutorial on how to use Jenkins to build a simple Java application with Maven.](https://github.com/jenkins-docs/simple-java-maven-app)

Demo-Case002 to test the impact of using a locally modified open source dependency.
====

This case uses Apache Commons Numbers Core 1.3 with one added display method,
`DD.toLabeledString()`. Numerical behavior stays unchanged. The variant is
installed only into the local Maven repository under separate coordinates,
`org.example.apoapsis:commons-numbers-core-example:1.3-demo.1`. It is not an
Apache release. The unmodified package is not an additional runtime dependency.

## Reproduce the demo

From the repository root, use JDK 21, Maven 3.9.9 or later, Bash, curl, unzip,
sha256sum and Git. The installer downloads the pinned public sources archive,
checks its SHA-256 and the extracted source and notice files, applies the patch,
and installs the variant in the local Maven repository.

```sh
./demo/modified-component/install-variant.sh
mvn clean verify
java -jar target/my-app-1.0-SNAPSHOT.jar
java -jar target/my-app-1.0-SNAPSHOT.jar --show-parts
```

Expected output of the last two commands, respectively:

```text
Hello World!
hi=1.0, lo=5.551115123125783E-17
```

Without installing the variant, the Maven build is expected to fail in a fresh
local repository; this is intentional. Nothing is published. For an isolated
local repository, pass the same `-Dmaven.repo.local=/absolute/path` to the
installer and Maven commands.

## Expected inventory

Run `mvn dependency:tree -Dscope=runtime` and compare the resolved variant with
[the source patch](demo/modified-component/label-parts.patch) and
[the expected SPDX 2.3 excerpt](demo/modified-component/expected-sbom-excerpt.json).
The app depends on the variant; the variant descends from the pinned upstream
source archive. Coordinates and hashes identify the artifacts, but the verified
source patch establishes the modification. The SPDX example is hand-written,
not a complete SBOM or an assessment of license obligation fulfilment.

## Licensing

The patch contains Apache-2.0 source context from Apache Commons Numbers Core
1.3 and identifies the local modification in the changed file. The modified
component retains the original Apache License 2.0 LICENSE and NOTICE.
The other original demo files follow the dummy repository's MIT license; the
SPDX document's data license is CC0-1.0.

The case description can move to the doc branch in a separate PR to follow
the dummy repository documentation convention.
