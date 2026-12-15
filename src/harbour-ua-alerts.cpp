/*
 * harbour-ua-alerts - entry point
 *
 * SailfishApp::application() creates the QGuiApplication and sets the
 * application name/version/organisation; SailfishApp::pathTo() resolves
 * files inside /usr/share/harbour-ua-alerts.
 */

#include <sailfishapp.h>

#include <QGuiApplication>
#include <QQuickView>
#include <QScopedPointer>

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> app(SailfishApp::application(argc, argv));
    QScopedPointer<QQuickView> view(SailfishApp::createView());

    view->setSource(SailfishApp::pathTo("qml/harbour-ua-alerts.qml"));
    view->show();

    return app->exec();
}
