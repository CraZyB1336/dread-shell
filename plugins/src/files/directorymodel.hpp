#pragma once

#include "fileentry.hpp"
#include "folderwatcher.hpp"
#include "filesort.hpp"
#include <QAbstractListModel>
#include <QSet>
#include <QTimer>
#include <QtQml/qqmlregistration.h>
#include <vector>

class DirectoryModel : public QAbstractListModel {
  Q_OBJECT
  QML_ELEMENT

  // Q_PROPERTY creates a property with attributes such as name, getter, setter and others like NOTIFY.
  Q_PROPERTY(QString path READ path WRITE setPath NOTIFY pathChanged)
  Q_PROPERTY(QString parentPath READ parentPath NOTIFY pathChanged)
  Q_PROPERTY(QString error READ error NOTIFY errorChanged)
  Q_PROPERTY(int count READ count NOTIFY countChanged)

  // Status properties
  Q_PROPERTY(bool loading READ loading NOTIFY loadingChanged)

  // Sorting properties
  Q_PROPERTY(FileSort::Key sortKey READ sortKey WRITE setSortKey NOTIFY sortKeyChanged)
  Q_PROPERTY(bool sortDescending READ sortDescending WRITE setSortDescending NOTIFY sortDescendingChanged)
  Q_PROPERTY(bool foldersFirst READ foldersFirst WRITE setFoldersFirst NOTIFY foldersFirstChanged)

  public:
    enum Role {
      NameRole = Qt::UserRole + 1,
      PathRole,
      MimeTypeRole,
      IconNameRole,
      GenericIconNameRole,
      SizeRole,
      ModifiedRole,
      IsDirRole,
      IsSymlinkRole,
      IsHiddenRole,
    };

    explicit DirectoryModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = {}) const override;
    QVariant data(const QModelIndex& index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    // Getters                                                              // Setters
    QString path()          const { return modelPath; }                     void setPath(const QString& path);
    QString parentPath()    const;
    QString error()         const { return modelError; }
    int count()             const { return int(modelEntries.size()); }
    bool loading()          const { return modelLoading; }
    FileSort::Key sortKey() const { return modelSortOptions.key; }          void setSortKey(FileSort::Key key);
    bool sortDescending()   const { return modelSortOptions.descending; }   void setSortDescending(bool descending);
    bool foldersFirst()     const { return modelSortOptions.foldersFirst; } void setFoldersFirst(bool foldersFirst);
  
    Q_INVOKABLE void refresh();
    Q_INVOKABLE int indexOfName(const QString& name) const;

  signals:
    void pathChanged();
    void errorChanged();
    void countChanged();
    void loadingChanged();
    void loaded();
    void sortKeyChanged();
    void sortDescendingChanged();
    void foldersFirstChanged();

  private:
    void load();
    void ensureWatching();

    void onFilesChanged(const QSet<QString>& names);
    void onFolderChanged();
    void scheduleLive();
    void startLive();
    void applyChanges(std::vector<FileEntry> newEntries, const QSet<QString>* scope);
    int insertPosition(const FileEntry& entry) const;

    void setError(const QString& error);
    void setLoading(bool loading);
    static QString normalizePath(const QString& path);

    void resort();
    void applyFull(std::vector<FileEntry> entries);
    void updateRow(int row, FileEntry newEntry);
    
    QString modelPath;
    QString modelError;
    std::vector<FileEntry> modelEntries;

    bool modelLoading = false;
    bool modelLoadingPending = false;
    quint64 modelGeneration = 0;

    FolderWatcher modelWatcher;
    QSet<QString> modelChangedNames;
    bool modelFullPending = false;
    bool modelLiveBusy = false;
    QTimer modelThrottle;

    FileSort::Options modelSortOptions;
    QCollator modelCollator = FileSort::makeCollator();
    bool modelListing = false;
};
