#include "fuzzy.hpp"

#include <numeric>
#include <algorithm>
#include <limits>
#include <vector>

namespace {
  constexpr float noMatch = -std::numeric_limits<float>::infinity();
  constexpr float matchScore = 1.0f;
  constexpr float wordStartBonus = 5.0f;
  constexpr float consecutiveBonus = 5.0f;
  constexpr float gapPenalty = 1.0f;
  constexpr float lengthPenalty = 0.1f;
} // namespace

float isWordStart(QStringView text, qsizetype i) {
  return i == 0 || QStringView(u" -_./").contains(text[i - 1]) ? wordStartBonus : 0.0f;
}

float scoreText(QStringView word, QStringView text) {
  std::vector<float> prev(text.size(), noMatch); // previous row
  std::vector<float> cur(text.size(), noMatch); // current row

  for (qsizetype i = 0; i < word.size(); i++) {
    float prevGapScore = noMatch;

    for (qsizetype j = 0; j < text.size(); j++) {
      if (j > 1) prevGapScore = std::max(prevGapScore, prev[j - 2]) - gapPenalty;

      if (text[j] != word[i]) {
        cur[j] = noMatch;
        continue;
      }

      float before = i > 0
                     ? j == 0 ? noMatch : std::max(prev[j - 1] + consecutiveBonus, prevGapScore)
                     : 0.0;
      // Score
      cur[j] = before + matchScore + isWordStart(text, j);
    }
    std::swap(prev, cur);
  }

  return prev.empty() ? noMatch : *std::max_element(prev.begin(), prev.end());
}

QList<int> Fuzzy::rank(const QString& query, const QStringList& texts, const int limit) const {
  QStringList queryWords = query.toLower().split(u' ', Qt::SkipEmptyParts);

  QList<int> indices;

  if (queryWords.empty()) {
    indices.resize(texts.size());
    std::iota(indices.begin(), indices.end(), 0);
    return indices;
  }

  struct Match {
    int index;
    float score;
  };

  std::vector<Match> matches;

  for (int i = 0; i < texts.size(); i++) {
    const QString text = texts[i].toLower();
    float score = -lengthPenalty * text.size();

    for (const QString& word : queryWords) score += scoreText(word, text);

    if (score > 0.0f) matches.push_back({i, score});
  }

  std::stable_sort(matches.begin(), matches.end(), [](const Match& a, const Match& b) { return a.score > b.score; });
  indices.reserve(matches.size());
  for (const Match& m : matches) indices.append(m.index);

  if (indices.size() > limit) indices.resize(limit);

  return indices;
}