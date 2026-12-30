#include "filemanager1.hpp"

#include <QCoreApplication>
#include <QtDBus/QDBusConnection>
#include <QFileInfo>
#include <QJSEngine>
#include <QUrl>

namespace {
  constexpr const char* serviceName = "org.freedesktop.FileManager1";
  constexpr const char* objectPath = "/org/freedesktop/FileManager1";

  QString toLocalPath(const QString& uriOrPath) {
    const QUrl url(uriOrPath);
    return url.isLocalFile() ? url.toLocalFile() : uriOrPath;
  }
} // namespace

FileManager1* FileManager1::create(QQmlEngine *, QJSEngine *) {
  static FileManager1* instance = new FileManager1(QCoreApplication::instance());
  QJSEngine::setObjectOwnership(instance, QJSEngine::CppOwnership);
  return instance;
}

FileManager1::FileManager1(QObject* parent) : QObject(parent) {
  QDBusConnection bus = QDBusConnection::sessionBus();
  if (!bus.registerObject(QString::fromLatin1(objectPath), this, QDBusConnection::ExportAllSlots))
    qWarning("FileManager1: could not export %s", objectPath);
  if (!bus.registerService(QString::fromLatin1(serviceName)))
    qWarning("FileManager1: %s is already taken", serviceName);
}

void FileManager1::ShowFolders(const QStringList& uris, const QString&) {
  if (uris.isEmpty()) return;
  emit showFolderRequested(toLocalPath(uris.first()));
}

void FileManager1::ShowItems(const QStringList& uris, const QString&) {
  if (uris.isEmpty()) return;
  const QFileInfo info(toLocalPath(uris.first()));
  emit showItemRequested(info.absolutePath(), info.fileName());
}

/**
 * No properties functionality yet.
 */
void FileManager1::ShowItemProperties(const QStringList& uris, const QString& startupId) {
  ShowItems(uris, startupId);
}
