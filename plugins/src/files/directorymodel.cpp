#include "directorymodel.hpp"
#include "directorylister.hpp"
#include <QDir>
#include <QFileInfo>
#include <QUrl>
#include <QFutureWatcher>
#include <QtConcurrent/QtConcurrentRun>

namespace {
  constexpr int throttleMs = 200;
  constexpr qsizetype maxChangedNames = 256;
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
 * Manual reload invocation.
 * Calls startLive() instead of waiting for the throttle interval.
 */
void DirectoryModel::refresh() {
  modelFullPending = true;
  modelThrottle.stop();
  startLive();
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
  setLoading(true);

  using Watcher = QFutureWatcher<DirectoryLister::Result>;
  auto* watcher = new Watcher(this);
  connect(watcher, &Watcher::finished, this, [this, watcher, generation] {
    watcher->deleteLater();
    if (generation != modelGeneration) return;
    modelLoadingPending = false;
    DirectoryLister::Result result = watcher->future().takeResult();

    const int before = count();
    beginResetModel();
    modelEntries = std::move(result.entries);
    endResetModel();

    setError(result.error);
    if (result.error.isEmpty()) ensureWatching();
    setLoading(false);
    if (count() != before) emit countChanged();

    scheduleLive();
  });

  watcher->setFuture(QtConcurrent::run(&DirectoryLister::listEntries, modelPath));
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

  using Watcher = QFutureWatcher<DirectoryLister::Result>;
  auto* watcher = new Watcher(this);
  connect(watcher, &Watcher::finished, this, [this, watcher, generation, full, names] {
    watcher->deleteLater();
    modelLiveBusy = false;

    if (generation == modelGeneration) {
      DirectoryLister::Result result = watcher->future().takeResult();
      if (full) {
        setError(result.error);
        applyChanges(std::move(result.entries), nullptr);
        if (result.error.isEmpty()) ensureWatching();
      } else applyChanges(std::move(result.entries), &names);
    }
    scheduleLive();
  });

  watcher->setFuture(full ? QtConcurrent::run(&DirectoryLister::listEntries, modelPath) : 
                            QtConcurrent::run(DirectoryLister::checkEntries, modelPath, QStringList(names.cbegin(), names.cend())));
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
  for (int row = count() - 1; row >= 0; --row) {
    FileEntry& current = modelEntries[size_t(row)];
    if (scope && !scope->contains(current.name)) continue;

    const auto found = newEntriesByName.constFind(current.name);
    if (found == newEntriesByName.cend()) {
      beginRemoveRows({}, row, row);
      modelEntries.erase(modelEntries.begin() + row);
      endRemoveRows();
      continue;
    }
    if (current != newEntries[*found]) {
      current = newEntries[*found];
      emit dataChanged(index(row), index(row));
    }
    keptEntries.insert(current.name);
  }

  for (FileEntry& entry: newEntries) {
    if (keptEntries.contains(entry.name)) continue;
    const int row = insertPosition(entry);
    beginInsertRows({}, row, row);
    modelEntries.insert(modelEntries.begin() + row, std::move(entry));
    endInsertRows();
  }

  if (count() != before) emit countChanged();
}

/**
 * Inserts a file entry in terms of sorting.
 */
int DirectoryModel::insertPosition(const FileEntry&) const { return count(); }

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