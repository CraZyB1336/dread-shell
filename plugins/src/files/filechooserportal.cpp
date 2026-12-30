#include "filechooserportal.hpp"

#include <QCoreApplication>
#include <QtDBus/QDBusConnection>
#include <QFile>
#include <QFileInfo>
#include <QJSEngine>
#include <QUrl>

namespace {
  constexpr const char* serviceName = "org.freedesktop.impl.portal.desktop.dread";
  constexpr const char* objectPath = "/org/freedesktop/portal/desktop";
  constexpr uint responseSuccess = 0;
  constexpr uint responseCancelled = 1;
  constexpr uint responseOther = 2;

  /**
   * Paths from portal comes as null-terminated byte arrays.
   */
  QString pathOption(const QVariantMap& options, const QString& key) {
    QByteArray bytes = options.value(key).toByteArray();
    if (bytes.endsWith('\0')) bytes.chop(1);
    return QFile::decodeName(bytes);
  }
} // namespace

FileChooserPortal* FileChooserPortal::create(QQmlEngine *, QJSEngine *) {
  static auto* instance = new FileChooserPortal(QCoreApplication::instance());
  QJSEngine::setObjectOwnership(instance, QJSEngine::CppOwnership);
  return instance;
}

FileChooserPortal::FileChooserPortal(QObject* parent) : QObject(parent) {
  QDBusConnection bus = QDBusConnection::sessionBus();
  if (!bus.registerObject(QString::fromLatin1(objectPath), this, QDBusConnection::ExportAllSlots))
    qWarning("FileChooserPortal: could not export %s", objectPath);
  if (!bus.registerService(QString::fromLatin1(serviceName)))
    qWarning("FileChooserPortal: %s is already taken, the file picker won't work", serviceName);
}

uint FileChooserPortal::OpenFile(
  const QDBusObjectPath& handle, 
  const QString&, 
  const QString&,
  const QString& title,
  const QVariantMap& options,
  QVariantMap&
) {
  begin(handle.path());
  emit openRequested(
    handle.path(),
    title,
    pathOption(options, QStringLiteral("current_folder")),
    options.value(QStringLiteral("multiple")).toBool(),
    options.value(QStringLiteral("directory")).toBool(),
    options.value(QStringLiteral("accept_label")).toString()
  );
  return responseSuccess;
}

uint FileChooserPortal::SaveFile(
  const QDBusObjectPath& handle, 
  const QString&, 
  const QString&,
  const QString& title,
  const QVariantMap& options,
  QVariantMap&
) {
  QString folder = pathOption(options, QStringLiteral("current_folder"));
  QString name = options.value(QStringLiteral("current_name")).toString();

  const QString file = pathOption(options, QStringLiteral("current_file"));
  if (!file.isEmpty()) {
    const QFileInfo info(file);
    folder = info.absolutePath();
    name = info.fileName();
  }

  begin(handle.path());
  emit saveRequested(
    handle.path(),
    title,
    folder,
    name,
    options.value(QStringLiteral("accept_label")).toString()
  );
  return responseSuccess;
}

void FileChooserPortal::accept(const QString& handle, const QStringList& paths) {
  QStringList uris;
  uris.reserve(paths.size());
  for (const QString& path : paths) uris.append(QUrl::fromLocalFile(path).toString(QUrl::FullyEncoded));
  finish(handle, responseSuccess, {{QStringLiteral("uris"), uris}});
}

void FileChooserPortal::cancel(const QString& handle) { finish(handle, responseCancelled); }

void FileChooserPortal::begin(const QString& handle) {
  setDelayedReply(true);

  PortalRequest* request = new PortalRequest(this);
  connect(request, &PortalRequest::closeRequested, this, [this, handle] {
    emit closed(handle);
    finish(handle, responseOther);
  });

  QDBusConnection::sessionBus().registerObject(handle, request, QDBusConnection::ExportAllSlots);

  pending.insert(handle, {message(), request});
}

void FileChooserPortal::finish(const QString& handle, uint response, const QVariantMap& results) {
  const auto it = pending.constFind(handle);
  if (it == pending.cend()) return;
  const Pending request = *it;
  pending.erase(it);

  QDBusConnection bus = QDBusConnection::sessionBus();
  bus.send(request.message.createReply(QVariantList{QVariant(response), QVariant(results)}));
  bus.unregisterObject(handle);
  request.request->deleteLater();
}
