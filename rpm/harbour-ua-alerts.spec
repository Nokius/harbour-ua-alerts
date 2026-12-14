Name: harbour-ua-alerts
Version: 0.1.0
Release: 1
Summary: Real-time air raid alerts for Ukraine
Group: Qt/Qt
License: MIT
URL: https://github.com/Nokius/harbour-ua-alerts
Vendor: Nokius
Packager: Nokius
Source: %{name}-%{version}.tar.bz2

BuildRequires: 
  sailfish-silica-devel
  qt5-qtdeclarative-devel
  qt5-qtdeclarative-imports
  qt5-qtmultimedia-devel
  nemo-configuration-devel
  nemo-notifications-devel
  sailfishapp-devel

Requires:
  sailfish-silica
  qt5-qtdeclarative
  qt5-qtmultimedia
  nemo-configuration
  nemo-notifications
  sailfishapp

%description
harbour-ua-alerts is a SailfishOS application providing real-time
air raid alerts for Ukraine via alerts.in.ua API.

%prep
%setup -q -n %{name}

%build
%qmake_cflags
%qmake
%make

%install
%qmake_install
mkdir -p %{buildroot}/usr/share/icons/hicolor/86x86/apps
mkdir -p %{buildroot}/usr/share/icons/hicolor/128x128/apps
mkdir -p %{buildroot}/usr/share/icons/hicolor/172x172/apps
mkdir -p %{buildroot}/usr/share/applications
mkdir -p %{buildroot}/usr/share/harbour-ua-alerts
mkdir -p %{buildroot}/usr/share/harbour-ua-alerts/sounds

install -m 644 icons/86x86/harbour-ua-alerts.png %{buildroot}/usr/share/icons/hicolor/86x86/apps/
install -m 644 icons/128x128/harbour-ua-alerts.png %{buildroot}/usr/share/icons/hicolor/128x128/apps/
install -m 644 icons/172x172/harbour-ua-alerts.png %{buildroot}/usr/share/icons/hicolor/172x172/apps/
install -m 644 harbour-ua-alerts.desktop %{buildroot}/usr/share/applications/
cp -r qml/* %{buildroot}/usr/share/harbour-ua-alerts/
cp -r resources %{buildroot}/usr/share/harbour-ua-alerts/
cp sounds/*.wav %{buildroot}/usr/share/harbour-ua-alerts/sounds/ 2>/dev/null || true

%files
%defattr(-,root,root,-)
/usr/bin/harbour-ua-alerts
/usr/share/harbour-ua-alerts
/usr/share/icons/hicolor/86x86/apps/harbour-ua-alerts.png
/usr/share/icons/hicolor/128x128/apps/harbour-ua-alerts.png
/usr/share/icons/hicolor/172x172/apps/harbour-ua-alerts.png
/usr/share/applications/harbour-ua-alerts.desktop

%changelog
* Sat Dec 14 2024 Nokius <nokius@users.noreply.github.com> - 0.1.0
- Initial release
