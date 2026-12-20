// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedArticlesTable extends CachedArticles
    with TableInfo<$CachedArticlesTable, CachedArticleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedArticlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestedLanguageMeta = const VerificationMeta(
    'requestedLanguage',
  );
  @override
  late final GeneratedColumn<String> requestedLanguage =
      GeneratedColumn<String>(
        'requested_language',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullTextMeta = const VerificationMeta(
    'fullText',
  );
  @override
  late final GeneratedColumn<String> fullText = GeneratedColumn<String>(
    'full_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _articleUrlMeta = const VerificationMeta(
    'articleUrl',
  );
  @override
  late final GeneratedColumn<String> articleUrl = GeneratedColumn<String>(
    'article_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFallbackMeta = const VerificationMeta(
    'isFallback',
  );
  @override
  late final GeneratedColumn<bool> isFallback = GeneratedColumn<bool>(
    'is_fallback',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_fallback" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    requestedLanguage,
    language,
    title,
    summary,
    fullText,
    articleUrl,
    updatedAt,
    imageUrl,
    isFallback,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_articles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedArticleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('requested_language')) {
      context.handle(
        _requestedLanguageMeta,
        requestedLanguage.isAcceptableOrUnknown(
          data['requested_language']!,
          _requestedLanguageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestedLanguageMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('full_text')) {
      context.handle(
        _fullTextMeta,
        fullText.isAcceptableOrUnknown(data['full_text']!, _fullTextMeta),
      );
    } else if (isInserting) {
      context.missing(_fullTextMeta);
    }
    if (data.containsKey('article_url')) {
      context.handle(
        _articleUrlMeta,
        articleUrl.isAcceptableOrUnknown(data['article_url']!, _articleUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_articleUrlMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('is_fallback')) {
      context.handle(
        _isFallbackMeta,
        isFallback.isAcceptableOrUnknown(data['is_fallback']!, _isFallbackMeta),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id, requestedLanguage};
  @override
  CachedArticleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedArticleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      requestedLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requested_language'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      fullText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_text'],
      )!,
      articleUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_url'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      isFallback: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_fallback'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedArticlesTable createAlias(String alias) {
    return $CachedArticlesTable(attachedDatabase, alias);
  }
}

class CachedArticleRow extends DataClass
    implements Insertable<CachedArticleRow> {
  final String id;
  final String requestedLanguage;

  /// The language of the text, which differs from [requestedLanguage]
  /// for a fallback.
  final String language;
  final String title;
  final String summary;
  final String fullText;
  final String articleUrl;
  final DateTime updatedAt;
  final String? imageUrl;
  final bool isFallback;

  /// When the copy was stored.
  final DateTime cachedAt;
  const CachedArticleRow({
    required this.id,
    required this.requestedLanguage,
    required this.language,
    required this.title,
    required this.summary,
    required this.fullText,
    required this.articleUrl,
    required this.updatedAt,
    this.imageUrl,
    required this.isFallback,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['requested_language'] = Variable<String>(requestedLanguage);
    map['language'] = Variable<String>(language);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['full_text'] = Variable<String>(fullText);
    map['article_url'] = Variable<String>(articleUrl);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['is_fallback'] = Variable<bool>(isFallback);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedArticlesCompanion toCompanion(bool nullToAbsent) {
    return CachedArticlesCompanion(
      id: Value(id),
      requestedLanguage: Value(requestedLanguage),
      language: Value(language),
      title: Value(title),
      summary: Value(summary),
      fullText: Value(fullText),
      articleUrl: Value(articleUrl),
      updatedAt: Value(updatedAt),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      isFallback: Value(isFallback),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedArticleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedArticleRow(
      id: serializer.fromJson<String>(json['id']),
      requestedLanguage: serializer.fromJson<String>(json['requestedLanguage']),
      language: serializer.fromJson<String>(json['language']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      fullText: serializer.fromJson<String>(json['fullText']),
      articleUrl: serializer.fromJson<String>(json['articleUrl']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      isFallback: serializer.fromJson<bool>(json['isFallback']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'requestedLanguage': serializer.toJson<String>(requestedLanguage),
      'language': serializer.toJson<String>(language),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'fullText': serializer.toJson<String>(fullText),
      'articleUrl': serializer.toJson<String>(articleUrl),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'isFallback': serializer.toJson<bool>(isFallback),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedArticleRow copyWith({
    String? id,
    String? requestedLanguage,
    String? language,
    String? title,
    String? summary,
    String? fullText,
    String? articleUrl,
    DateTime? updatedAt,
    Value<String?> imageUrl = const Value.absent(),
    bool? isFallback,
    DateTime? cachedAt,
  }) => CachedArticleRow(
    id: id ?? this.id,
    requestedLanguage: requestedLanguage ?? this.requestedLanguage,
    language: language ?? this.language,
    title: title ?? this.title,
    summary: summary ?? this.summary,
    fullText: fullText ?? this.fullText,
    articleUrl: articleUrl ?? this.articleUrl,
    updatedAt: updatedAt ?? this.updatedAt,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    isFallback: isFallback ?? this.isFallback,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedArticleRow copyWithCompanion(CachedArticlesCompanion data) {
    return CachedArticleRow(
      id: data.id.present ? data.id.value : this.id,
      requestedLanguage: data.requestedLanguage.present
          ? data.requestedLanguage.value
          : this.requestedLanguage,
      language: data.language.present ? data.language.value : this.language,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      fullText: data.fullText.present ? data.fullText.value : this.fullText,
      articleUrl: data.articleUrl.present
          ? data.articleUrl.value
          : this.articleUrl,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      isFallback: data.isFallback.present
          ? data.isFallback.value
          : this.isFallback,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedArticleRow(')
          ..write('id: $id, ')
          ..write('requestedLanguage: $requestedLanguage, ')
          ..write('language: $language, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('fullText: $fullText, ')
          ..write('articleUrl: $articleUrl, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('isFallback: $isFallback, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    requestedLanguage,
    language,
    title,
    summary,
    fullText,
    articleUrl,
    updatedAt,
    imageUrl,
    isFallback,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedArticleRow &&
          other.id == this.id &&
          other.requestedLanguage == this.requestedLanguage &&
          other.language == this.language &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.fullText == this.fullText &&
          other.articleUrl == this.articleUrl &&
          other.updatedAt == this.updatedAt &&
          other.imageUrl == this.imageUrl &&
          other.isFallback == this.isFallback &&
          other.cachedAt == this.cachedAt);
}

class CachedArticlesCompanion extends UpdateCompanion<CachedArticleRow> {
  final Value<String> id;
  final Value<String> requestedLanguage;
  final Value<String> language;
  final Value<String> title;
  final Value<String> summary;
  final Value<String> fullText;
  final Value<String> articleUrl;
  final Value<DateTime> updatedAt;
  final Value<String?> imageUrl;
  final Value<bool> isFallback;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedArticlesCompanion({
    this.id = const Value.absent(),
    this.requestedLanguage = const Value.absent(),
    this.language = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.fullText = const Value.absent(),
    this.articleUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.isFallback = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedArticlesCompanion.insert({
    required String id,
    required String requestedLanguage,
    required String language,
    required String title,
    required String summary,
    required String fullText,
    required String articleUrl,
    required DateTime updatedAt,
    this.imageUrl = const Value.absent(),
    this.isFallback = const Value.absent(),
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       requestedLanguage = Value(requestedLanguage),
       language = Value(language),
       title = Value(title),
       summary = Value(summary),
       fullText = Value(fullText),
       articleUrl = Value(articleUrl),
       updatedAt = Value(updatedAt),
       cachedAt = Value(cachedAt);
  static Insertable<CachedArticleRow> custom({
    Expression<String>? id,
    Expression<String>? requestedLanguage,
    Expression<String>? language,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? fullText,
    Expression<String>? articleUrl,
    Expression<DateTime>? updatedAt,
    Expression<String>? imageUrl,
    Expression<bool>? isFallback,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (requestedLanguage != null) 'requested_language': requestedLanguage,
      if (language != null) 'language': language,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (fullText != null) 'full_text': fullText,
      if (articleUrl != null) 'article_url': articleUrl,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (imageUrl != null) 'image_url': imageUrl,
      if (isFallback != null) 'is_fallback': isFallback,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedArticlesCompanion copyWith({
    Value<String>? id,
    Value<String>? requestedLanguage,
    Value<String>? language,
    Value<String>? title,
    Value<String>? summary,
    Value<String>? fullText,
    Value<String>? articleUrl,
    Value<DateTime>? updatedAt,
    Value<String?>? imageUrl,
    Value<bool>? isFallback,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedArticlesCompanion(
      id: id ?? this.id,
      requestedLanguage: requestedLanguage ?? this.requestedLanguage,
      language: language ?? this.language,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      fullText: fullText ?? this.fullText,
      articleUrl: articleUrl ?? this.articleUrl,
      updatedAt: updatedAt ?? this.updatedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      isFallback: isFallback ?? this.isFallback,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (requestedLanguage.present) {
      map['requested_language'] = Variable<String>(requestedLanguage.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (fullText.present) {
      map['full_text'] = Variable<String>(fullText.value);
    }
    if (articleUrl.present) {
      map['article_url'] = Variable<String>(articleUrl.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (isFallback.present) {
      map['is_fallback'] = Variable<bool>(isFallback.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedArticlesCompanion(')
          ..write('id: $id, ')
          ..write('requestedLanguage: $requestedLanguage, ')
          ..write('language: $language, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('fullText: $fullText, ')
          ..write('articleUrl: $articleUrl, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('isFallback: $isFallback, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeaturedDaysTable extends FeaturedDays
    with TableInfo<$FeaturedDaysTable, FeaturedDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeaturedDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestedLanguageMeta = const VerificationMeta(
    'requestedLanguage',
  );
  @override
  late final GeneratedColumn<String> requestedLanguage =
      GeneratedColumn<String>(
        'requested_language',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _articleIdMeta = const VerificationMeta(
    'articleId',
  );
  @override
  late final GeneratedColumn<String> articleId = GeneratedColumn<String>(
    'article_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, requestedLanguage, articleId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'featured_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeaturedDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('requested_language')) {
      context.handle(
        _requestedLanguageMeta,
        requestedLanguage.isAcceptableOrUnknown(
          data['requested_language']!,
          _requestedLanguageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestedLanguageMeta);
    }
    if (data.containsKey('article_id')) {
      context.handle(
        _articleIdMeta,
        articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_articleIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, requestedLanguage};
  @override
  FeaturedDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeaturedDayRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      requestedLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requested_language'],
      )!,
      articleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_id'],
      )!,
    );
  }

  @override
  $FeaturedDaysTable createAlias(String alias) {
    return $FeaturedDaysTable(attachedDatabase, alias);
  }
}

class FeaturedDayRow extends DataClass implements Insertable<FeaturedDayRow> {
  /// `2026-12-19`.
  final String day;
  final String requestedLanguage;
  final String articleId;
  const FeaturedDayRow({
    required this.day,
    required this.requestedLanguage,
    required this.articleId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['requested_language'] = Variable<String>(requestedLanguage);
    map['article_id'] = Variable<String>(articleId);
    return map;
  }

  FeaturedDaysCompanion toCompanion(bool nullToAbsent) {
    return FeaturedDaysCompanion(
      day: Value(day),
      requestedLanguage: Value(requestedLanguage),
      articleId: Value(articleId),
    );
  }

  factory FeaturedDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeaturedDayRow(
      day: serializer.fromJson<String>(json['day']),
      requestedLanguage: serializer.fromJson<String>(json['requestedLanguage']),
      articleId: serializer.fromJson<String>(json['articleId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'requestedLanguage': serializer.toJson<String>(requestedLanguage),
      'articleId': serializer.toJson<String>(articleId),
    };
  }

  FeaturedDayRow copyWith({
    String? day,
    String? requestedLanguage,
    String? articleId,
  }) => FeaturedDayRow(
    day: day ?? this.day,
    requestedLanguage: requestedLanguage ?? this.requestedLanguage,
    articleId: articleId ?? this.articleId,
  );
  FeaturedDayRow copyWithCompanion(FeaturedDaysCompanion data) {
    return FeaturedDayRow(
      day: data.day.present ? data.day.value : this.day,
      requestedLanguage: data.requestedLanguage.present
          ? data.requestedLanguage.value
          : this.requestedLanguage,
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeaturedDayRow(')
          ..write('day: $day, ')
          ..write('requestedLanguage: $requestedLanguage, ')
          ..write('articleId: $articleId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, requestedLanguage, articleId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeaturedDayRow &&
          other.day == this.day &&
          other.requestedLanguage == this.requestedLanguage &&
          other.articleId == this.articleId);
}

class FeaturedDaysCompanion extends UpdateCompanion<FeaturedDayRow> {
  final Value<String> day;
  final Value<String> requestedLanguage;
  final Value<String> articleId;
  final Value<int> rowid;
  const FeaturedDaysCompanion({
    this.day = const Value.absent(),
    this.requestedLanguage = const Value.absent(),
    this.articleId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeaturedDaysCompanion.insert({
    required String day,
    required String requestedLanguage,
    required String articleId,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       requestedLanguage = Value(requestedLanguage),
       articleId = Value(articleId);
  static Insertable<FeaturedDayRow> custom({
    Expression<String>? day,
    Expression<String>? requestedLanguage,
    Expression<String>? articleId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (requestedLanguage != null) 'requested_language': requestedLanguage,
      if (articleId != null) 'article_id': articleId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeaturedDaysCompanion copyWith({
    Value<String>? day,
    Value<String>? requestedLanguage,
    Value<String>? articleId,
    Value<int>? rowid,
  }) {
    return FeaturedDaysCompanion(
      day: day ?? this.day,
      requestedLanguage: requestedLanguage ?? this.requestedLanguage,
      articleId: articleId ?? this.articleId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (requestedLanguage.present) {
      map['requested_language'] = Variable<String>(requestedLanguage.value);
    }
    if (articleId.present) {
      map['article_id'] = Variable<String>(articleId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeaturedDaysCompanion(')
          ..write('day: $day, ')
          ..write('requestedLanguage: $requestedLanguage, ')
          ..write('articleId: $articleId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedFactsTable extends CachedFacts
    with TableInfo<$CachedFactsTable, CachedFactsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedFactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestedLanguageMeta = const VerificationMeta(
    'requestedLanguage',
  );
  @override
  late final GeneratedColumn<String> requestedLanguage =
      GeneratedColumn<String>(
        'requested_language',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _factsJsonMeta = const VerificationMeta(
    'factsJson',
  );
  @override
  late final GeneratedColumn<String> factsJson = GeneratedColumn<String>(
    'facts_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, requestedLanguage, factsJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_facts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedFactsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('requested_language')) {
      context.handle(
        _requestedLanguageMeta,
        requestedLanguage.isAcceptableOrUnknown(
          data['requested_language']!,
          _requestedLanguageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestedLanguageMeta);
    }
    if (data.containsKey('facts_json')) {
      context.handle(
        _factsJsonMeta,
        factsJson.isAcceptableOrUnknown(data['facts_json']!, _factsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_factsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, requestedLanguage};
  @override
  CachedFactsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedFactsRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      requestedLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requested_language'],
      )!,
      factsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}facts_json'],
      )!,
    );
  }

  @override
  $CachedFactsTable createAlias(String alias) {
    return $CachedFactsTable(attachedDatabase, alias);
  }
}

class CachedFactsRow extends DataClass implements Insertable<CachedFactsRow> {
  final String day;
  final String requestedLanguage;
  final String factsJson;
  const CachedFactsRow({
    required this.day,
    required this.requestedLanguage,
    required this.factsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['requested_language'] = Variable<String>(requestedLanguage);
    map['facts_json'] = Variable<String>(factsJson);
    return map;
  }

  CachedFactsCompanion toCompanion(bool nullToAbsent) {
    return CachedFactsCompanion(
      day: Value(day),
      requestedLanguage: Value(requestedLanguage),
      factsJson: Value(factsJson),
    );
  }

  factory CachedFactsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedFactsRow(
      day: serializer.fromJson<String>(json['day']),
      requestedLanguage: serializer.fromJson<String>(json['requestedLanguage']),
      factsJson: serializer.fromJson<String>(json['factsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'requestedLanguage': serializer.toJson<String>(requestedLanguage),
      'factsJson': serializer.toJson<String>(factsJson),
    };
  }

  CachedFactsRow copyWith({
    String? day,
    String? requestedLanguage,
    String? factsJson,
  }) => CachedFactsRow(
    day: day ?? this.day,
    requestedLanguage: requestedLanguage ?? this.requestedLanguage,
    factsJson: factsJson ?? this.factsJson,
  );
  CachedFactsRow copyWithCompanion(CachedFactsCompanion data) {
    return CachedFactsRow(
      day: data.day.present ? data.day.value : this.day,
      requestedLanguage: data.requestedLanguage.present
          ? data.requestedLanguage.value
          : this.requestedLanguage,
      factsJson: data.factsJson.present ? data.factsJson.value : this.factsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedFactsRow(')
          ..write('day: $day, ')
          ..write('requestedLanguage: $requestedLanguage, ')
          ..write('factsJson: $factsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, requestedLanguage, factsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedFactsRow &&
          other.day == this.day &&
          other.requestedLanguage == this.requestedLanguage &&
          other.factsJson == this.factsJson);
}

class CachedFactsCompanion extends UpdateCompanion<CachedFactsRow> {
  final Value<String> day;
  final Value<String> requestedLanguage;
  final Value<String> factsJson;
  final Value<int> rowid;
  const CachedFactsCompanion({
    this.day = const Value.absent(),
    this.requestedLanguage = const Value.absent(),
    this.factsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedFactsCompanion.insert({
    required String day,
    required String requestedLanguage,
    required String factsJson,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       requestedLanguage = Value(requestedLanguage),
       factsJson = Value(factsJson);
  static Insertable<CachedFactsRow> custom({
    Expression<String>? day,
    Expression<String>? requestedLanguage,
    Expression<String>? factsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (requestedLanguage != null) 'requested_language': requestedLanguage,
      if (factsJson != null) 'facts_json': factsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedFactsCompanion copyWith({
    Value<String>? day,
    Value<String>? requestedLanguage,
    Value<String>? factsJson,
    Value<int>? rowid,
  }) {
    return CachedFactsCompanion(
      day: day ?? this.day,
      requestedLanguage: requestedLanguage ?? this.requestedLanguage,
      factsJson: factsJson ?? this.factsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (requestedLanguage.present) {
      map['requested_language'] = Variable<String>(requestedLanguage.value);
    }
    if (factsJson.present) {
      map['facts_json'] = Variable<String>(factsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedFactsCompanion(')
          ..write('day: $day, ')
          ..write('requestedLanguage: $requestedLanguage, ')
          ..write('factsJson: $factsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavouriteArticlesTable extends FavouriteArticles
    with TableInfo<$FavouriteArticlesTable, FavouriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavouriteArticlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _articleIdMeta = const VerificationMeta(
    'articleId',
  );
  @override
  late final GeneratedColumn<String> articleId = GeneratedColumn<String>(
    'article_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullTextMeta = const VerificationMeta(
    'fullText',
  );
  @override
  late final GeneratedColumn<String> fullText = GeneratedColumn<String>(
    'full_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _articleUrlMeta = const VerificationMeta(
    'articleUrl',
  );
  @override
  late final GeneratedColumn<String> articleUrl = GeneratedColumn<String>(
    'article_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFallbackMeta = const VerificationMeta(
    'isFallback',
  );
  @override
  late final GeneratedColumn<bool> isFallback = GeneratedColumn<bool>(
    'is_fallback',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_fallback" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    articleId,
    id,
    userId,
    savedAt,
    title,
    language,
    summary,
    fullText,
    articleUrl,
    updatedAt,
    imageUrl,
    isFallback,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favourite_articles';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavouriteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('article_id')) {
      context.handle(
        _articleIdMeta,
        articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_articleIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('full_text')) {
      context.handle(
        _fullTextMeta,
        fullText.isAcceptableOrUnknown(data['full_text']!, _fullTextMeta),
      );
    } else if (isInserting) {
      context.missing(_fullTextMeta);
    }
    if (data.containsKey('article_url')) {
      context.handle(
        _articleUrlMeta,
        articleUrl.isAcceptableOrUnknown(data['article_url']!, _articleUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_articleUrlMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('is_fallback')) {
      context.handle(
        _isFallbackMeta,
        isFallback.isAcceptableOrUnknown(data['is_fallback']!, _isFallbackMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {articleId};
  @override
  FavouriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavouriteRow(
      articleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      fullText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_text'],
      )!,
      articleUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_url'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      isFallback: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_fallback'],
      )!,
    );
  }

  @override
  $FavouriteArticlesTable createAlias(String alias) {
    return $FavouriteArticlesTable(attachedDatabase, alias);
  }
}

class FavouriteRow extends DataClass implements Insertable<FavouriteRow> {
  final String articleId;
  final String id;
  final String? userId;
  final DateTime savedAt;
  final String title;
  final String language;
  final String summary;
  final String fullText;
  final String articleUrl;
  final DateTime updatedAt;
  final String? imageUrl;
  final bool isFallback;
  const FavouriteRow({
    required this.articleId,
    required this.id,
    this.userId,
    required this.savedAt,
    required this.title,
    required this.language,
    required this.summary,
    required this.fullText,
    required this.articleUrl,
    required this.updatedAt,
    this.imageUrl,
    required this.isFallback,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['article_id'] = Variable<String>(articleId);
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['saved_at'] = Variable<DateTime>(savedAt);
    map['title'] = Variable<String>(title);
    map['language'] = Variable<String>(language);
    map['summary'] = Variable<String>(summary);
    map['full_text'] = Variable<String>(fullText);
    map['article_url'] = Variable<String>(articleUrl);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['is_fallback'] = Variable<bool>(isFallback);
    return map;
  }

  FavouriteArticlesCompanion toCompanion(bool nullToAbsent) {
    return FavouriteArticlesCompanion(
      articleId: Value(articleId),
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      savedAt: Value(savedAt),
      title: Value(title),
      language: Value(language),
      summary: Value(summary),
      fullText: Value(fullText),
      articleUrl: Value(articleUrl),
      updatedAt: Value(updatedAt),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      isFallback: Value(isFallback),
    );
  }

  factory FavouriteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavouriteRow(
      articleId: serializer.fromJson<String>(json['articleId']),
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
      title: serializer.fromJson<String>(json['title']),
      language: serializer.fromJson<String>(json['language']),
      summary: serializer.fromJson<String>(json['summary']),
      fullText: serializer.fromJson<String>(json['fullText']),
      articleUrl: serializer.fromJson<String>(json['articleUrl']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      isFallback: serializer.fromJson<bool>(json['isFallback']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'articleId': serializer.toJson<String>(articleId),
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'savedAt': serializer.toJson<DateTime>(savedAt),
      'title': serializer.toJson<String>(title),
      'language': serializer.toJson<String>(language),
      'summary': serializer.toJson<String>(summary),
      'fullText': serializer.toJson<String>(fullText),
      'articleUrl': serializer.toJson<String>(articleUrl),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'isFallback': serializer.toJson<bool>(isFallback),
    };
  }

  FavouriteRow copyWith({
    String? articleId,
    String? id,
    Value<String?> userId = const Value.absent(),
    DateTime? savedAt,
    String? title,
    String? language,
    String? summary,
    String? fullText,
    String? articleUrl,
    DateTime? updatedAt,
    Value<String?> imageUrl = const Value.absent(),
    bool? isFallback,
  }) => FavouriteRow(
    articleId: articleId ?? this.articleId,
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    savedAt: savedAt ?? this.savedAt,
    title: title ?? this.title,
    language: language ?? this.language,
    summary: summary ?? this.summary,
    fullText: fullText ?? this.fullText,
    articleUrl: articleUrl ?? this.articleUrl,
    updatedAt: updatedAt ?? this.updatedAt,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    isFallback: isFallback ?? this.isFallback,
  );
  FavouriteRow copyWithCompanion(FavouriteArticlesCompanion data) {
    return FavouriteRow(
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      title: data.title.present ? data.title.value : this.title,
      language: data.language.present ? data.language.value : this.language,
      summary: data.summary.present ? data.summary.value : this.summary,
      fullText: data.fullText.present ? data.fullText.value : this.fullText,
      articleUrl: data.articleUrl.present
          ? data.articleUrl.value
          : this.articleUrl,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      isFallback: data.isFallback.present
          ? data.isFallback.value
          : this.isFallback,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavouriteRow(')
          ..write('articleId: $articleId, ')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('savedAt: $savedAt, ')
          ..write('title: $title, ')
          ..write('language: $language, ')
          ..write('summary: $summary, ')
          ..write('fullText: $fullText, ')
          ..write('articleUrl: $articleUrl, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('isFallback: $isFallback')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    articleId,
    id,
    userId,
    savedAt,
    title,
    language,
    summary,
    fullText,
    articleUrl,
    updatedAt,
    imageUrl,
    isFallback,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavouriteRow &&
          other.articleId == this.articleId &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.savedAt == this.savedAt &&
          other.title == this.title &&
          other.language == this.language &&
          other.summary == this.summary &&
          other.fullText == this.fullText &&
          other.articleUrl == this.articleUrl &&
          other.updatedAt == this.updatedAt &&
          other.imageUrl == this.imageUrl &&
          other.isFallback == this.isFallback);
}

class FavouriteArticlesCompanion extends UpdateCompanion<FavouriteRow> {
  final Value<String> articleId;
  final Value<String> id;
  final Value<String?> userId;
  final Value<DateTime> savedAt;
  final Value<String> title;
  final Value<String> language;
  final Value<String> summary;
  final Value<String> fullText;
  final Value<String> articleUrl;
  final Value<DateTime> updatedAt;
  final Value<String?> imageUrl;
  final Value<bool> isFallback;
  final Value<int> rowid;
  const FavouriteArticlesCompanion({
    this.articleId = const Value.absent(),
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.language = const Value.absent(),
    this.summary = const Value.absent(),
    this.fullText = const Value.absent(),
    this.articleUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.isFallback = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavouriteArticlesCompanion.insert({
    required String articleId,
    required String id,
    this.userId = const Value.absent(),
    required DateTime savedAt,
    required String title,
    required String language,
    required String summary,
    required String fullText,
    required String articleUrl,
    required DateTime updatedAt,
    this.imageUrl = const Value.absent(),
    this.isFallback = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : articleId = Value(articleId),
       id = Value(id),
       savedAt = Value(savedAt),
       title = Value(title),
       language = Value(language),
       summary = Value(summary),
       fullText = Value(fullText),
       articleUrl = Value(articleUrl),
       updatedAt = Value(updatedAt);
  static Insertable<FavouriteRow> custom({
    Expression<String>? articleId,
    Expression<String>? id,
    Expression<String>? userId,
    Expression<DateTime>? savedAt,
    Expression<String>? title,
    Expression<String>? language,
    Expression<String>? summary,
    Expression<String>? fullText,
    Expression<String>? articleUrl,
    Expression<DateTime>? updatedAt,
    Expression<String>? imageUrl,
    Expression<bool>? isFallback,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (articleId != null) 'article_id': articleId,
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (savedAt != null) 'saved_at': savedAt,
      if (title != null) 'title': title,
      if (language != null) 'language': language,
      if (summary != null) 'summary': summary,
      if (fullText != null) 'full_text': fullText,
      if (articleUrl != null) 'article_url': articleUrl,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (imageUrl != null) 'image_url': imageUrl,
      if (isFallback != null) 'is_fallback': isFallback,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavouriteArticlesCompanion copyWith({
    Value<String>? articleId,
    Value<String>? id,
    Value<String?>? userId,
    Value<DateTime>? savedAt,
    Value<String>? title,
    Value<String>? language,
    Value<String>? summary,
    Value<String>? fullText,
    Value<String>? articleUrl,
    Value<DateTime>? updatedAt,
    Value<String?>? imageUrl,
    Value<bool>? isFallback,
    Value<int>? rowid,
  }) {
    return FavouriteArticlesCompanion(
      articleId: articleId ?? this.articleId,
      id: id ?? this.id,
      userId: userId ?? this.userId,
      savedAt: savedAt ?? this.savedAt,
      title: title ?? this.title,
      language: language ?? this.language,
      summary: summary ?? this.summary,
      fullText: fullText ?? this.fullText,
      articleUrl: articleUrl ?? this.articleUrl,
      updatedAt: updatedAt ?? this.updatedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      isFallback: isFallback ?? this.isFallback,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (articleId.present) {
      map['article_id'] = Variable<String>(articleId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (fullText.present) {
      map['full_text'] = Variable<String>(fullText.value);
    }
    if (articleUrl.present) {
      map['article_url'] = Variable<String>(articleUrl.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (isFallback.present) {
      map['is_fallback'] = Variable<bool>(isFallback.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavouriteArticlesCompanion(')
          ..write('articleId: $articleId, ')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('savedAt: $savedAt, ')
          ..write('title: $title, ')
          ..write('language: $language, ')
          ..write('summary: $summary, ')
          ..write('fullText: $fullText, ')
          ..write('articleUrl: $articleUrl, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('isFallback: $isFallback, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedArticlesTable cachedArticles = $CachedArticlesTable(this);
  late final $FeaturedDaysTable featuredDays = $FeaturedDaysTable(this);
  late final $CachedFactsTable cachedFacts = $CachedFactsTable(this);
  late final $FavouriteArticlesTable favouriteArticles =
      $FavouriteArticlesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedArticles,
    featuredDays,
    cachedFacts,
    favouriteArticles,
  ];
}

typedef $$CachedArticlesTableCreateCompanionBuilder =
    CachedArticlesCompanion Function({
      required String id,
      required String requestedLanguage,
      required String language,
      required String title,
      required String summary,
      required String fullText,
      required String articleUrl,
      required DateTime updatedAt,
      Value<String?> imageUrl,
      Value<bool> isFallback,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedArticlesTableUpdateCompanionBuilder =
    CachedArticlesCompanion Function({
      Value<String> id,
      Value<String> requestedLanguage,
      Value<String> language,
      Value<String> title,
      Value<String> summary,
      Value<String> fullText,
      Value<String> articleUrl,
      Value<DateTime> updatedAt,
      Value<String?> imageUrl,
      Value<bool> isFallback,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedArticlesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedArticlesTable> {
  $$CachedArticlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullText => $composableBuilder(
    column: $table.fullText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get articleUrl => $composableBuilder(
    column: $table.articleUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFallback => $composableBuilder(
    column: $table.isFallback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedArticlesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedArticlesTable> {
  $$CachedArticlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullText => $composableBuilder(
    column: $table.fullText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get articleUrl => $composableBuilder(
    column: $table.articleUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFallback => $composableBuilder(
    column: $table.isFallback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedArticlesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedArticlesTable> {
  $$CachedArticlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get fullText =>
      $composableBuilder(column: $table.fullText, builder: (column) => column);

  GeneratedColumn<String> get articleUrl => $composableBuilder(
    column: $table.articleUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<bool> get isFallback => $composableBuilder(
    column: $table.isFallback,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedArticlesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedArticlesTable,
          CachedArticleRow,
          $$CachedArticlesTableFilterComposer,
          $$CachedArticlesTableOrderingComposer,
          $$CachedArticlesTableAnnotationComposer,
          $$CachedArticlesTableCreateCompanionBuilder,
          $$CachedArticlesTableUpdateCompanionBuilder,
          (
            CachedArticleRow,
            BaseReferences<
              _$AppDatabase,
              $CachedArticlesTable,
              CachedArticleRow
            >,
          ),
          CachedArticleRow,
          PrefetchHooks Function()
        > {
  $$CachedArticlesTableTableManager(
    _$AppDatabase db,
    $CachedArticlesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedArticlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedArticlesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedArticlesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> requestedLanguage = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> fullText = const Value.absent(),
                Value<String> articleUrl = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> isFallback = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedArticlesCompanion(
                id: id,
                requestedLanguage: requestedLanguage,
                language: language,
                title: title,
                summary: summary,
                fullText: fullText,
                articleUrl: articleUrl,
                updatedAt: updatedAt,
                imageUrl: imageUrl,
                isFallback: isFallback,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String requestedLanguage,
                required String language,
                required String title,
                required String summary,
                required String fullText,
                required String articleUrl,
                required DateTime updatedAt,
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> isFallback = const Value.absent(),
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedArticlesCompanion.insert(
                id: id,
                requestedLanguage: requestedLanguage,
                language: language,
                title: title,
                summary: summary,
                fullText: fullText,
                articleUrl: articleUrl,
                updatedAt: updatedAt,
                imageUrl: imageUrl,
                isFallback: isFallback,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedArticlesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedArticlesTable,
      CachedArticleRow,
      $$CachedArticlesTableFilterComposer,
      $$CachedArticlesTableOrderingComposer,
      $$CachedArticlesTableAnnotationComposer,
      $$CachedArticlesTableCreateCompanionBuilder,
      $$CachedArticlesTableUpdateCompanionBuilder,
      (
        CachedArticleRow,
        BaseReferences<_$AppDatabase, $CachedArticlesTable, CachedArticleRow>,
      ),
      CachedArticleRow,
      PrefetchHooks Function()
    >;
typedef $$FeaturedDaysTableCreateCompanionBuilder =
    FeaturedDaysCompanion Function({
      required String day,
      required String requestedLanguage,
      required String articleId,
      Value<int> rowid,
    });
typedef $$FeaturedDaysTableUpdateCompanionBuilder =
    FeaturedDaysCompanion Function({
      Value<String> day,
      Value<String> requestedLanguage,
      Value<String> articleId,
      Value<int> rowid,
    });

class $$FeaturedDaysTableFilterComposer
    extends Composer<_$AppDatabase, $FeaturedDaysTable> {
  $$FeaturedDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get articleId => $composableBuilder(
    column: $table.articleId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeaturedDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $FeaturedDaysTable> {
  $$FeaturedDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get articleId => $composableBuilder(
    column: $table.articleId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeaturedDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeaturedDaysTable> {
  $$FeaturedDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get articleId =>
      $composableBuilder(column: $table.articleId, builder: (column) => column);
}

class $$FeaturedDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeaturedDaysTable,
          FeaturedDayRow,
          $$FeaturedDaysTableFilterComposer,
          $$FeaturedDaysTableOrderingComposer,
          $$FeaturedDaysTableAnnotationComposer,
          $$FeaturedDaysTableCreateCompanionBuilder,
          $$FeaturedDaysTableUpdateCompanionBuilder,
          (
            FeaturedDayRow,
            BaseReferences<_$AppDatabase, $FeaturedDaysTable, FeaturedDayRow>,
          ),
          FeaturedDayRow,
          PrefetchHooks Function()
        > {
  $$FeaturedDaysTableTableManager(_$AppDatabase db, $FeaturedDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeaturedDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeaturedDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeaturedDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> requestedLanguage = const Value.absent(),
                Value<String> articleId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeaturedDaysCompanion(
                day: day,
                requestedLanguage: requestedLanguage,
                articleId: articleId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String requestedLanguage,
                required String articleId,
                Value<int> rowid = const Value.absent(),
              }) => FeaturedDaysCompanion.insert(
                day: day,
                requestedLanguage: requestedLanguage,
                articleId: articleId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeaturedDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeaturedDaysTable,
      FeaturedDayRow,
      $$FeaturedDaysTableFilterComposer,
      $$FeaturedDaysTableOrderingComposer,
      $$FeaturedDaysTableAnnotationComposer,
      $$FeaturedDaysTableCreateCompanionBuilder,
      $$FeaturedDaysTableUpdateCompanionBuilder,
      (
        FeaturedDayRow,
        BaseReferences<_$AppDatabase, $FeaturedDaysTable, FeaturedDayRow>,
      ),
      FeaturedDayRow,
      PrefetchHooks Function()
    >;
typedef $$CachedFactsTableCreateCompanionBuilder =
    CachedFactsCompanion Function({
      required String day,
      required String requestedLanguage,
      required String factsJson,
      Value<int> rowid,
    });
typedef $$CachedFactsTableUpdateCompanionBuilder =
    CachedFactsCompanion Function({
      Value<String> day,
      Value<String> requestedLanguage,
      Value<String> factsJson,
      Value<int> rowid,
    });

class $$CachedFactsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedFactsTable> {
  $$CachedFactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get factsJson => $composableBuilder(
    column: $table.factsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedFactsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedFactsTable> {
  $$CachedFactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get factsJson => $composableBuilder(
    column: $table.factsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedFactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedFactsTable> {
  $$CachedFactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get factsJson =>
      $composableBuilder(column: $table.factsJson, builder: (column) => column);
}

class $$CachedFactsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedFactsTable,
          CachedFactsRow,
          $$CachedFactsTableFilterComposer,
          $$CachedFactsTableOrderingComposer,
          $$CachedFactsTableAnnotationComposer,
          $$CachedFactsTableCreateCompanionBuilder,
          $$CachedFactsTableUpdateCompanionBuilder,
          (
            CachedFactsRow,
            BaseReferences<_$AppDatabase, $CachedFactsTable, CachedFactsRow>,
          ),
          CachedFactsRow,
          PrefetchHooks Function()
        > {
  $$CachedFactsTableTableManager(_$AppDatabase db, $CachedFactsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedFactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedFactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedFactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> requestedLanguage = const Value.absent(),
                Value<String> factsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedFactsCompanion(
                day: day,
                requestedLanguage: requestedLanguage,
                factsJson: factsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String requestedLanguage,
                required String factsJson,
                Value<int> rowid = const Value.absent(),
              }) => CachedFactsCompanion.insert(
                day: day,
                requestedLanguage: requestedLanguage,
                factsJson: factsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedFactsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedFactsTable,
      CachedFactsRow,
      $$CachedFactsTableFilterComposer,
      $$CachedFactsTableOrderingComposer,
      $$CachedFactsTableAnnotationComposer,
      $$CachedFactsTableCreateCompanionBuilder,
      $$CachedFactsTableUpdateCompanionBuilder,
      (
        CachedFactsRow,
        BaseReferences<_$AppDatabase, $CachedFactsTable, CachedFactsRow>,
      ),
      CachedFactsRow,
      PrefetchHooks Function()
    >;
typedef $$FavouriteArticlesTableCreateCompanionBuilder =
    FavouriteArticlesCompanion Function({
      required String articleId,
      required String id,
      Value<String?> userId,
      required DateTime savedAt,
      required String title,
      required String language,
      required String summary,
      required String fullText,
      required String articleUrl,
      required DateTime updatedAt,
      Value<String?> imageUrl,
      Value<bool> isFallback,
      Value<int> rowid,
    });
typedef $$FavouriteArticlesTableUpdateCompanionBuilder =
    FavouriteArticlesCompanion Function({
      Value<String> articleId,
      Value<String> id,
      Value<String?> userId,
      Value<DateTime> savedAt,
      Value<String> title,
      Value<String> language,
      Value<String> summary,
      Value<String> fullText,
      Value<String> articleUrl,
      Value<DateTime> updatedAt,
      Value<String?> imageUrl,
      Value<bool> isFallback,
      Value<int> rowid,
    });

class $$FavouriteArticlesTableFilterComposer
    extends Composer<_$AppDatabase, $FavouriteArticlesTable> {
  $$FavouriteArticlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get articleId => $composableBuilder(
    column: $table.articleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullText => $composableBuilder(
    column: $table.fullText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get articleUrl => $composableBuilder(
    column: $table.articleUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFallback => $composableBuilder(
    column: $table.isFallback,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavouriteArticlesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavouriteArticlesTable> {
  $$FavouriteArticlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get articleId => $composableBuilder(
    column: $table.articleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullText => $composableBuilder(
    column: $table.fullText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get articleUrl => $composableBuilder(
    column: $table.articleUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFallback => $composableBuilder(
    column: $table.isFallback,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavouriteArticlesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavouriteArticlesTable> {
  $$FavouriteArticlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get articleId =>
      $composableBuilder(column: $table.articleId, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get fullText =>
      $composableBuilder(column: $table.fullText, builder: (column) => column);

  GeneratedColumn<String> get articleUrl => $composableBuilder(
    column: $table.articleUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<bool> get isFallback => $composableBuilder(
    column: $table.isFallback,
    builder: (column) => column,
  );
}

class $$FavouriteArticlesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavouriteArticlesTable,
          FavouriteRow,
          $$FavouriteArticlesTableFilterComposer,
          $$FavouriteArticlesTableOrderingComposer,
          $$FavouriteArticlesTableAnnotationComposer,
          $$FavouriteArticlesTableCreateCompanionBuilder,
          $$FavouriteArticlesTableUpdateCompanionBuilder,
          (
            FavouriteRow,
            BaseReferences<
              _$AppDatabase,
              $FavouriteArticlesTable,
              FavouriteRow
            >,
          ),
          FavouriteRow,
          PrefetchHooks Function()
        > {
  $$FavouriteArticlesTableTableManager(
    _$AppDatabase db,
    $FavouriteArticlesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavouriteArticlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavouriteArticlesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavouriteArticlesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> articleId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> fullText = const Value.absent(),
                Value<String> articleUrl = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> isFallback = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavouriteArticlesCompanion(
                articleId: articleId,
                id: id,
                userId: userId,
                savedAt: savedAt,
                title: title,
                language: language,
                summary: summary,
                fullText: fullText,
                articleUrl: articleUrl,
                updatedAt: updatedAt,
                imageUrl: imageUrl,
                isFallback: isFallback,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String articleId,
                required String id,
                Value<String?> userId = const Value.absent(),
                required DateTime savedAt,
                required String title,
                required String language,
                required String summary,
                required String fullText,
                required String articleUrl,
                required DateTime updatedAt,
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> isFallback = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavouriteArticlesCompanion.insert(
                articleId: articleId,
                id: id,
                userId: userId,
                savedAt: savedAt,
                title: title,
                language: language,
                summary: summary,
                fullText: fullText,
                articleUrl: articleUrl,
                updatedAt: updatedAt,
                imageUrl: imageUrl,
                isFallback: isFallback,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavouriteArticlesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavouriteArticlesTable,
      FavouriteRow,
      $$FavouriteArticlesTableFilterComposer,
      $$FavouriteArticlesTableOrderingComposer,
      $$FavouriteArticlesTableAnnotationComposer,
      $$FavouriteArticlesTableCreateCompanionBuilder,
      $$FavouriteArticlesTableUpdateCompanionBuilder,
      (
        FavouriteRow,
        BaseReferences<_$AppDatabase, $FavouriteArticlesTable, FavouriteRow>,
      ),
      FavouriteRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedArticlesTableTableManager get cachedArticles =>
      $$CachedArticlesTableTableManager(_db, _db.cachedArticles);
  $$FeaturedDaysTableTableManager get featuredDays =>
      $$FeaturedDaysTableTableManager(_db, _db.featuredDays);
  $$CachedFactsTableTableManager get cachedFacts =>
      $$CachedFactsTableTableManager(_db, _db.cachedFacts);
  $$FavouriteArticlesTableTableManager get favouriteArticles =>
      $$FavouriteArticlesTableTableManager(_db, _db.favouriteArticles);
}

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The one database of the app, open for the whole run.

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

/// The one database of the app, open for the whole run.

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  /// The one database of the app, open for the whole run.
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'365ef3f215d780c29a21b6328f0b547a8363c6a6';
