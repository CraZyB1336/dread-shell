#include "directorymodel.hpp"
#include "directorylister.hpp"
#include <QDir>
#include <QFileInfo>
#include <QUrl>
#include <QFutureWatcher>
#include <QtConcurrent/QtConcurrentRun>
#include <algorithm>

namespace {
  constexpr int throttleMs = 200;
  constexpr qsizetype maxChangedNames = 256;
  constexpr qsizetype maxMoves = 64;

  const QList<int>& selectionRoles() {
    static const QList<int> roles{DirectoryModel::SelectedRole, DirectoryModel::SelectedAboveRole, DirectoryModel::SelectedBelowRole};
    return roles;
  }
} // namespace

/**
 * Constructor.
 * Sets model's QTimer to fire only once with a specified interval, and adds three QObject connections.
 */
DirectoryModel::DirectoryModel(QObject* parent) : QAbstractListModel(parent) {
  modelThrottle.setSingleShot(true);
  modelThrottle.setInterval(throttleMs);
  connect(&modelThrottle, &QTimer::timeout, this, &DirectoryModel::startLive);
  connect(&modelWatcher, &FolderWatcher::filesChanged, this, &DirectoryModel::onFilesChanged);
  connect(&modelWatcher, &FolderWatcher::folderChanged, this, &DirectoryModel::onFolderChanged);
}

// Public functions
/**
 * Overrides rowCount from QAbstractListModel.
 * @returns The amount of rows. 0 if parent is valid, because than the parent is a row, count() if the parent is not a row.
 */
int DirectoryModel::rowCount(const QModelIndex& parent) const { return parent.isValid() ? 0 : count(); }

/**
 * Overrides data from QAbstractListModel.
 * @returns The entry data based on on the role enum value.
 */
QVariant DirectoryModel::data(const QModelIndex& index, int role) const {
  if (!index.isValid() || index.row() >= count()) return {};
  const FileEntry& entry = modelEntries[size_t(index.row())];

  switch (role) {
    case NameRole: return entry.name;
    case PathRole: return entry.path;
    case MimeTypeRole: return entry.mimeType;
    case IconNameRole: return entry.iconName;
    case GenericIconNameRole: return entry.genericIconName;
    case SizeRole: return entry.size;
    case ModifiedRole: return entry.modified;
    case IsDirRole: return entry.isDir;
    case IsSymlinkRole: return entry.isSymlink;
    case IsHiddenRole: return entry.isHidden;
    case SelectedRole: return rowSelected(index.row());
    case SelectedAboveRole: return rowSelected(index.row() - 1);
    case SelectedBelowRole: return rowSelected(index.row() + 1);
    default: return {};
  }
}

/**
 * Overrides roleNames from QAbstractListModel.
 * @returns the QByteArray of the attribute name in an entry.
 */
QHash<int, QByteArray> DirectoryModel::roleNames() const {
  return {
    {NameRole, "name"},
    {PathRole, "path"},
    {MimeTypeRole, "mimeType"},
    {IconNameRole, "iconName"},
    {GenericIconNameRole, "genericIconName"},
    {SizeRole, "size"},
    {ModifiedRole, "modified"},
    {IsDirRole, "isDir"},
    {IsSymlinkRole, "isSymlink"},
    {IsHiddenRole, "isHidden"},
    {SelectedRole, "selected"},
    {SelectedAboveRole, "selectedAbove"},
    {SelectedBelowRole, "selectedBelow"}
  };
}

/**
 * Setter call from QML.
 * emits a pathChanged() signal, and loads entries when path is different.
 */
void DirectoryModel::setPath(const QString& path) {
  const QString cleanedPath = normalizePath(path);
  if (cleanedPath == modelPath) return;
  modelPath = cleanedPath;
  emit pathChanged();
  clearSelection();
  load();
}

/**
 * Getter for the parentPath.
 * @returns empty if the current modelPath is empty or if is root ("/"). Else returns the parent path.
 */
