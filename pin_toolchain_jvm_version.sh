#!/bin/bash
VENDOR="adoptium"

if [[ "$#" -eq 0 ]]; then
  echo "No JVM version set, run with ./pin_toolchain_jvm_version.sh 24..."
  exit
fi

JAVA_VERSION="$1"

update_project_gradle_files() {
  FILE="$1/build.gradle.kts"
  echo "Updating $FILE..."
  sed -E -i "s/JavaLanguageVersion\.of\([0-9]+\)/JavaLanguageVersion.of($JAVA_VERSION)/g" "$FILE"
}

echo "Using JVM Version $JAVA_VERSION (Vendor: $VENDOR)"
printf "Updating gradle/gradle-daemon-jvm.properties...\n\n"
./gradlew updateDaemonJvm --jvm-version="$JAVA_VERSION" --jvm-vendor="$VENDOR"
./gradlew --stop # kill stale daemons on the old JVM..."

echo ""
update_project_gradle_files "app"
printf "Testing gradle compilation...\n\n"
./gradlew assembleFullpermFossDebug
printf "\ntor-android is configured for java $JAVA_VERSION ($VENDOR)\n\n"

git status
