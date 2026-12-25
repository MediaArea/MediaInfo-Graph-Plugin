#!/bin/sh

if [ $# != 2 ]; then
    echo
    echo "Usage: mkdmg.sh appname version"
    echo
    exit 1
fi

APPNAME="$1"
VERSION="$2"

KIND="CLI"

APPNAME_lower=`echo ${APPNAME} |awk '{print tolower($0)}'`
KIND_lower=`echo ${KIND} |awk '{print tolower($0)}'`
SIGNATURE="MediaArea.net"
FILES="tmp-${APPNAME}_${KIND}"
FINALDMG="${APPNAME/ /}_${KIND}_${VERSION}_Mac.dmg"

# Clean up
rm -fr "${FILES}-Root"
rm -fr "${FILES}"
rm -f "${APPNAME}.pkg"
rm -f "${FINALDMG}"

echo
echo ========== Create the package ==========
echo

cp -R "Skel/${KIND}" "${FILES}"
mkdir -p "${FILES}/.background"
mkdir -p "${FILES}-Root/usr/local/lib"

cp Logo_White.icns "${FILES}/.background"

cp -Ra MacOS/* "${FILES}-Root/usr/local/lib"

codesign -f --deep --options=runtime  -s "Developer ID Application: ${SIGNATURE}" --verbose ${FILES}-Root/usr/local/lib/*.dylib ${FILES}-Root/usr/local/lib/graphviz/*.dylib
pkgbuild --root "${FILES}-Root" --identifier "net.mediaarea.${APPNAME_lower}.mac-${KIND_lower}" --sign "Developer ID Installer: ${SIGNATURE}" --version "${VERSION}" "${FILES}/${APPNAME_lower}.pkg"
codesign -f --deep --options=runtime -s "Developer ID Application: ${SIGNATURE}" --verbose "${FILES}/${APPNAME_lower}.pkg"

echo
echo ========== Create the disk image ==========
echo

if [ "$KIND" = "GUI" ]; then
    ln -s /Applications "${FILES}/Applications"
fi

hdiutil create "${FINALDMG}" -ov -fs HFS+ -format UDBZ -volname "${APPNAME}" -srcfolder "${FILES}"

codesign -f --deep --options=runtime -s "Developer ID Application: ${SIGNATURE}" --verbose "${FINALDMG}"

unset -v APPNAME APPNAME_lower KIND KIND_lower VERSION SIGNATURE
unset -v FINALDMG FILES
