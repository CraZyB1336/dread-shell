#include "directorylister.hpp"

#include <QDirListing>
#include <QFileInfo>
#include <QMimeDatabase>
#include <QTimeZone>

namespace DirectoryLister {
  namespace {
    FileEntry makeEntry(const QDirListing::DirEntry& dirEntry, const QMimeDatabase& mimeDb ) {
      FileEntry entry;
      QMimeType mime;
      entry.name = dirEntry.fileName();
      entry.isDir = dirEntry.isDir();

      if (entry.isDir) mime = mimeDb.mimeTypeForName(QStringLiteral("inode/directory"));
      else if (!dirEntry.exists()) mime = mimeDb.mimeTypeForName(QStringLiteral("inode/symlink"));
      else mime = mimeDb.mimeTypeForFile(entry.name, QMimeDatabase::MatchExtension);

      entry.path = dirEntry.absoluteFilePath();
      entry.mimeType = mime.name();
      entry.iconName = entry.isDir ? QStringLiteral("folder") : mime.iconName();
      entry.genericIconName = entry.isDir ? QStringLiteral("folder") : mime.genericIconName();
      entry.size = entry.isDir ? 0 : dirEntry.size();
      entry.modified = dirEntry.lastModified(QTimeZone::LocalTime);
      entry.isSymlink = dirEntry.isSymLink();
      entry.isHidden = dirEntry.isHidden();
      return entry;
    }

    QString folderError(const QString& path) {
      const QFileInfo info(path);
      if (!info.exists()) return QStringLiteral("This folder doesn't exist.");
      if (!info.isDir()) return QStringLiteral("This is not a folder");
      if (!info.isReadable()) return QStringLiteral("Permission not granted to open this folder.");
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
} // namespace DirectoryLister