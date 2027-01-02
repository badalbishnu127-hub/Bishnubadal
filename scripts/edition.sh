#!/bin/sh
# Turns this checkout into another edition (used by the build). Usage: sh scripts/edition.sh 18
set -e; cd "$(dirname "$0")/.."; E="editions/$1"; R=android/app/src/main/res
cp "$E/eg.config.json" eg.config.json; cp -r "$E/res/." "$R/"
sed -i "s/applicationId \"com.educationguide.eg\"/applicationId \"com.educationguide.eg$1\"/" android/app/build.gradle
sed -i "s/>Education Guide</>Education Guide $1+</; s/>com.educationguide.eg</>com.educationguide.eg$1</" $R/values/strings.xml
