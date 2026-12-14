#include "folderwatcher.hpp"
#include <QFile>
#include <QSocketNotifier>
#include <sys/inotify.h>
#include <unistd.h>

namespace {
  constexpr uint32_t watchMask = IN_CREATE | IN_DELETE | IN_MOVED_FROM | IN_MOVED_TO | IN_MODIFY | IN_CLOSE_WRITE | IN_ATTRIB | IN_DELETE_SELF | IN_MOVE_SELF | IN_ONLYDIR;
} // namespace

/**
 * Initialises an inotify instance from the kernel with IN_NONBLOCK and INCLOEXEC flags.
 * IN_NONBLOCK: ensures that a read() in an empty inotify instance immediately returns indicating it is empty.
 * IN_CLOEXEC: ensures that the file descriptor isnt passed on to a program launched from the file explorer.
 */
FolderWatcher::FolderWatcher(QObject* parent): QObject(parent) {
  folderFd = inotify_init1(IN_NONBLOCK | IN_CLOEXEC);
  if (folderFd < 0) {
    qWarning("FolderWatcher: inotify unavailable, folders won't update live.");
    return;
  }

  folderNotifier = new QSocketNotifier(folderFd, QSocketNotifier::Read, this);
  connect(folderNotifier, &QSocketNotifier::activated, this, &FolderWatcher::readEvents);
}

/**
 * Closes the inotify instance.
 */
FolderWatcher::~FolderWatcher() {
  delete folderNotifier;
  if (folderFd >= 0) ::close(folderFd); 
}

/**
 * Stops the watching of a previous folder and watches the new path.
 * @returns True if a watch descriptor was assigned.
 */
bool FolderWatcher::watch(const QString& path) {
  stop();
  if (folderFd < 0 ) return false;
  folderWatch = inotify_add_watch(folderFd, QFile::encodeName(path).constData(), watchMask);
  return folderWatch >= 0;
}

/**
 * Removes the watch descriptor and clears it.
 */
void FolderWatcher::stop() {
  if (folderWatch >= 0) inotify_rm_watch(folderFd, folderWatch);
  folderWatch = -1;
}

/**
 * Gets called when the inotify events has data.
 */
void FolderWatcher::readEvents() {
  QSet<QString> names;
  bool folderChangedEvent = false;

  alignas(inotify_event) char buffer[16 * 1024];
  while (true) {
    const ssize_t length = ::read(folderFd, buffer, sizeof(buffer));
    if (length <= 0) break;

    for (const char* p = buffer; p < buffer + length;) {
      const auto* event = reinterpret_cast<const inotify_event*>(p);
      p += sizeof(inotify_event) + event->len;

      if (event->mask & IN_Q_OVERFLOW) {
        folderChangedEvent = true;
        continue;
      }

      if (event->wd != folderWatch) continue;
      if (event->mask & (IN_DELETE_SELF | IN_MOVE_SELF | IN_IGNORED)) {
        if (event->mask & IN_IGNORED) folderWatch = -1;
        folderChangedEvent = true;
      } else if (event->len > 0) names.insert(QFile::decodeName(event->name));
    }
  }

  if (folderChangedEvent) emit folderChanged();
  else if (!names.isEmpty()) emit filesChanged(names);
}