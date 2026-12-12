#include "directorymodel.hpp"
#include "directorylister.hpp"
#include <QDir>
#include <QFileInfo>
#include <QUrl>
#include <QFutureWatcher>
#include <QtConcurrent/QtConcurrentRun>

DirectoryModel::DirectoryModel(QObject* parent) : QAbstractListModel(parent) {}

int DirectoryModel::rowCount(const QModelIndex& parent) const { return parent.isValid() ? 0 : count(); }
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

// Private Functions
void DirectoryModel::load() {
  const quint64 generation = ++modelGeneration;
  setLoading(true);
  using Watcher = QFutureWatcher<DirectoryLister::Result>;
  auto* watcher = new Watcher(this);
  connect(watcher, &Watcher::finished, this, [this, watcher, generation] {
    watcher->deleteLater();
    if (generation != modelGeneration) return;
    DirectoryLister::Result result = watcher->future().takeResult();

    const int before = count();
    beginResetModel();
    modelEntries = std::move(result.entries);
    endResetModel();

    setError(result.error);
    setLoading(false);
    if (count() != before) emit countChanged();
  });

  watcher->setFuture(QtConcurrent::run(&DirectoryLister::listEntries, modelPath));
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

// Public Functions
void DirectoryModel::setPath(const QString& path) {
  const QString cleanedPath = normalizePath(path);
  if (cleanedPath == modelPath) return;
  modelPath = cleanedPath;
  emit pathChanged();
  load();
}

QString DirectoryModel::parentPath() const {
  // We define it here because we don't need to import QFileInfo to all files.
  if (modelPath.isEmpty() || modelPath == QLatin1String("/")) return {};
  return QFileInfo(modelPath).path();
}