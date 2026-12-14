#pragma once

#include "fileentry.hpp"
#include <QCollator>
#include <QObject>
#include <QtQml/qqmlregistration.h>
#include <vector>

namespace FileSort {
  Q_NAMESPACE
  QML_ELEMENT

  enum Key { Name, Size, Modified, Type };
  Q_ENUM_NS(Key)

  struct Options {
    Key key = Name;
    bool descending = false;
    bool foldersFirst = true;

    bool operator==(const Options&) const = default;
  };

  QCollator makeCollator();

  class Comparator {
    public:
      Comparator(const Options& options, const QCollator& collator);
      bool operator()(const FileEntry& a, const FileEntry& b) const;
    
    private:
      int compareKey(const FileEntry& a, const FileEntry& b) const;

      Options sortOptions;
      const QCollator& sortCollator;
  };

  bool affectsOrder(const FileEntry& before, const FileEntry& after, const Options& options);
  void sort(std::vector<FileEntry>& entries, const Options& options);
} // namespace FileSort