#include "filesort.hpp"
#include <algorithm>

namespace FileSort {
  QCollator makeCollator() {
    const QLocale locale = QLocale().language() == QLocale::C ? QLocale(QLocale::English) : QLocale();
    QCollator collator(locale);
    collator.setCaseSensitivity(Qt::CaseInsensitive);
    collator.setNumericMode(true);
    return collator;
  }

  Comparator::Comparator(const Options& options, const QCollator& collator) : sortOptions(options), sortCollator(collator) {}

  /**
   * Sorting operator that compares based on the sorting options.
   */
  bool Comparator::operator()(const FileEntry& a, const FileEntry& b) const {
    if (sortOptions.foldersFirst && a.isDir != b.isDir) return a.isDir;
    int comp = compareKey(a, b);
    return sortOptions.descending ? comp > 0 : comp < 0;
  }

  /**
   * Sorts on the option key. For names we handle that in operator.
   */
  int Comparator::compareKey(const FileEntry& a, const FileEntry& b) const {
    int comp = 0;
    switch (sortOptions.key) {
      case Size: comp = a.size < b.size ? -1 : a.size > b.size ? 1 : 0; break;
      case Modified: comp = a.modified < b.modified ? -1 : a.modified > b.modified ? 1 : 0; break;
      case Type: comp = QString::compare(a.mimeType, b.mimeType); break;
      case Name: break;
      default: break;
    }
    if (comp == 0) comp = sortCollator.compare(a.name, b.name);
    if (comp == 0) comp = QString::compare(a.name, b.name);
    return comp;
  }

  /**
   * Compares a file entries before and after state to check if should affect sorting order.
   */
  bool affectsOrder(const FileEntry &before, const FileEntry &after, const Options &options) {
    if (options.foldersFirst && before.isDir != after.isDir) return true;

    switch (options.key) {
      case Size: return before.size != after.size;
      case Modified: return before.modified != after.modified;
      case Type: return before.mimeType != after.mimeType;
      case Name: return false;
      default: break;
    }
    return false;
  }

  /**
   * Sorts the entries in place based on the comparator.
   */
  void sort(std::vector<FileEntry> &entries, const Options &options) {
    const QCollator collator = makeCollator();
    std::sort(entries.begin(), entries.end(), Comparator(options, collator));
  }
} // namespace FileSort