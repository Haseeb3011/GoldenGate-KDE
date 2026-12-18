// Shows Qt Widgets the way Kvantum draws them, so slider and menu changes can be checked in the
// isolated session without clicking anything.
//   widgets-test sliders [out.png]   sliders at rest, held and disabled, saved with grab()
//   widgets-test menu                a popup menu over the desktop (screenshot it with spectacle)
//   widgets-test tip                 a tooltip over the desktop
//   widgets-test popups <colour|image>   a menu and a tooltip as real windows over that background (popups.sh)
#include <QApplication>
#include <QGridLayout>
#include <QLabel>
#include <QMenu>
#include <QMouseEvent>
#include <QSlider>
#include <QStyle>
#include <QStyleOptionSlider>
#include <QTimer>
#include <QToolTip>
#include <QPainter>
#include <QPixmap>
#include <QWidget>

static void hold(QSlider *s)
{
    QStyleOptionSlider o;
    o.initFrom(s);
    o.orientation = s->orientation();
    o.minimum = 0; o.maximum = 100;
    o.sliderPosition = o.sliderValue = s->value();
    o.tickPosition = s->tickPosition();
    o.tickInterval = s->tickInterval();
    o.upsideDown = s->orientation() == Qt::Vertical;
    o.subControls = QStyle::SC_All;
    const QPoint p = s->style()->subControlRect(QStyle::CC_Slider, &o, QStyle::SC_SliderHandle, s).center();
    QMouseEvent e(QEvent::MouseButtonPress, p, s->mapToGlobal(p), Qt::LeftButton, Qt::LeftButton, Qt::NoModifier);
    QApplication::sendEvent(s, &e);
}

