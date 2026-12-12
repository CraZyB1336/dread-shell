#pragma once

#include <QDateTime>
#include <QString>

struct FileEntry {
  QString name;
  QString path;
  QString mimeType;
  QString iconName;
  QString genericIconName;
  qint64 size = 0;
  QDateTime modified;
  bool isDir = false;
  bool isSymlink = false;
  bool isHidden = false;

  bool operator==(const FileEntry&) const = default;
};
