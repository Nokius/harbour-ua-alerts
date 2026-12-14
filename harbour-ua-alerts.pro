# harbour-ua-alerts.pro
#
# Copyright (C) 2024 Nokius
#

TEMPLATE = app
CONFIG += qt warn_on
CONFIG += sailfishapp

TARGET = harbour-ua-alerts

# Input
SOURCES += src/harbour-ua-alerts.cpp

# Install rules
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

qml.files = qml \
    resources \
    sounds/*.wav
qml.path = /usr/share/$$TARGET
INSTALLS += qml
