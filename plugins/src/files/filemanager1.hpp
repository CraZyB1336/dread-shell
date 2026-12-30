#pragma once

#include <QObject>
#include <QStringList>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

class FileManager1 : public QObject {
  Q_OBJECT
  QML_ELEMENT
  QML_SINGLETON
  Q_CLASSINFO("D-Bus Interface", "org.freedesktop.FileManager1")

  public:
    static FileManager1* create(QQmlEngine*, QJSEngine*);

  public slots:
    void ShowFolders(const QStringList& uris, const QString& startupId);
    void ShowItems(const QStringList& uris, const QString& startupId);
    void ShowItemProperties(const QStringList& uris, const QString& startupId);

  signals:
    void showFolderRequested(const QString& path);
    void showItemRequested(const QString& folder, const QString& name);

  private:
    explicit FileManager1(QObject* parent = nullptr);
};
