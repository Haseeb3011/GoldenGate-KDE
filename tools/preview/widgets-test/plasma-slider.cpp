// plasma-slider <file.qml> <out.png> : shows the file, presses the slider named "held" and saves the window.
// The press is a real mouse event sent to the window, so the slider enters its own pressed state.
#include <QGuiApplication>
#include <QMouseEvent>
#include <QQuickItem>
#include <QQuickView>
#include <QTimer>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    QQuickView w;
    w.setSource(QUrl::fromLocalFile(argv[1]));
    if (w.status() != QQuickView::Ready) {
        for (const auto &e : w.errors()) qWarning() << e.toString();
        return 1;
    }
    w.show();
    auto *held = w.rootObject()->findChild<QQuickItem *>("held");
    auto *handle = held->property("handle").value<QQuickItem *>();
    bool pressed = false;
    int tries = 0;
    QTimer t;
    QObject::connect(&t, &QTimer::timeout, [&] {
        if (++tries > 400) { qWarning() << "the slider never reached its held state"; app.exit(1); return; }
        if (!w.isExposed()) return;
        if (!pressed) {
            const QPointF p = handle->mapToScene(QPointF(handle->width() / 2, handle->height() / 2));
            QMouseEvent move(QEvent::MouseMove, p, w.mapToGlobal(p), Qt::NoButton, Qt::NoButton, Qt::NoModifier);
            QCoreApplication::sendEvent(&w, &move);
            QMouseEvent press(QEvent::MouseButtonPress, p, w.mapToGlobal(p), Qt::LeftButton, Qt::LeftButton, Qt::NoModifier);
            QCoreApplication::sendEvent(&w, &press);
            pressed = held->property("pressed").toBool();
            return;
        }
        if (handle->childItems().last()->opacity() < 1) return;      // the hover ring is still fading in
        app.exit(w.grabWindow().save(argv[2]) ? 0 : 1);
    });
    t.start(10);
    return app.exec();
}
