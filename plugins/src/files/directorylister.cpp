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
      if (!info.isDir()) return QStringLiteral("This is not a folder.");
      if (!info.isReadable() || !info.isExecutable()) return QStringLiteral("Permission not granted to open this folder.");
      return {};
    }
  } // namespace

  /**
   * Creates a DirectoryLister::Result consisting of all entries (including hidden) within a folder.
   *
   * @returns DirectoryLister::Result; empty on error, or all the entries in the path.
   */
  Result listEntries(const QString &path, const FileSort::Options& sort) {
    Result result;
    result.error = folderError(path);
    if (!result.error.isEmpty()) return result;

    const QMimeDatabase mimeDb;
    const auto flags = QDirListing::IteratorFlag::IncludeHidden;
    for (const auto& dirEntry: QDirListing(path, flags)) {
      result.entries.push_back(makeEntry(dirEntry, mimeDb));
    }
    
    FileSort::sort(result.entries, sort);
    return result;
  }

  /**
   * Checks only a select set of names within a path, and creates file entries of them if they exist.
   *
   * @returns DirectoryLister::Result of the select names within a path, or empty when names is empty.
   */
  Result checkEntries(const QString &path, const QStringList &names) {
    Result result;
    if (names.isEmpty()) return {};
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