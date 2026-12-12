#pragma once

#include "fileentry.hpp"
#include <vector>

namespace DirectoryLister {
  struct Result {
    std::vector<FileEntry> entries;
    QString error;
  };

  Result listEntries(const QString& path);
} // namespace DirectoryLister