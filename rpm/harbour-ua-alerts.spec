Name: harbour-ua-alerts
Summary: Air raid alerts for Ukraine
Version: 0.1.0
Release: 1
Group: Qt/Qt
License: MIT
URL: https://github.com/Nokius/harbour-ua-alerts
Source0: %{name}-%{version}.tar.bz2

# One tag per line: rpm spec has no multi-line continuation.
BuildRequires: pkgconfig(sailfishapp) >= 1.0.2
BuildRequires: pkgconfig(Qt5Core)
BuildRequires: pkgconfig(Qt5Qml)
BuildRequires: pkgconfig(Qt5Quick)
BuildRequires: desktop-file-utils

Requires: sailfishsilica-qt5 >= 0.10.9
Requires: qt5-qtdeclarative
Requires: qt5-qtmultimedia
Requires: nemo-qml-plugin-configuration-qt5
Requires: nemo-qml-plugin-notifications-qt5

%description
harbour-ua-alerts shows live air raid, drone and missile alerts for the
oblasts of Ukraine, using the public alerts.in.ua API.

Features:
- colour-coded map of the Ukrainian oblasts
- pick one or several regions to follow
- system notifications and an alert sound
- cover that shows the current alert level

This is a supplementary tool. It is not an official alert system and must
not be the only source of warnings.

%prep
%autosetup -n %{name}-%{version}

%build
%qmake5
make %{?_smp_mflags}

%install
%qmake5_install

# Map asset: the canonical colour-able SVG. At runtime the same geometry is
# drawn from %{_datadir}/%{name}/qml/js/UkraineRegions.js
install -d %{buildroot}%{_datadir}/%{name}/map
install -m 644 resources/map/ukraine.svg %{buildroot}%{_datadir}/%{name}/map/ukraine.svg

# Alert sounds (referenced by absolute path from AlertSound.qml)
install -d %{buildroot}%{_datadir}/%{name}/sounds
for f in air_raid drone missile artillery notification; do
    install -m 644 sounds/$f.wav %{buildroot}%{_datadir}/%{name}/sounds/$f.wav
done

%files
%defattr(-,root,root,-)
%{_bindir}/%{name}
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/86x86/apps/%{name}.png
%{_datadir}/icons/hicolor/108x108/apps/%{name}.png
%{_datadir}/icons/hicolor/128x128/apps/%{name}.png
%{_datadir}/icons/hicolor/172x172/apps/%{name}.png