QString DirectoryModel::parentPath() const {
  // We define it here because we don't need to import QFileInfo to all files.
  if (modelPath.isEmpty() || modelPath == QLatin1String("/")) return {};
  return QFileInfo(modelPath).path();
}

/**
 * Setter for the sort key sorting option.
 * Emits a sortKeyChanged() signal if key is different.
 */
void DirectoryModel::setSortKey(FileSort::Key key) {
  if (modelSortOptions.key == key) return;
  modelSortOptions.key = key;
  emit sortKeyChanged();
  resort();
}

/**
 * Setter for the descending sorting option.
 * Emits a sortDescendingChanged() signal if descending is different.
 */
void DirectoryModel::setSortDescending(bool descending) {
  if (modelSortOptions.descending == descending) return;
  modelSortOptions.descending = descending;
  emit sortDescendingChanged();
  resort();
}

/**
 * Setter for the folders first sorting option.
 * Emits a folderFirstChanged() signal if foldersFirst is different.
 */
void DirectoryModel::setFoldersFirst(bool foldersFirst) {
  if (modelSortOptions.foldersFirst == foldersFirst) return;
  modelSortOptions.foldersFirst = foldersFirst;
  emit foldersFirstChanged();
  resort();
}

/**
 * Manual reload invocation.
 * Calls startLive() instead of waiting for the throttle interval.
 */
void DirectoryModel::refresh() {
  modelFullPending = true;
  modelThrottle.stop();
  startLive();
}

/**
 * Finds the index of the given file name.
 */
int DirectoryModel::indexOfName(const QString& name) const {
  for (std::size_t i = 0; i < modelEntries.size(); i++) {
    if (QString::compare(modelEntries[i].name, name) == 0) return int(i);
  }
  return -1;
}

void DirectoryModel::selectOnly(int row) {
  if (row < 0 || row >= count()) return;
  const QString& name = modelEntries[size_t(row)].name;
  modelAnchor = name;
  if (modelSelected.size() == 1 && modelSelected.contains(name)) return;
  modelSelected = {name};
  refreshSelectionRoles(0, count() - 1);
  emit selectionCountChanged();
}

void DirectoryModel::toggleSelected(int row) {
  if (row < 0 || row >= count()) return;
  const QString& name = modelEntries[size_t(row)].name;
  modelAnchor = name;
  if (!modelSelected.remove(name)) modelSelected.insert(name);
  refreshSelectionRoles(row - 1, row + 1);
  emit selectionCountChanged();
}

void DirectoryModel::extendSelection(int row) {
  if (row < 0 || row >= count()) return;
  const int anchor =  modelAnchor.isEmpty() ? -1 : indexOfName(modelAnchor);
  if (anchor < 0) {
    selectOnly(row);
    return;
  }

  QSet<QString> range;
  for (int i = std::min(anchor, row); i <= std::max(anchor, row); i++) {
    range.insert(modelEntries[size_t(i)].name);
  }
  if (range == modelSelected) return;
  
  modelSelected = std::move(range);
  refreshSelectionRoles(0, count());
  emit selectionCountChanged();
}

void DirectoryModel::selectAll() {
  if (modelSelected.size() == qsizetype(modelEntries.size())) return;
  for (const FileEntry& entry : modelEntries) modelSelected.insert(entry.name);
  refreshSelectionRoles(0, count() - 1);
  emit selectionCountChanged();
}

void DirectoryModel::clearSelection() {
  modelAnchor.clear();
  if (modelSelected.isEmpty()) return;
  modelSelected.clear();
  refreshSelectionRoles(0, count() - 1);
  emit selectionCountChanged();
}

QStringList DirectoryModel::selectedPaths(SelectionFilter filter) const {
  QStringList paths;
  for (const FileEntry& entry : modelEntries) {
    if (!modelSelected.contains(entry.name)) continue;
    if (filter == DirsOnly && !entry.isDir) continue;
    if (filter == FilesOnly && entry.isDir) continue;
    paths.append(entry.path);
  }
  return paths;
}

int DirectoryModel::selectedDirCount() const {
  return int(std::count_if(modelEntries.begin(), modelEntries.end(), [this](const FileEntry& e) {
    return e.isDir && modelSelected.contains(e.name);
  }));
}

