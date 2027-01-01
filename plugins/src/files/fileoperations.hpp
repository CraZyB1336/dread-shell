#pragma once

#include <QObject>
#include <QStringList>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

class FileOperations : public QObject {
  Q_OBJECT
  QML_ELEMENT
  QML_SINGLETON

  Q_PROPERTY(bool canPaste READ canPaste NOTIFY canPasteChanged)
  Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)

  public:
    static FileOperations* create(QQmlEngine*, QJSEngine*);

    bool canPaste() const;
    bool busy() const { return operationBusy; }

    Q_INVOKABLE void copy(const QStringList& paths);
    Q_INVOKABLE void cut(const QStringList& paths);
    Q_INVOKABLE void paste(const QString& targetFolder);

  signals:
    void canPasteChanged();
    void busyChanged();
    void pasteFinished(const QStringList& failed);

  private:
    explicit FileOperations(QObject* parent = nullptr);
    void putOnClipboard(const QStringList& paths, bool cut);
    void setBusy(bool busy);

    bool operationBusy = false;
};
