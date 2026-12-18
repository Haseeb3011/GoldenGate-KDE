// Shows Qt Widgets the way Kvantum draws them, so slider and menu changes can be checked in the
// isolated session without clicking anything.
//   widgets-test sliders [out.png]   sliders in several states (one held down), saved with grab()
//   widgets-test menu                a popup menu over the desktop (screenshot it with spectacle)
//   widgets-test tip                 a tooltip over the desktop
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
#include <QPixmap>
#include <QWidget>

static QSlider *slider(Qt::Orientation o, int value, QSlider::TickPosition ticks, bool enabled = true)
{
    auto *s = new QSlider(o);
    s->setRange(0, 100);
    s->setValue(value);
    s->setTickPosition(ticks);
    s->setTickInterval(10);
    s->setEnabled(enabled);
    return s;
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

    QWidget w;
    w.setWindowTitle("widgets-test");
    auto *g = new QGridLayout(&w);
    g->setContentsMargins(28, 24, 28, 24);
    g->setVerticalSpacing(14);
    g->addWidget(new QLabel("Icon size:"), 0, 0, 1, 2);
    g->addWidget(slider(Qt::Horizontal, 40, QSlider::TicksBelow), 1, 0);
    g->addWidget(new QLabel("40 px"), 1, 1);
    g->addWidget(new QLabel("No ticks:"), 2, 0, 1, 2);
    g->addWidget(slider(Qt::Horizontal, 65, QSlider::NoTicks), 3, 0);
    g->addWidget(new QLabel("Held down:"), 4, 0, 1, 2);
    QSlider *held = slider(Qt::Horizontal, 50, QSlider::NoTicks);
    g->addWidget(held, 5, 0);
    g->addWidget(new QLabel("Disabled:"), 6, 0, 1, 2);
    g->addWidget(slider(Qt::Horizontal, 30, QSlider::TicksBelow, false), 7, 0);
    auto *v1 = slider(Qt::Vertical, 60, QSlider::NoTicks);
    auto *v2 = slider(Qt::Vertical, 35, QSlider::TicksRight);
    v1->setMinimumHeight(170);
    v2->setMinimumHeight(170);
    g->addWidget(v1, 0, 2, 8, 1);
    g->addWidget(v2, 0, 3, 8, 1);
    w.resize(560, 380);
    w.show();
    QTimer::singleShot(800, [&] {
        // press the handle of the "held down" slider and keep it pressed
        QStyleOptionSlider opt;
        opt.initFrom(held);
        opt.orientation = Qt::Horizontal;
        opt.minimum = 0; opt.maximum = 100; opt.sliderPosition = opt.sliderValue = 50;
        opt.subControls = QStyle::SC_All;
        QRect r = held->style()->subControlRect(QStyle::CC_Slider, &opt, QStyle::SC_SliderHandle, held);
        QMouseEvent ev(QEvent::MouseButtonPress, r.center(), held->mapToGlobal(r.center()),
                       Qt::LeftButton, Qt::LeftButton, Qt::NoModifier);
        QApplication::sendEvent(held, &ev);
    });
    QTimer::singleShot(1800, [&] {
        if (argc > 2) {
            w.grab().save(argv[2]);
            QApplication::quit();
        }
    });
    return app.exec();
}