QString DirectoryModel::nameAt(int row) const {
  return row >= 0 && row < count() ? modelEntries[size_t(row)].name : QString();
}

bool DirectoryModel::isDirAt(int row) const {
  return row >= 0 && row < count() && modelEntries[size_t(row)].isDir;
}

void DirectoryModel::trashSelected() {
  const QStringList paths = selectedPaths();
  if (paths.isEmpty()) return;

  using Watcher = QFutureWatcher<QStringList>;
  auto* watcher = new Watcher(this);
  connect(watcher, &QFutureWatcher<QStringList>::finished, this, [this, watcher] {
    watcher->deleteLater();
    emit filesRemoved(watcher->result(), false);
  });
  watcher->setFuture(QtConcurrent::run([paths] {
    QStringList failed;
    for (const QString& path : paths)
      if (!QFile::moveToTrash(path)) failed.append(path);
    return failed;
  }));
}

void DirectoryModel::deleteSelected() {
  const QStringList paths = selectedPaths();
  if (paths.isEmpty()) return;

  using Watcher = QFutureWatcher<QStringList>;
  auto* watcher = new Watcher(this);
  connect(watcher, &QFutureWatcher<QStringList>::finished, this, [this, watcher] {
    watcher->deleteLater();
    emit filesRemoved(watcher->result(), false);
  });
  watcher->setFuture(QtConcurrent::run([paths] {
    QStringList failed;
    for (const QString& path : paths) {
      const QFileInfo info(path);
      const bool ok = info.isDir() && !info.isSymLink() ? QDir(path).removeRecursively() : QFile::remove(path);
      if (!ok) failed.append(path);
    }
    return failed;
  }));
}

// Private Functions

/**
 * Loads the file entries in terms of generations.
 * Generations are used for when threads finish their loading.
 * If a thread finished loading but is an old generation, the results gets scrapped.
 */
void DirectoryModel::load() {
  modelWatcher.stop();
  modelChangedNames.clear();
  modelFullPending = false;
  modelThrottle.stop();

  const quint64 generation = ++modelGeneration;
  modelLoadingPending = true;
  modelListing = true;
  setLoading(true);

  using Watcher = QFutureWatcher<DirectoryLister::Result>;
  auto* watcher = new Watcher(this);
  connect(watcher, &Watcher::finished, this, [this, watcher, generation] {
    watcher->deleteLater();
    if (generation != modelGeneration) return;
    modelLoadingPending = false;
    modelListing = false;
    DirectoryLister::Result result = watcher->future().takeResult();

    const int before = count();
    beginResetModel();
    modelEntries = std::move(result.entries);
    endResetModel();

    setError(result.error);
    if (result.error.isEmpty()) ensureWatching();
    setLoading(false);
    if (count() != before) emit countChanged();
    emit loaded();

    scheduleLive();
  });

  watcher->setFuture(QtConcurrent::run(&DirectoryLister::listEntries, modelPath, modelSortOptions));
}

void DirectoryModel::ensureWatching() {
  if (modelWatcher.isWatching()) return;
  if (!modelWatcher.watch(modelPath)) qWarning("Live updating is unavailable for %s", qPrintable(modelPath));
}

/**
 * Adds the names that has been changed to the set of modelChangedNames.
 * If more than maxChangedNames are in the set, then it is computationally more efficient to just reload the path.
 */
void DirectoryModel::onFilesChanged(const QSet<QString>& names) {
  modelChangedNames.unite(names);
  if (modelChangedNames.size() > maxChangedNames) modelFullPending = true;
  scheduleLive();
}

/**
 * When a folder either gets deleted, moved, or if event queue has overflowed.
 * Asks for a full relist of the entries.
 */
void DirectoryModel::onFolderChanged() {
  modelFullPending = true; 
  scheduleLive();
}

/**
 * Starts the throttle timer if there is work pending and if the timer isnt already active.
 */
