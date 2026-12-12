#include "directorylister.hpp"

#include <QDir>
#include <QDirListing>
#include <QFileInfo>
#include <QMimeDatabase>
#include <QTimeZone>

namespace DirectoryLister {
  namespace {
    template <typename Info>
    FileEntry makeEntry(const Info& info, const QMimeDatabase& mimeDb ) {
      FileEntry entry;
      QMimeType mime;
      entry.name = info.fileName();
      entry.isDir = info.isDir();

      if (entry.isDir) mime = mimeDb.mimeTypeForName(QStringLiteral("inode/directory"));
      else if (!info.exists()) mime = mimeDb.mimeTypeForName(QStringLiteral("inode/symlink"));
      else mime = mimeDb.mimeTypeForFile(entry.name, QMimeDatabase::MatchExtension);

      entry.path = info.absoluteFilePath();
      entry.mimeType = mime.name();
      entry.iconName = entry.isDir ? QStringLiteral("folder") : mime.iconName();
      entry.genericIconName = entry.isDir ? QStringLiteral("folder") : mime.genericIconName();
      entry.size = entry.isDir ? 0 : info.size();
      entry.modified = info.lastModified(QTimeZone::LocalTime);
      entry.isSymlink = info.isSymLink();
      entry.isHidden = info.isHidden();
      return entry;
    }

    QString folderError(const QString& path) {
      const QFileInfo info(path);
      if (!info.exists()) return QStringLiteral("This folder doesn't exist.");
      if (!info.isDir()) return QStringLiteral("This is not a folder");
      if (!info.isReadable() || !info.isExecutable()) return QStringLiteral("Permission not granted to open this folder.");
      return {};
    }
  } // namespace

  Result listEntries(const QString &path) {
    Result result;
    result.error = folderError(path);
    if (!result.error.isEmpty()) return result;

    const QMimeDatabase mimeDb;
    const auto flags = QDirListing::IteratorFlag::IncludeHidden;
    for (const auto& dirEntry: QDirListing(path, flags)) {
      result.entries.push_back(makeEntry(dirEntry, mimeDb));
    }
    return result;
  }

  Result checkEntries(const QString &path, const QStringList &names) {
    Result result;
    const QMimeDatabase mimeDb;
    const QDir dir(path);
    for (const QString& name: names) {
      const QFileInfo info(dir.filePath(name));
      if (!info.exists() && !info.isSymLink()) continue;
      result.entries.push_back(makeEntry(info, mimeDb));
    }
    return result;
  }
} // namespace DirectoryLister