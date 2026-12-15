#pragma once

#include "fileentry.hpp"
#include "filesort.hpp"
#include <vector>

namespace DirectoryLister {
  struct Result {
    std::vector<FileEntry> entries;
    QString error;
  };

  Result listEntries(const QString& path, const FileSort::Options& sort);
  Result checkEntries(const QString& path, const QStringList& names);
} // namespace DirectoryLister