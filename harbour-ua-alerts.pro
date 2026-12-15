# harbour-ua-alerts.pro
#
# QML-only Sailfish OS application (CONFIG += sailfishapp_qml).
# No C++ sources are needed: libsailfishapp's prf installs the QML tree,
# the desktop file and the launcher wrapper.

TARGET = harbour-ua-alerts

CONFIG += sailfishapp_qml

# Installed to /usr/share/icons/hicolor/<size>/apps/
SAILFISHAPP_ICONS = 86x86 108x108 128x128 172x172

DISTFILES += \
    harbour-ua-alerts.desktop \
    rpm/harbour-ua-alerts.spec \
    rpm/harbour-ua-alerts.changes \
    resources/map/ukraine.svg \
    qml/components/AlertBanner.qml \
    qml/components/AlertItem.qml \
    qml/components/AlertNotifier.qml \
    qml/components/AlertSound.qml \
    qml/components/UkraineMap.qml \
    qml/cover/CoverPage.qml \
    qml/harbour-ua-alerts.qml \
    qml/pages/AboutPage.qml \
    qml/pages/LicensePage.qml \
    qml/pages/MainPage.qml \
    qml/pages/PrivacyPage.qml \
    qml/pages/RegionDetailsPage.qml \
    qml/pages/RegionSelectPage.qml \
    qml/pages/SettingsPage.qml \
    qml/pages/SoundSettingsPage.qml \
    qml/js/API.js \
    qml/js/Colors.js \
    qml/js/SettingsManager.js \
    qml/js/TokenManager.js \
    qml/js/UkraineRegions.js

# Alert sounds are installed by the spec file to
# /usr/share/harbour-ua-alerts/sounds (see AlertSound.qml).
OTHER_FILES += \
    sounds/air_raid.wav \
    sounds/drone.wav \
    sounds/missile.wav \
    sounds/artillery.wav \
    sounds/notification.wav

CONFIG(release, debug|release): DEFINES += QT_NO_DEBUG_OUTPUT