void DirectoryModel::scheduleLive() {
  if (!modelFullPending && modelChangedNames.isEmpty()) return;
  if (!modelThrottle.isActive()) modelThrottle.start();
}

/**
 * Happens when the throttle timer fires.
 * Does nothing if there is no path set, if a full load pending, or if a live job is running.
 * Thus, only one background job at a time.
 * Checks wether a full relist is needed or not, and either refetches the entire path or specified names.
 */
void DirectoryModel::startLive() {
  if (modelPath.isEmpty() || modelLoadingPending || modelLiveBusy) return;
  if (!modelFullPending && modelChangedNames.isEmpty()) return;

  const bool full = modelFullPending;
  const QSet<QString> names = std::exchange(modelChangedNames, {});
  modelFullPending = false;
  modelLiveBusy = true;
  const quint64 generation = modelGeneration;

  const QString path = modelPath;
  using Watcher = QFutureWatcher<DirectoryLister::Result>;
  auto* watcher = new Watcher(this);
  connect(watcher, &Watcher::finished, this, [this, watcher, generation, full, names, path] {
    watcher->deleteLater();
    modelLiveBusy = false;

    if (generation == modelGeneration) {
      DirectoryLister::Result result = watcher->future().takeResult();
      if (full) {
        setError(result.error);
        applyChanges(std::move(result.entries), nullptr);
        if (result.error.isEmpty()) ensureWatching();
      } else applyChanges(std::move(result.entries), &names);
    } else if (path == modelPath) {
      if (full) modelFullPending = true;
      else modelChangedNames.unite(names);
    }
    scheduleLive();
  });

  watcher->setFuture(full ? QtConcurrent::run(&DirectoryLister::listEntries, modelPath, modelSortOptions) : 
                            QtConcurrent::run(&DirectoryLister::checkEntries, modelPath, QStringList(names.cbegin(), names.cend())));
}

/**
 * Updates the model's entries without resetting.
 * For a full relist the scope is a nullptr.
 */
void DirectoryModel::applyChanges(std::vector<FileEntry> newEntries, const QSet<QString>* scope) {
  const int before = count();
  QHash<QString, size_t> newEntriesByName;
  newEntriesByName.reserve(qsizetype(newEntries.size()));
  for (size_t i = 0; i < newEntries.size(); ++i) newEntriesByName.insert(newEntries[i].name, i);

  QSet<QString> keptEntries;
  QList<QString> moving;
  bool selectionPruned = false;
  for (int row = count() - 1; row >= 0; --row) {
    FileEntry& current = modelEntries[size_t(row)];
    if (scope && !scope->contains(current.name)) continue;

    const auto found = newEntriesByName.constFind(current.name);
    if (found == newEntriesByName.cend()) {
      if (modelSelected.remove(current.name)) selectionPruned = true;
      beginRemoveRows({}, row, row);
      modelEntries.erase(modelEntries.begin() + row);
      endRemoveRows();
      continue;
    }
    keptEntries.insert(current.name);
    const FileEntry& updated = newEntries[*found];
    if (current == updated) continue;
    if (FileSort::affectsOrder(current, updated, modelSortOptions)) moving.append(current.name);
    else updateRow(row, updated);
  }

  if (moving.size() > maxMoves) {
    const QSet<QString> movingSet(moving.cbegin(), moving.cend());
    std::vector<FileEntry> merged = modelEntries;
    for (FileEntry& entry: merged) {
      if (movingSet.contains(entry.name)) entry = newEntries[newEntriesByName.value(entry.name)];
    }
    for (FileEntry& entry: newEntries) {
      if (!keptEntries.contains(entry.name)) merged.push_back(std::move(entry));
    }
    FileSort::sort(merged, modelSortOptions);
    beginResetModel();
    modelEntries = std::move(merged);
    endResetModel();
    if (count() != before) emit countChanged();
    if (selectionPruned) emit selectionCountChanged();
    emit loaded();
    return;
  }
  for (const QString& name: moving) {
    updateRow(indexOfName(name), newEntries[newEntriesByName.value(name)]);
  }

  for (FileEntry& entry: newEntries) {
    if (keptEntries.contains(entry.name)) continue;
    const int row = insertPosition(entry);
    beginInsertRows({}, row, row);
    modelEntries.insert(modelEntries.begin() + row, std::move(entry));
    endInsertRows();
  }

  if (count() != before) emit countChanged();
  if (!modelSelected.isEmpty()) refreshSelectionRoles(0, count() - 1);
  if (selectionPruned) emit selectionCountChanged();
}