int main(int argc, char **argv)
{
    QApplication app(argc, argv);
    const QString mode = argc > 1 ? argv[1] : "sliders";

    if (mode == "menugrab") {
        // Offscreen: paint the menu with Kvantum onto a transparent pixmap (argv[2] = out.png), so the
        // tint and the edge can be checked on any backdrop without a compositor.
        auto *m = new QMenu;
        m->addAction("Create New");
        m->addAction("Paste");
        m->addSeparator();
        auto *c = m->addAction("Show hidden files");
        c->setCheckable(true);
        c->setChecked(true);
        m->addAction("Display Settings");
        m->addMenu("Sort By")->addAction("Name");
        m->addAction("Configure Desktop");
        m->setAttribute(Qt::WA_TranslucentBackground);
        m->ensurePolished();
        m->resize(m->sizeHint());
        QPixmap px(m->size() * 2);
        px.setDevicePixelRatio(2);
        px.fill(Qt::transparent);
        m->render(&px);
        px.save(argc > 2 ? argv[2] : "menu.png");
        return 0;
    }

    if (mode == "popups") {
        // Real windows: Kvantum then draws the menu and the tooltip with their shadow, from other SVG elements
        // (menu-shadow-*, tooltip-shadow-*) than menugrab shows.
        struct Back : QWidget {
            QString bg;
            void paintEvent(QPaintEvent *) override
            {
                QPainter p(this);
                const QPixmap px(bg.startsWith('#') ? QString() : bg);
                px.isNull() ? p.fillRect(rect(), QColor(bg)) : p.drawPixmap(rect(), px, px.rect());
            }
        } w;
        w.bg = argc > 2 ? argv[2] : "#242424";
        w.setWindowTitle("widgets-test");
        w.showFullScreen();
        QTimer::singleShot(300, [&w] {
            auto *m = new QMenu(&w);
            m->addAction("Create New");
            m->addAction("Open With...");
            m->addSeparator();
            m->addMenu("Sort By")->addAction("Name");
            m->addAction("Properties");
            m->setWindowFlags(Qt::ToolTip | Qt::FramelessWindowHint);     // a popup needs an input serial
            m->setAttribute(Qt::WA_TranslucentBackground);
            m->move(w.mapToGlobal(QPoint(60, 50)));
            m->show();
            // Qt counts a real popup as active. This window is not one, and Kvantum would draw its text in the
            // paler colour for inactive windows.
            QT_WARNING_PUSH QT_WARNING_DISABLE_DEPRECATED
            QApplication::setActiveWindow(m);
            QT_WARNING_POP
            QToolTip::showText(w.mapToGlobal(QPoint(300, 60)), "A tooltip, for comparison", &w, QRect(), 600000);
        });
        return app.exec();
    }

    if (mode == "tip") {
        QWidget w;
        w.setWindowTitle("widgets-test");
        w.resize(420, 260);
        w.show();
        QTimer::singleShot(1500, [&w] {
            QToolTip::showText(QPoint(300, 60) + w.mapToGlobal(QPoint(0, 0)), "A tooltip, for comparison", &w);
        });
        return app.exec();
    }

    if (mode == "menu") {
        QWidget w;
        w.setWindowTitle("widgets-test");
        w.resize(420, 260);
        w.show();
        w.activateWindow();
        QTimer::singleShot(1500, [&w] {
            auto *m = new QMenu(&w);
            m->addAction("Create New");
            m->addAction("Paste");
            m->addSeparator();
            auto *c = m->addAction("Show hidden files");
            c->setCheckable(true);
            c->setChecked(true);
            m->addAction("Display Settings");
            m->addMenu("Sort By")->addAction("Name");
            m->addAction("Configure Desktop");
            // A real popup needs an input serial on Wayland, which a script cannot produce. Show the
            // menu as a plain frameless window instead; Kvantum styles and blurs it the same way.
            m->setWindowFlags(Qt::ToolTip | Qt::FramelessWindowHint);
            m->setAttribute(Qt::WA_TranslucentBackground);
            m->move(QPoint(40, 40) + w.mapToGlobal(QPoint(0, 0)));
            m->show();
        });
        return app.exec();
    }

    // Every tick position, horizontal and vertical: Kvantum turns the handle differently for each (DEV-12)
    QWidget w;
    w.setWindowTitle("widgets-test");
    auto *g = new QGridLayout(&w);
    g->setContentsMargins(20, 14, 20, 14);
    QList<QSlider *> held;
    const QList<std::pair<QString, QSlider::TickPosition>> ticks = {
        {"No ticks", QSlider::NoTicks}, {"Ticks below / right", QSlider::TicksBelow},
        {"Ticks above / left", QSlider::TicksAbove}, {"Both", QSlider::TicksBothSides}};
    const QStringList states = {"Rest", "Held", "Disabled"};
    auto make = [&](Qt::Orientation o, QSlider::TickPosition p, int state) {
        auto *s = new QSlider(o);
        s->setRange(0, 100);
        s->setValue(55);
        s->setTickInterval(10);
        s->setTickPosition(p);
        o == Qt::Horizontal ? s->setMinimumWidth(190) : s->setMinimumHeight(150);
        if (state == 1) held << s;
        s->setEnabled(state != 2);
        return s;
    };
    for (int c = 0; c < 3; c++) g->addWidget(new QLabel(states[c]), 0, 1 + c);
    for (int i = 0; i < ticks.size(); i++) {
        g->addWidget(new QLabel(ticks[i].first), 1 + i, 0);
        for (int c = 0; c < 3; c++) g->addWidget(make(Qt::Horizontal, ticks[i].second, c), 1 + i, 1 + c);
        for (int c = 0; c < 2; c++) g->addWidget(make(Qt::Vertical, ticks[i].second, c), 0, 4 + i * 2 + c, 5, 1);
    }
    w.show();
    QTimer::singleShot(300, [&] {
        for (auto *s : held) hold(s);
        QTimer::singleShot(300, [&] {
            if (argc > 2) {
                w.grab().save(argv[2]);
                QApplication::quit();
            }
        });
    });
    return app.exec();
}
