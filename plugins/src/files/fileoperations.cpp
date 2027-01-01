#include "fileoperations.hpp"

#include <QtGui/QClipboard>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QFutureWatcher>
#include <QtGui/QGuiApplication>
#include <QJSEngine>
#include <QMimeData>
#include <QUrl>
#include <QtConcurrent/QtConcurrentRun>

namespace {
  constexpr const char* gnomeFormat = "x-special/gnome-copied-files";
  constexpr const char* kdeCutFormat = "application/x-kde-cutselection";

  bool existsOrLink(const QString& path) {
    const QFileInfo info(path);
    return info.exists() || info.isSymLink();
  }

  /**
   * Turns a target file name into a non conflicting name: image.png -> image (1).png
   */
  QString freeTarget(const QString& folder, const QString& name, bool isDir) {
    const QDir dir(folder);
    if (!existsOrLink(dir.filePath(name))) return dir.filePath(name);

    QString base = name;
    QString suffix;
    const qsizetype dot = name.indexOf(QLatin1Char('.'), 1);
    if (!isDir && dot > 0) {
      base = name.left(dot);
      suffix = name.mid(dot);
    }

    for (int n = 1;; ++n) {
      const QString candidate = dir.filePath(QStringLiteral("%1 (%2)%3").arg(base).arg(n).arg(suffix));
      if (!existsOrLink(candidate)) return candidate;
    }
  }

  bool copyEntry(const QString& source, const QString& target) {
    const QFileInfo info(source);

    if (info.isSymLink()) return QFile::link(info.symLinkTarget(), target);
    if (!info.isDir()) return QFile::copy(source, target);

    if (!QDir().mkdir(target)) return false;
    QDirIterator it(source, QDir::AllEntries | QDir::Hidden | QDir::System | QDir::NoDotAndDotDot);
    while (it.hasNext()) {
      const QString child = it.next();
      if (!copyEntry(child, QDir(target).filePath(it.fileName()))) return false;
    }
    return true;
  }

  bool removeEntry(const QString& path) {
    const QFileInfo info(path);
    if (info.isDir() && !info.isSymLink()) return QDir(path).removeRecursively();
    return QFile::remove(path);
  }

  bool insideSelf(const QString& source, const QString& targetFolder) {
    const QString from = QDir::cleanPath(source);
    const QString to = QDir::cleanPath(targetFolder);
    return to == from || to.startsWith(from + QLatin1Char('/'));
  }

  QStringList transfer(const QStringList& sources, const QString& targetFolder, bool move) {
    QStringList failed;

    for (const QString& source : sources) {
      const QFileInfo info(source);
      if (!existsOrLink(source) || (info.isDir() && !info.isSymLink() && insideSelf(source, targetFolder))) {
        failed.append(source);
        continue;
      }

      if (move && QDir::cleanPath(info.absolutePath()) == QDir::cleanPath(targetFolder)) continue;

      const QString target = freeTarget(targetFolder, info.fileName(), info.isDir() && !info.isSymLink());
      if (move) {
        if (QDir().rename(source, target)) continue;
        if (copyEntry(source, target) && removeEntry(source)) continue;
      } else if (copyEntry(source, target)) continue;

      removeEntry(target);
      failed.append(source);
    }
    return failed;
  }
} // namespace

FileOperations* FileOperations::create(QQmlEngine *, QJSEngine *) {
  static auto* instance = new FileOperations(QCoreApplication::instance());
  QJSEngine::setObjectOwnership(instance, QJSEngine::CppOwnership);
  return instance;
}

FileOperations::FileOperations(QObject* parent) : QObject(parent) {
  connect(QGuiApplication::clipboard(), &QClipboard::dataChanged, this, &FileOperations::canPasteChanged);
}

bool FileOperations::canPaste() const {
  const QMimeData* mime = QGuiApplication::clipboard()->mimeData();
  return mime != nullptr && mime->hasUrls();
}

void FileOperations::copy(const QStringList& paths) {
  putOnClipboard(paths, false);
}

void FileOperations::cut(const QStringList& paths) {
  putOnClipboard(paths, true);
}

void FileOperations::paste(const QString& targetFolder) {
  if (operationBusy) return;
  const QMimeData* mime = QGuiApplication::clipboard()->mimeData();
  if (mime == nullptr || !mime->hasUrls()) return;

  bool move = false;
  if (mime->hasFormat(QString::fromLatin1(gnomeFormat))) move = mime->data(QString::fromLatin1(gnomeFormat)).startsWith("cut");
  else if (mime->hasFormat(QString::fromLatin1(kdeCutFormat))) move = mime->data(QString::fromLatin1(kdeCutFormat)).trimmed() == "1";

  QStringList sources;
  for (const QUrl& url : mime->urls()) if (url.isLocalFile()) sources.append(url.toLocalFile());
  if (sources.isEmpty()) return;

  setBusy(true);
  using Watcher = QFutureWatcher<QStringList>;
  auto* watcher = new Watcher(this);
  connect(watcher, &QFutureWatcher<QStringList>::finished, this, [this, watcher, move] {
    watcher->deleteLater();
    const QStringList failed = watcher->result();
    if (move && failed.isEmpty()) QGuiApplication::clipboard()->clear();
    setBusy(false);
    emit pasteFinished(failed);
  });

  watcher->setFuture(QtConcurrent::run(transfer, sources, targetFolder, move));
}

void FileOperations::putOnClipboard(const QStringList& paths, bool cut) {
  if (paths.isEmpty()) return;
  
  QList<QUrl> urls;
  QByteArray gnome = cut ? "cut" : "copy";
  for (const QString& path : paths) {
    const QUrl url = QUrl::fromLocalFile(path);
    urls.append(url);
    gnome += '\n';
    gnome += url.toEncoded();
  }

  auto* mime = new QMimeData;
  mime->setUrls(urls);
  mime->setText(paths.join(QLatin1Char('\n')));
  mime->setData(QString::fromLatin1(gnomeFormat), gnome);
  mime->setData(QString::fromLatin1(kdeCutFormat), cut ? "1" : "0");
  QGuiApplication::clipboard()->setMimeData(mime);
}

void FileOperations::setBusy(bool busy) {
  if (busy == operationBusy) return;
  operationBusy = busy;
  emit busyChanged();
}
