import harbour-ua-alerts

TARGET = harbour-ua-alerts

CONFIG += qt warn_on
CONFIG += sailfishapp_qml

sailfishapp_icons.files = $$OUT_PWD/app/icons/86x86/harbour-ua-alerts.png
sailfishapp_icons.path = /usr/share/icons/hicolor/86x86/apps
INSTALLS += sailfishapp_icons

sailfishapp_icons128.files = $$OUT_PWD/app/icons/128x128/harbour-ua-alerts.png
sailfishapp_icons128.path = /usr/share/icons/hicolor/128x128/apps
INSTALLS += sailfishapp_icons128

sailfishapp_icons172.files = $$OUT_PWD/app/icons/172x172/harbour-ua-alerts.png
sailfishapp_icons172.path = /usr/share/icons/hicolor/172x172/apps
INSTALLS += sailfishapp_icons172

sailfishapp_desktop.files = harbour-ua-alerts.desktop
sailfishapp_desktop.path = /usr/share/applications
INSTALLS += sailfishapp_desktop

# QML files
qml.files = qml \
    sounds \
    resources
qml.path = /usr/share/$$TARGET

# Translations
lupdate_options = -no-ui-lines -no-locations
lupdate_only {
    TRANSLATIONS += resources/translations/harbour-ua-alerts.ts \
                    resources/translations/harbour-ua-alerts-uk.ts \
                    resources/translations/harbour-ua-alerts-en.ts
}

# SailfishApp
sailfishapp.path = /usr/bin
sailfishapp.files = launcher
INSTALLS += sailfishapp
