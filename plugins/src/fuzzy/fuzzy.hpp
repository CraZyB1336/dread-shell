#pragma once

#include <QList>
#include <QObject>
#include <qqmlintegration.h>

class Fuzzy : public QObject {
  Q_OBJECT
  QML_ELEMENT
  QML_SINGLETON

  public:
    explicit Fuzzy(QObject* parent = nullptr) : QObject(parent) {}

    Q_INVOKABLE QList<int> rank(const QString& query, const QStringList& texts, const int limit) const;
};
