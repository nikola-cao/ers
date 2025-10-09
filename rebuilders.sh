#!/bin/bash
# Path to your built .app bundle
APP_PATH="/Users/patrickguo/Library/Developer/Xcode/DerivedData/ers-dnmzzvpvyorbnlcyktzdikhroooj/Build/Products/Debug-iphonesimulator/ers.app"
# Your app’s bundle identifier
BUNDLE_ID="com.nikola.ers-game"

# Get the UDIDs of all booted simulators
booted_simulators=$(xcrun simctl list devices booted | grep -oE '[A-F0-9-]{36}')

for udid in $booted_simulators; do
    echo "Installing app on simulator $udid"
    xcrun simctl install "$udid" "$APP_PATH"
    echo "Launching app on simulator $udid"
    xcrun simctl launch "$udid" "$BUNDLE_ID"
done