int DirectoryModel::insertPosition(const FileEntry& entry) const {
  const FileSort::Comparator comparator(modelSortOptions, modelCollator);
  const auto it = std::lower_bound(modelEntries.begin(), modelEntries.end(), entry, comparator);
  return int(it - modelEntries.begin());
}

void DirectoryModel::setError(const QString& error) {
  if (error == modelError) return;
  modelError = error;
  emit errorChanged();
}

void DirectoryModel::setLoading(bool loading) {
  if (loading == modelLoading) return;
  modelLoading = loading;
  emit loadingChanged();
}

QString DirectoryModel::normalizePath(const QString& input) {
  QString path = input.trimmed(); // remove surronding whitespace
  if (path.startsWith(QLatin1String("file:"))) path = QUrl(path).toLocalFile();
  else if (path == QLatin1String("~") || path.startsWith(QLatin1String("~/"))) path = QDir::homePath() + path.mid(1);
  if (path.isEmpty()) return QDir::homePath();
  return QDir::cleanPath(QDir::home().absoluteFilePath(path));
}

void DirectoryModel::resort() {
  if (modelListing) {
    load();
    return;
  }
  const quint64 generation = ++modelGeneration;
  modelLoadingPending = true;
  
  using Watcher = QFutureWatcher<std::vector<FileEntry>>;
  auto* watcher = new Watcher(this);
  connect(watcher, &Watcher::finished, this, [this, watcher, generation] {
    watcher->deleteLater();
    if (generation != modelGeneration) return;
    modelLoadingPending = false;

    applyFull(watcher->future().takeResult());
    emit loaded();
    scheduleLive();
  });

  watcher->setFuture(QtConcurrent::run([entries = modelEntries, sort = modelSortOptions]() mutable {
    FileSort::sort(entries, sort);
    return entries;
  }));
}

void DirectoryModel::applyFull(std::vector<FileEntry> entries) {
  const int before = count();
  beginResetModel();
  modelEntries = std::move(entries);
  endResetModel();
  if (count() != before) emit countChanged();
}

void DirectoryModel::updateRow(int row, FileEntry newEntry) {
  const FileSort::Comparator comparator(modelSortOptions, modelCollator);

  const bool afterPrevious = row == 0 || comparator(modelEntries[size_t(row - 1)], newEntry);
  const bool beforeNext = row + 1 >= count() || comparator(newEntry, modelEntries[size_t(row + 1)]);

  if (afterPrevious && beforeNext) {
    modelEntries[size_t(row)] = std::move(newEntry);
    emit dataChanged(index(row), index(row));
    return;
  }

  const auto begin = modelEntries.begin();
  const auto target = afterPrevious 
                      ? std::lower_bound(begin + row + 1, modelEntries.end(), newEntry, comparator)
                      : std::lower_bound(begin, begin + row, newEntry, comparator);
  const int destination = int(target - begin);

  beginMoveRows({}, row, row, {}, destination);
  modelEntries.erase(begin + row);
  const int newRow = destination > row ? destination - 1 : destination;
  modelEntries.insert(modelEntries.begin() + newRow, std::move(newEntry));
  endMoveRows();

  emit dataChanged(index(newRow), index(newRow));
}

bool DirectoryModel::rowSelected(int row) const {
  return row >= 0 && row < count() && modelSelected.contains(modelEntries[size_t(row)].name);
}

void DirectoryModel::refreshSelectionRoles(int first, int last) {
  first = std::max(first, 0);
  last = std::min(last, count() - 1);
  if (first <= last) emit dataChanged(index(first), index(last), selectionRoles());
}
