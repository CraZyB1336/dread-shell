#pragma once

#include <QtDBus/QDBusContext>
#include <QtDBus/QDBusMessage>
#include <QtDBus/QDBusObjectPath>
#include <QHash>
#include <QObject>
#include <QStringList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

class PortalRequest : public QObject {
  Q_OBJECT
  Q_CLASSINFO("D-Bus Interface", "org.freedesktop.impl.portal.Request")

  public: 
    explicit PortalRequest(QObject* parent = nullptr) : QObject(parent) {}

  public slots:
    void Close() { emit closeRequested(); }
  
  signals:
    void closeRequested();
};

class FileChooserPortal : public QObject, protected QDBusContext {
  Q_OBJECT
  QML_ELEMENT
  QML_SINGLETON
  Q_CLASSINFO("D-Bus Interface", "org.freedesktop.impl.portal.FileChooser")

  public:
    static FileChooserPortal* create(QQmlEngine*, QJSEngine*);

    Q_INVOKABLE void accept(const QString& handle, const QStringList& paths);
    Q_INVOKABLE void cancel(const QString& handle);

  public slots:
    uint OpenFile(
      const QDBusObjectPath& handle, 
      const QString& appId, 
      const QString& parentWindow,
      const QString& title,
      const QVariantMap& options,
      QVariantMap& results
    );

    uint SaveFile(
      const QDBusObjectPath& handle, 
      const QString& appId, 
      const QString& parentWindow,
      const QString& title,
      const QVariantMap& options,
      QVariantMap& results
    );
  
  signals:
    void openRequested(
      const QString& handle, 
      const QString& title,
      const QString& folder,
      bool multiple,
      bool directory,
      const QString& acceptLabel
    );

    void saveRequested(
      const QString& handle, 
      const QString& title,
      const QString& folder,
      const QString& name,
      const QString& acceptLabel
    );

    void closed(const QString& handle);

  private:
    explicit FileChooserPortal(QObject* parent = nullptr);

    struct Pending {
      QDBusMessage message;
      PortalRequest* request = nullptr;
    };

    void begin(const QString& handle);
    void finish(const QString& handle, uint response, const QVariantMap& results = {});

    QHash<QString, Pending> pending;
};
