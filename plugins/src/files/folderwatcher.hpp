#pragma once

#include <QObject>
#include <QSet>
#include <QString>

class QSocketNotifier;

class FolderWatcher : public QObject {
  Q_OBJECT

  public:
    explicit FolderWatcher(QObject* parent = nullptr);
    ~FolderWatcher() override;

    bool watch(const QString& path);
    void stop();
    bool isWatching() const { return folderWatch >= 0; }

  signals:
    void filesChanged(const QSet<QString>& names);
    void folderChanged();
  
  private:
    void readEvents();

    int folderNotifyInstance = -1;
    int folderWatch = -1;
    QSocketNotifier* folderNotifier = nullptr;
};
