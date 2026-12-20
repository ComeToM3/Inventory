// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_database.dart';

// ignore_for_file: type=lint
class $InventoriesTable extends Inventories
    with TableInfo<$InventoriesTable, Inventory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _singletonKeyMeta = const VerificationMeta(
    'singletonKey',
  );
  @override
  late final GeneratedColumn<int> singletonKey = GeneratedColumn<int>(
    'singleton_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    singletonKey,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Inventory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('singleton_key')) {
      context.handle(
        _singletonKeyMeta,
        singletonKey.isAcceptableOrUnknown(
          data['singleton_key']!,
          _singletonKeyMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Inventory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Inventory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      singletonKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton_key'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $InventoriesTable createAlias(String alias) {
    return $InventoriesTable(attachedDatabase, alias);
  }
}

class Inventory extends DataClass implements Insertable<Inventory> {
  final String id;
  final int singletonKey;
  final String createdAt;
  final String updatedAt;
  const Inventory({
    required this.id,
    required this.singletonKey,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['singleton_key'] = Variable<int>(singletonKey);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  InventoriesCompanion toCompanion(bool nullToAbsent) {
    return InventoriesCompanion(
      id: Value(id),
      singletonKey: Value(singletonKey),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Inventory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Inventory(
      id: serializer.fromJson<String>(json['id']),
      singletonKey: serializer.fromJson<int>(json['singletonKey']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'singletonKey': serializer.toJson<int>(singletonKey),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  Inventory copyWith({
    String? id,
    int? singletonKey,
    String? createdAt,
    String? updatedAt,
  }) => Inventory(
    id: id ?? this.id,
    singletonKey: singletonKey ?? this.singletonKey,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Inventory copyWithCompanion(InventoriesCompanion data) {
    return Inventory(
      id: data.id.present ? data.id.value : this.id,
      singletonKey: data.singletonKey.present
          ? data.singletonKey.value
          : this.singletonKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Inventory(')
          ..write('id: $id, ')
          ..write('singletonKey: $singletonKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, singletonKey, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Inventory &&
          other.id == this.id &&
          other.singletonKey == this.singletonKey &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InventoriesCompanion extends UpdateCompanion<Inventory> {
  final Value<String> id;
  final Value<int> singletonKey;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const InventoriesCompanion({
    this.id = const Value.absent(),
    this.singletonKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoriesCompanion.insert({
    required String id,
    this.singletonKey = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Inventory> custom({
    Expression<String>? id,
    Expression<int>? singletonKey,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (singletonKey != null) 'singleton_key': singletonKey,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoriesCompanion copyWith({
    Value<String>? id,
    Value<int>? singletonKey,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return InventoriesCompanion(
      id: id ?? this.id,
      singletonKey: singletonKey ?? this.singletonKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (singletonKey.present) {
      map['singleton_key'] = Variable<int>(singletonKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoriesCompanion(')
          ..write('id: $id, ')
          ..write('singletonKey: $singletonKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NodesTable extends Nodes with TableInfo<$NodesTable, Node> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryIdMeta = const VerificationMeta(
    'inventoryId',
  );
  @override
  late final GeneratedColumn<String> inventoryId = GeneratedColumn<String>(
    'inventory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _spaceMeta = const VerificationMeta('space');
  @override
  late final GeneratedColumn<String> space = GeneratedColumn<String>(
    'space',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('goods'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeTypeMeta = const VerificationMeta(
    'nodeType',
  );
  @override
  late final GeneratedColumn<String> nodeType = GeneratedColumn<String>(
    'node_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _conditionMeta = const VerificationMeta(
    'condition',
  );
  @override
  late final GeneratedColumn<String> condition = GeneratedColumn<String>(
    'condition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueModeMeta = const VerificationMeta(
    'valueMode',
  );
  @override
  late final GeneratedColumn<String> valueMode = GeneratedColumn<String>(
    'value_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('financial'),
  );
  static const VerificationMeta _financialValueCentsMeta =
      const VerificationMeta('financialValueCents');
  @override
  late final GeneratedColumn<int> financialValueCents = GeneratedColumn<int>(
    'financial_value_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sentimentalValueMeta = const VerificationMeta(
    'sentimentalValue',
  );
  @override
  late final GeneratedColumn<int> sentimentalValue = GeneratedColumn<int>(
    'sentimental_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stockUnitMeta = const VerificationMeta(
    'stockUnit',
  );
  @override
  late final GeneratedColumn<String> stockUnit = GeneratedColumn<String>(
    'stock_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stockReferenceMeta = const VerificationMeta(
    'stockReference',
  );
  @override
  late final GeneratedColumn<int> stockReference = GeneratedColumn<int>(
    'stock_reference',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _desiredQuantityMeta = const VerificationMeta(
    'desiredQuantity',
  );
  @override
  late final GeneratedColumn<int> desiredQuantity = GeneratedColumn<int>(
    'desired_quantity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetPriceCentsMeta = const VerificationMeta(
    'targetPriceCents',
  );
  @override
  late final GeneratedColumn<int> targetPriceCents = GeneratedColumn<int>(
    'target_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _siblingOrderMeta = const VerificationMeta(
    'siblingOrder',
  );
  @override
  late final GeneratedColumn<int> siblingOrder = GeneratedColumn<int>(
    'sibling_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _barcodeRefMeta = const VerificationMeta(
    'barcodeRef',
  );
  @override
  late final GeneratedColumn<String> barcodeRef = GeneratedColumn<String>(
    'barcode_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchaseDateMeta = const VerificationMeta(
    'purchaseDate',
  );
  @override
  late final GeneratedColumn<String> purchaseDate = GeneratedColumn<String>(
    'purchase_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchasePriceCentsMeta =
      const VerificationMeta('purchasePriceCents');
  @override
  late final GeneratedColumn<int> purchasePriceCents = GeneratedColumn<int>(
    'purchase_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchasePlaceMeta = const VerificationMeta(
    'purchasePlace',
  );
  @override
  late final GeneratedColumn<String> purchasePlace = GeneratedColumn<String>(
    'purchase_place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _objectiveMeta = const VerificationMeta(
    'objective',
  );
  @override
  late final GeneratedColumn<String> objective = GeneratedColumn<String>(
    'objective',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _photoRelPathMeta = const VerificationMeta(
    'photoRelPath',
  );
  @override
  late final GeneratedColumn<String> photoRelPath = GeneratedColumn<String>(
    'photo_rel_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _withdrawalReasonMeta = const VerificationMeta(
    'withdrawalReason',
  );
  @override
  late final GeneratedColumn<String> withdrawalReason = GeneratedColumn<String>(
    'withdrawal_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _withdrawnAtMeta = const VerificationMeta(
    'withdrawnAt',
  );
  @override
  late final GeneratedColumn<String> withdrawnAt = GeneratedColumn<String>(
    'withdrawn_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _awaitingSheetConsultationMeta =
      const VerificationMeta('awaitingSheetConsultation');
  @override
  late final GeneratedColumn<bool> awaitingSheetConsultation =
      GeneratedColumn<bool>(
        'awaiting_sheet_consultation',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("awaiting_sheet_consultation" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _hostNodeIdMeta = const VerificationMeta(
    'hostNodeId',
  );
  @override
  late final GeneratedColumn<String> hostNodeId = GeneratedColumn<String>(
    'host_node_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryId,
    parentId,
    space,
    name,
    nodeType,
    quantity,
    condition,
    valueMode,
    financialValueCents,
    sentimentalValue,
    stockUnit,
    stockReference,
    desiredQuantity,
    targetPriceCents,
    siblingOrder,
    barcodeRef,
    purchaseDate,
    purchasePriceCents,
    purchasePlace,
    objective,
    photoRelPath,
    iconKey,
    status,
    withdrawalReason,
    withdrawnAt,
    createdAt,
    updatedAt,
    awaitingSheetConsultation,
    hostNodeId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Node> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('inventory_id')) {
      context.handle(
        _inventoryIdMeta,
        inventoryId.isAcceptableOrUnknown(
          data['inventory_id']!,
          _inventoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryIdMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('space')) {
      context.handle(
        _spaceMeta,
        space.isAcceptableOrUnknown(data['space']!, _spaceMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('node_type')) {
      context.handle(
        _nodeTypeMeta,
        nodeType.isAcceptableOrUnknown(data['node_type']!, _nodeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeTypeMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('condition')) {
      context.handle(
        _conditionMeta,
        condition.isAcceptableOrUnknown(data['condition']!, _conditionMeta),
      );
    }
    if (data.containsKey('value_mode')) {
      context.handle(
        _valueModeMeta,
        valueMode.isAcceptableOrUnknown(data['value_mode']!, _valueModeMeta),
      );
    }
    if (data.containsKey('financial_value_cents')) {
      context.handle(
        _financialValueCentsMeta,
        financialValueCents.isAcceptableOrUnknown(
          data['financial_value_cents']!,
          _financialValueCentsMeta,
        ),
      );
    }
    if (data.containsKey('sentimental_value')) {
      context.handle(
        _sentimentalValueMeta,
        sentimentalValue.isAcceptableOrUnknown(
          data['sentimental_value']!,
          _sentimentalValueMeta,
        ),
      );
    }
    if (data.containsKey('stock_unit')) {
      context.handle(
        _stockUnitMeta,
        stockUnit.isAcceptableOrUnknown(data['stock_unit']!, _stockUnitMeta),
      );
    }
    if (data.containsKey('stock_reference')) {
      context.handle(
        _stockReferenceMeta,
        stockReference.isAcceptableOrUnknown(
          data['stock_reference']!,
          _stockReferenceMeta,
        ),
      );
    }
    if (data.containsKey('desired_quantity')) {
      context.handle(
        _desiredQuantityMeta,
        desiredQuantity.isAcceptableOrUnknown(
          data['desired_quantity']!,
          _desiredQuantityMeta,
        ),
      );
    }
    if (data.containsKey('target_price_cents')) {
      context.handle(
        _targetPriceCentsMeta,
        targetPriceCents.isAcceptableOrUnknown(
          data['target_price_cents']!,
          _targetPriceCentsMeta,
        ),
      );
    }
    if (data.containsKey('sibling_order')) {
      context.handle(
        _siblingOrderMeta,
        siblingOrder.isAcceptableOrUnknown(
          data['sibling_order']!,
          _siblingOrderMeta,
        ),
      );
    }
    if (data.containsKey('barcode_ref')) {
      context.handle(
        _barcodeRefMeta,
        barcodeRef.isAcceptableOrUnknown(data['barcode_ref']!, _barcodeRefMeta),
      );
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
        _purchaseDateMeta,
        purchaseDate.isAcceptableOrUnknown(
          data['purchase_date']!,
          _purchaseDateMeta,
        ),
      );
    }
    if (data.containsKey('purchase_price_cents')) {
      context.handle(
        _purchasePriceCentsMeta,
        purchasePriceCents.isAcceptableOrUnknown(
          data['purchase_price_cents']!,
          _purchasePriceCentsMeta,
        ),
      );
    }
    if (data.containsKey('purchase_place')) {
      context.handle(
        _purchasePlaceMeta,
        purchasePlace.isAcceptableOrUnknown(
          data['purchase_place']!,
          _purchasePlaceMeta,
        ),
      );
    }
    if (data.containsKey('objective')) {
      context.handle(
        _objectiveMeta,
        objective.isAcceptableOrUnknown(data['objective']!, _objectiveMeta),
      );
    }
    if (data.containsKey('photo_rel_path')) {
      context.handle(
        _photoRelPathMeta,
        photoRelPath.isAcceptableOrUnknown(
          data['photo_rel_path']!,
          _photoRelPathMeta,
        ),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('withdrawal_reason')) {
      context.handle(
        _withdrawalReasonMeta,
        withdrawalReason.isAcceptableOrUnknown(
          data['withdrawal_reason']!,
          _withdrawalReasonMeta,
        ),
      );
    }
    if (data.containsKey('withdrawn_at')) {
      context.handle(
        _withdrawnAtMeta,
        withdrawnAt.isAcceptableOrUnknown(
          data['withdrawn_at']!,
          _withdrawnAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('awaiting_sheet_consultation')) {
      context.handle(
        _awaitingSheetConsultationMeta,
        awaitingSheetConsultation.isAcceptableOrUnknown(
          data['awaiting_sheet_consultation']!,
          _awaitingSheetConsultationMeta,
        ),
      );
    }
    if (data.containsKey('host_node_id')) {
      context.handle(
        _hostNodeIdMeta,
        hostNodeId.isAcceptableOrUnknown(
          data['host_node_id']!,
          _hostNodeIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {inventoryId, id},
  ];
  @override
  Node map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Node(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      inventoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      space: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nodeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_type'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      ),
      condition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}condition'],
      ),
      valueMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_mode'],
      ),
      financialValueCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}financial_value_cents'],
      ),
      sentimentalValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sentimental_value'],
      ),
      stockUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stock_unit'],
      ),
      stockReference: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock_reference'],
      ),
      desiredQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}desired_quantity'],
      ),
      targetPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_price_cents'],
      ),
      siblingOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sibling_order'],
      )!,
      barcodeRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode_ref'],
      ),
      purchaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_date'],
      ),
      purchasePriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_price_cents'],
      ),
      purchasePlace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_place'],
      ),
      objective: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}objective'],
      )!,
      photoRelPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_rel_path'],
      ),
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      withdrawalReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}withdrawal_reason'],
      ),
      withdrawnAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}withdrawn_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      awaitingSheetConsultation: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}awaiting_sheet_consultation'],
      )!,
      hostNodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host_node_id'],
      ),
    );
  }

  @override
  $NodesTable createAlias(String alias) {
    return $NodesTable(attachedDatabase, alias);
  }
}

class Node extends DataClass implements Insertable<Node> {
  final String id;
  final String inventoryId;
  final String? parentId;

  /// Inventory space: goods (Biens), stock, or to_buy (À acheter).
  final String space;
  final String name;
  final String nodeType;

  /// Goods: piece count. Stock products: level storage 0/1/2/3/4 (V4-04-C2).
  final int? quantity;
  final String? condition;
  final String? valueMode;
  final int? financialValueCents;
  final int? sentimentalValue;

  /// Internal Stock sentinel / legacy unit label; null outside stock products.
  final String? stockUnit;

  /// Optional conceptual total for a Stock product (e.g. 10).
  final int? stockReference;

  /// To-buy: wished quantity; null outside to-buy needs.
  final int? desiredQuantity;

  /// To-buy: optional target unit price in CAD cents.
  final int? targetPriceCents;

  /// Manual display order among active siblings (same parent + space).
  final int siblingOrder;

  /// Optional barcode / reference (goods; preserved, UI saisie hors périmètre).
  final String? barcodeRef;

  /// Optional purchase date as `yyyy-MM-dd` (goods only).
  final String? purchaseDate;

  /// Optional amount paid in CAD cents (independent of valuation).
  final int? purchasePriceCents;

  /// Optional seller / place of purchase.
  final String? purchasePlace;

  /// Goods objective: none | sell | repair.
  final String objective;

  /// Relative path to the optional main photo WebP (`photos/….webp`).
  final String? photoRelPath;

  /// Manual icon catalog key; null = resolve automatically from the name.
  final String? iconKey;
  final String status;
  final String? withdrawalReason;
  final String? withdrawnAt;
  final String createdAt;
  final String updatedAt;

  /// V4-ACT-05 / §3.8: true until the first full sheet open for this node.
  /// Existing rows migrate to false (not arbitrarily "unconsulted").
  final bool awaitingSheetConsultation;

  /// V5 Analyse: good hosting an immaterial element (`analysis` item whose
  /// parent is the Analyse root). That the host is a good is checked by the
  /// engine and backup validation.
  final String? hostNodeId;
  const Node({
    required this.id,
    required this.inventoryId,
    this.parentId,
    required this.space,
    required this.name,
    required this.nodeType,
    this.quantity,
    this.condition,
    this.valueMode,
    this.financialValueCents,
    this.sentimentalValue,
    this.stockUnit,
    this.stockReference,
    this.desiredQuantity,
    this.targetPriceCents,
    required this.siblingOrder,
    this.barcodeRef,
    this.purchaseDate,
    this.purchasePriceCents,
    this.purchasePlace,
    required this.objective,
    this.photoRelPath,
    this.iconKey,
    required this.status,
    this.withdrawalReason,
    this.withdrawnAt,
    required this.createdAt,
    required this.updatedAt,
    required this.awaitingSheetConsultation,
    this.hostNodeId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['inventory_id'] = Variable<String>(inventoryId);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['space'] = Variable<String>(space);
    map['name'] = Variable<String>(name);
    map['node_type'] = Variable<String>(nodeType);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<int>(quantity);
    }
    if (!nullToAbsent || condition != null) {
      map['condition'] = Variable<String>(condition);
    }
    if (!nullToAbsent || valueMode != null) {
      map['value_mode'] = Variable<String>(valueMode);
    }
    if (!nullToAbsent || financialValueCents != null) {
      map['financial_value_cents'] = Variable<int>(financialValueCents);
    }
    if (!nullToAbsent || sentimentalValue != null) {
      map['sentimental_value'] = Variable<int>(sentimentalValue);
    }
    if (!nullToAbsent || stockUnit != null) {
      map['stock_unit'] = Variable<String>(stockUnit);
    }
    if (!nullToAbsent || stockReference != null) {
      map['stock_reference'] = Variable<int>(stockReference);
    }
    if (!nullToAbsent || desiredQuantity != null) {
      map['desired_quantity'] = Variable<int>(desiredQuantity);
    }
    if (!nullToAbsent || targetPriceCents != null) {
      map['target_price_cents'] = Variable<int>(targetPriceCents);
    }
    map['sibling_order'] = Variable<int>(siblingOrder);
    if (!nullToAbsent || barcodeRef != null) {
      map['barcode_ref'] = Variable<String>(barcodeRef);
    }
    if (!nullToAbsent || purchaseDate != null) {
      map['purchase_date'] = Variable<String>(purchaseDate);
    }
    if (!nullToAbsent || purchasePriceCents != null) {
      map['purchase_price_cents'] = Variable<int>(purchasePriceCents);
    }
    if (!nullToAbsent || purchasePlace != null) {
      map['purchase_place'] = Variable<String>(purchasePlace);
    }
    map['objective'] = Variable<String>(objective);
    if (!nullToAbsent || photoRelPath != null) {
      map['photo_rel_path'] = Variable<String>(photoRelPath);
    }
    if (!nullToAbsent || iconKey != null) {
      map['icon_key'] = Variable<String>(iconKey);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || withdrawalReason != null) {
      map['withdrawal_reason'] = Variable<String>(withdrawalReason);
    }
    if (!nullToAbsent || withdrawnAt != null) {
      map['withdrawn_at'] = Variable<String>(withdrawnAt);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['awaiting_sheet_consultation'] = Variable<bool>(
      awaitingSheetConsultation,
    );
    if (!nullToAbsent || hostNodeId != null) {
      map['host_node_id'] = Variable<String>(hostNodeId);
    }
    return map;
  }

  NodesCompanion toCompanion(bool nullToAbsent) {
    return NodesCompanion(
      id: Value(id),
      inventoryId: Value(inventoryId),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      space: Value(space),
      name: Value(name),
      nodeType: Value(nodeType),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      condition: condition == null && nullToAbsent
          ? const Value.absent()
          : Value(condition),
      valueMode: valueMode == null && nullToAbsent
          ? const Value.absent()
          : Value(valueMode),
      financialValueCents: financialValueCents == null && nullToAbsent
          ? const Value.absent()
          : Value(financialValueCents),
      sentimentalValue: sentimentalValue == null && nullToAbsent
          ? const Value.absent()
          : Value(sentimentalValue),
      stockUnit: stockUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(stockUnit),
      stockReference: stockReference == null && nullToAbsent
          ? const Value.absent()
          : Value(stockReference),
      desiredQuantity: desiredQuantity == null && nullToAbsent
          ? const Value.absent()
          : Value(desiredQuantity),
      targetPriceCents: targetPriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(targetPriceCents),
      siblingOrder: Value(siblingOrder),
      barcodeRef: barcodeRef == null && nullToAbsent
          ? const Value.absent()
          : Value(barcodeRef),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      purchasePriceCents: purchasePriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasePriceCents),
      purchasePlace: purchasePlace == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasePlace),
      objective: Value(objective),
      photoRelPath: photoRelPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoRelPath),
      iconKey: iconKey == null && nullToAbsent
          ? const Value.absent()
          : Value(iconKey),
      status: Value(status),
      withdrawalReason: withdrawalReason == null && nullToAbsent
          ? const Value.absent()
          : Value(withdrawalReason),
      withdrawnAt: withdrawnAt == null && nullToAbsent
          ? const Value.absent()
          : Value(withdrawnAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      awaitingSheetConsultation: Value(awaitingSheetConsultation),
      hostNodeId: hostNodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(hostNodeId),
    );
  }

  factory Node.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Node(
      id: serializer.fromJson<String>(json['id']),
      inventoryId: serializer.fromJson<String>(json['inventoryId']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      space: serializer.fromJson<String>(json['space']),
      name: serializer.fromJson<String>(json['name']),
      nodeType: serializer.fromJson<String>(json['nodeType']),
      quantity: serializer.fromJson<int?>(json['quantity']),
      condition: serializer.fromJson<String?>(json['condition']),
      valueMode: serializer.fromJson<String?>(json['valueMode']),
      financialValueCents: serializer.fromJson<int?>(
        json['financialValueCents'],
      ),
      sentimentalValue: serializer.fromJson<int?>(json['sentimentalValue']),
      stockUnit: serializer.fromJson<String?>(json['stockUnit']),
      stockReference: serializer.fromJson<int?>(json['stockReference']),
      desiredQuantity: serializer.fromJson<int?>(json['desiredQuantity']),
      targetPriceCents: serializer.fromJson<int?>(json['targetPriceCents']),
      siblingOrder: serializer.fromJson<int>(json['siblingOrder']),
      barcodeRef: serializer.fromJson<String?>(json['barcodeRef']),
      purchaseDate: serializer.fromJson<String?>(json['purchaseDate']),
      purchasePriceCents: serializer.fromJson<int?>(json['purchasePriceCents']),
      purchasePlace: serializer.fromJson<String?>(json['purchasePlace']),
      objective: serializer.fromJson<String>(json['objective']),
      photoRelPath: serializer.fromJson<String?>(json['photoRelPath']),
      iconKey: serializer.fromJson<String?>(json['iconKey']),
      status: serializer.fromJson<String>(json['status']),
      withdrawalReason: serializer.fromJson<String?>(json['withdrawalReason']),
      withdrawnAt: serializer.fromJson<String?>(json['withdrawnAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      awaitingSheetConsultation: serializer.fromJson<bool>(
        json['awaitingSheetConsultation'],
      ),
      hostNodeId: serializer.fromJson<String?>(json['hostNodeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'inventoryId': serializer.toJson<String>(inventoryId),
      'parentId': serializer.toJson<String?>(parentId),
      'space': serializer.toJson<String>(space),
      'name': serializer.toJson<String>(name),
      'nodeType': serializer.toJson<String>(nodeType),
      'quantity': serializer.toJson<int?>(quantity),
      'condition': serializer.toJson<String?>(condition),
      'valueMode': serializer.toJson<String?>(valueMode),
      'financialValueCents': serializer.toJson<int?>(financialValueCents),
      'sentimentalValue': serializer.toJson<int?>(sentimentalValue),
      'stockUnit': serializer.toJson<String?>(stockUnit),
      'stockReference': serializer.toJson<int?>(stockReference),
      'desiredQuantity': serializer.toJson<int?>(desiredQuantity),
      'targetPriceCents': serializer.toJson<int?>(targetPriceCents),
      'siblingOrder': serializer.toJson<int>(siblingOrder),
      'barcodeRef': serializer.toJson<String?>(barcodeRef),
      'purchaseDate': serializer.toJson<String?>(purchaseDate),
      'purchasePriceCents': serializer.toJson<int?>(purchasePriceCents),
      'purchasePlace': serializer.toJson<String?>(purchasePlace),
      'objective': serializer.toJson<String>(objective),
      'photoRelPath': serializer.toJson<String?>(photoRelPath),
      'iconKey': serializer.toJson<String?>(iconKey),
      'status': serializer.toJson<String>(status),
      'withdrawalReason': serializer.toJson<String?>(withdrawalReason),
      'withdrawnAt': serializer.toJson<String?>(withdrawnAt),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'awaitingSheetConsultation': serializer.toJson<bool>(
        awaitingSheetConsultation,
      ),
      'hostNodeId': serializer.toJson<String?>(hostNodeId),
    };
  }

  Node copyWith({
    String? id,
    String? inventoryId,
    Value<String?> parentId = const Value.absent(),
    String? space,
    String? name,
    String? nodeType,
    Value<int?> quantity = const Value.absent(),
    Value<String?> condition = const Value.absent(),
    Value<String?> valueMode = const Value.absent(),
    Value<int?> financialValueCents = const Value.absent(),
    Value<int?> sentimentalValue = const Value.absent(),
    Value<String?> stockUnit = const Value.absent(),
    Value<int?> stockReference = const Value.absent(),
    Value<int?> desiredQuantity = const Value.absent(),
    Value<int?> targetPriceCents = const Value.absent(),
    int? siblingOrder,
    Value<String?> barcodeRef = const Value.absent(),
    Value<String?> purchaseDate = const Value.absent(),
    Value<int?> purchasePriceCents = const Value.absent(),
    Value<String?> purchasePlace = const Value.absent(),
    String? objective,
    Value<String?> photoRelPath = const Value.absent(),
    Value<String?> iconKey = const Value.absent(),
    String? status,
    Value<String?> withdrawalReason = const Value.absent(),
    Value<String?> withdrawnAt = const Value.absent(),
    String? createdAt,
    String? updatedAt,
    bool? awaitingSheetConsultation,
    Value<String?> hostNodeId = const Value.absent(),
  }) => Node(
    id: id ?? this.id,
    inventoryId: inventoryId ?? this.inventoryId,
    parentId: parentId.present ? parentId.value : this.parentId,
    space: space ?? this.space,
    name: name ?? this.name,
    nodeType: nodeType ?? this.nodeType,
    quantity: quantity.present ? quantity.value : this.quantity,
    condition: condition.present ? condition.value : this.condition,
    valueMode: valueMode.present ? valueMode.value : this.valueMode,
    financialValueCents: financialValueCents.present
        ? financialValueCents.value
        : this.financialValueCents,
    sentimentalValue: sentimentalValue.present
        ? sentimentalValue.value
        : this.sentimentalValue,
    stockUnit: stockUnit.present ? stockUnit.value : this.stockUnit,
    stockReference: stockReference.present
        ? stockReference.value
        : this.stockReference,
    desiredQuantity: desiredQuantity.present
        ? desiredQuantity.value
        : this.desiredQuantity,
    targetPriceCents: targetPriceCents.present
        ? targetPriceCents.value
        : this.targetPriceCents,
    siblingOrder: siblingOrder ?? this.siblingOrder,
    barcodeRef: barcodeRef.present ? barcodeRef.value : this.barcodeRef,
    purchaseDate: purchaseDate.present ? purchaseDate.value : this.purchaseDate,
    purchasePriceCents: purchasePriceCents.present
        ? purchasePriceCents.value
        : this.purchasePriceCents,
    purchasePlace: purchasePlace.present
        ? purchasePlace.value
        : this.purchasePlace,
    objective: objective ?? this.objective,
    photoRelPath: photoRelPath.present ? photoRelPath.value : this.photoRelPath,
    iconKey: iconKey.present ? iconKey.value : this.iconKey,
    status: status ?? this.status,
    withdrawalReason: withdrawalReason.present
        ? withdrawalReason.value
        : this.withdrawalReason,
    withdrawnAt: withdrawnAt.present ? withdrawnAt.value : this.withdrawnAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    awaitingSheetConsultation:
        awaitingSheetConsultation ?? this.awaitingSheetConsultation,
    hostNodeId: hostNodeId.present ? hostNodeId.value : this.hostNodeId,
  );
  Node copyWithCompanion(NodesCompanion data) {
    return Node(
      id: data.id.present ? data.id.value : this.id,
      inventoryId: data.inventoryId.present
          ? data.inventoryId.value
          : this.inventoryId,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      space: data.space.present ? data.space.value : this.space,
      name: data.name.present ? data.name.value : this.name,
      nodeType: data.nodeType.present ? data.nodeType.value : this.nodeType,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      condition: data.condition.present ? data.condition.value : this.condition,
      valueMode: data.valueMode.present ? data.valueMode.value : this.valueMode,
      financialValueCents: data.financialValueCents.present
          ? data.financialValueCents.value
          : this.financialValueCents,
      sentimentalValue: data.sentimentalValue.present
          ? data.sentimentalValue.value
          : this.sentimentalValue,
      stockUnit: data.stockUnit.present ? data.stockUnit.value : this.stockUnit,
      stockReference: data.stockReference.present
          ? data.stockReference.value
          : this.stockReference,
      desiredQuantity: data.desiredQuantity.present
          ? data.desiredQuantity.value
          : this.desiredQuantity,
      targetPriceCents: data.targetPriceCents.present
          ? data.targetPriceCents.value
          : this.targetPriceCents,
      siblingOrder: data.siblingOrder.present
          ? data.siblingOrder.value
          : this.siblingOrder,
      barcodeRef: data.barcodeRef.present
          ? data.barcodeRef.value
          : this.barcodeRef,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      purchasePriceCents: data.purchasePriceCents.present
          ? data.purchasePriceCents.value
          : this.purchasePriceCents,
      purchasePlace: data.purchasePlace.present
          ? data.purchasePlace.value
          : this.purchasePlace,
      objective: data.objective.present ? data.objective.value : this.objective,
      photoRelPath: data.photoRelPath.present
          ? data.photoRelPath.value
          : this.photoRelPath,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      status: data.status.present ? data.status.value : this.status,
      withdrawalReason: data.withdrawalReason.present
          ? data.withdrawalReason.value
          : this.withdrawalReason,
      withdrawnAt: data.withdrawnAt.present
          ? data.withdrawnAt.value
          : this.withdrawnAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      awaitingSheetConsultation: data.awaitingSheetConsultation.present
          ? data.awaitingSheetConsultation.value
          : this.awaitingSheetConsultation,
      hostNodeId: data.hostNodeId.present
          ? data.hostNodeId.value
          : this.hostNodeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Node(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('parentId: $parentId, ')
          ..write('space: $space, ')
          ..write('name: $name, ')
          ..write('nodeType: $nodeType, ')
          ..write('quantity: $quantity, ')
          ..write('condition: $condition, ')
          ..write('valueMode: $valueMode, ')
          ..write('financialValueCents: $financialValueCents, ')
          ..write('sentimentalValue: $sentimentalValue, ')
          ..write('stockUnit: $stockUnit, ')
          ..write('stockReference: $stockReference, ')
          ..write('desiredQuantity: $desiredQuantity, ')
          ..write('targetPriceCents: $targetPriceCents, ')
          ..write('siblingOrder: $siblingOrder, ')
          ..write('barcodeRef: $barcodeRef, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchasePriceCents: $purchasePriceCents, ')
          ..write('purchasePlace: $purchasePlace, ')
          ..write('objective: $objective, ')
          ..write('photoRelPath: $photoRelPath, ')
          ..write('iconKey: $iconKey, ')
          ..write('status: $status, ')
          ..write('withdrawalReason: $withdrawalReason, ')
          ..write('withdrawnAt: $withdrawnAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('awaitingSheetConsultation: $awaitingSheetConsultation, ')
          ..write('hostNodeId: $hostNodeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    inventoryId,
    parentId,
    space,
    name,
    nodeType,
    quantity,
    condition,
    valueMode,
    financialValueCents,
    sentimentalValue,
    stockUnit,
    stockReference,
    desiredQuantity,
    targetPriceCents,
    siblingOrder,
    barcodeRef,
    purchaseDate,
    purchasePriceCents,
    purchasePlace,
    objective,
    photoRelPath,
    iconKey,
    status,
    withdrawalReason,
    withdrawnAt,
    createdAt,
    updatedAt,
    awaitingSheetConsultation,
    hostNodeId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Node &&
          other.id == this.id &&
          other.inventoryId == this.inventoryId &&
          other.parentId == this.parentId &&
          other.space == this.space &&
          other.name == this.name &&
          other.nodeType == this.nodeType &&
          other.quantity == this.quantity &&
          other.condition == this.condition &&
          other.valueMode == this.valueMode &&
          other.financialValueCents == this.financialValueCents &&
          other.sentimentalValue == this.sentimentalValue &&
          other.stockUnit == this.stockUnit &&
          other.stockReference == this.stockReference &&
          other.desiredQuantity == this.desiredQuantity &&
          other.targetPriceCents == this.targetPriceCents &&
          other.siblingOrder == this.siblingOrder &&
          other.barcodeRef == this.barcodeRef &&
          other.purchaseDate == this.purchaseDate &&
          other.purchasePriceCents == this.purchasePriceCents &&
          other.purchasePlace == this.purchasePlace &&
          other.objective == this.objective &&
          other.photoRelPath == this.photoRelPath &&
          other.iconKey == this.iconKey &&
          other.status == this.status &&
          other.withdrawalReason == this.withdrawalReason &&
          other.withdrawnAt == this.withdrawnAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.awaitingSheetConsultation == this.awaitingSheetConsultation &&
          other.hostNodeId == this.hostNodeId);
}

class NodesCompanion extends UpdateCompanion<Node> {
  final Value<String> id;
  final Value<String> inventoryId;
  final Value<String?> parentId;
  final Value<String> space;
  final Value<String> name;
  final Value<String> nodeType;
  final Value<int?> quantity;
  final Value<String?> condition;
  final Value<String?> valueMode;
  final Value<int?> financialValueCents;
  final Value<int?> sentimentalValue;
  final Value<String?> stockUnit;
  final Value<int?> stockReference;
  final Value<int?> desiredQuantity;
  final Value<int?> targetPriceCents;
  final Value<int> siblingOrder;
  final Value<String?> barcodeRef;
  final Value<String?> purchaseDate;
  final Value<int?> purchasePriceCents;
  final Value<String?> purchasePlace;
  final Value<String> objective;
  final Value<String?> photoRelPath;
  final Value<String?> iconKey;
  final Value<String> status;
  final Value<String?> withdrawalReason;
  final Value<String?> withdrawnAt;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<bool> awaitingSheetConsultation;
  final Value<String?> hostNodeId;
  final Value<int> rowid;
  const NodesCompanion({
    this.id = const Value.absent(),
    this.inventoryId = const Value.absent(),
    this.parentId = const Value.absent(),
    this.space = const Value.absent(),
    this.name = const Value.absent(),
    this.nodeType = const Value.absent(),
    this.quantity = const Value.absent(),
    this.condition = const Value.absent(),
    this.valueMode = const Value.absent(),
    this.financialValueCents = const Value.absent(),
    this.sentimentalValue = const Value.absent(),
    this.stockUnit = const Value.absent(),
    this.stockReference = const Value.absent(),
    this.desiredQuantity = const Value.absent(),
    this.targetPriceCents = const Value.absent(),
    this.siblingOrder = const Value.absent(),
    this.barcodeRef = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchasePriceCents = const Value.absent(),
    this.purchasePlace = const Value.absent(),
    this.objective = const Value.absent(),
    this.photoRelPath = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.status = const Value.absent(),
    this.withdrawalReason = const Value.absent(),
    this.withdrawnAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.awaitingSheetConsultation = const Value.absent(),
    this.hostNodeId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NodesCompanion.insert({
    required String id,
    required String inventoryId,
    this.parentId = const Value.absent(),
    this.space = const Value.absent(),
    required String name,
    required String nodeType,
    this.quantity = const Value.absent(),
    this.condition = const Value.absent(),
    this.valueMode = const Value.absent(),
    this.financialValueCents = const Value.absent(),
    this.sentimentalValue = const Value.absent(),
    this.stockUnit = const Value.absent(),
    this.stockReference = const Value.absent(),
    this.desiredQuantity = const Value.absent(),
    this.targetPriceCents = const Value.absent(),
    this.siblingOrder = const Value.absent(),
    this.barcodeRef = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchasePriceCents = const Value.absent(),
    this.purchasePlace = const Value.absent(),
    this.objective = const Value.absent(),
    this.photoRelPath = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.status = const Value.absent(),
    this.withdrawalReason = const Value.absent(),
    this.withdrawnAt = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.awaitingSheetConsultation = const Value.absent(),
    this.hostNodeId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       inventoryId = Value(inventoryId),
       name = Value(name),
       nodeType = Value(nodeType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Node> custom({
    Expression<String>? id,
    Expression<String>? inventoryId,
    Expression<String>? parentId,
    Expression<String>? space,
    Expression<String>? name,
    Expression<String>? nodeType,
    Expression<int>? quantity,
    Expression<String>? condition,
    Expression<String>? valueMode,
    Expression<int>? financialValueCents,
    Expression<int>? sentimentalValue,
    Expression<String>? stockUnit,
    Expression<int>? stockReference,
    Expression<int>? desiredQuantity,
    Expression<int>? targetPriceCents,
    Expression<int>? siblingOrder,
    Expression<String>? barcodeRef,
    Expression<String>? purchaseDate,
    Expression<int>? purchasePriceCents,
    Expression<String>? purchasePlace,
    Expression<String>? objective,
    Expression<String>? photoRelPath,
    Expression<String>? iconKey,
    Expression<String>? status,
    Expression<String>? withdrawalReason,
    Expression<String>? withdrawnAt,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<bool>? awaitingSheetConsultation,
    Expression<String>? hostNodeId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryId != null) 'inventory_id': inventoryId,
      if (parentId != null) 'parent_id': parentId,
      if (space != null) 'space': space,
      if (name != null) 'name': name,
      if (nodeType != null) 'node_type': nodeType,
      if (quantity != null) 'quantity': quantity,
      if (condition != null) 'condition': condition,
      if (valueMode != null) 'value_mode': valueMode,
      if (financialValueCents != null)
        'financial_value_cents': financialValueCents,
      if (sentimentalValue != null) 'sentimental_value': sentimentalValue,
      if (stockUnit != null) 'stock_unit': stockUnit,
      if (stockReference != null) 'stock_reference': stockReference,
      if (desiredQuantity != null) 'desired_quantity': desiredQuantity,
      if (targetPriceCents != null) 'target_price_cents': targetPriceCents,
      if (siblingOrder != null) 'sibling_order': siblingOrder,
      if (barcodeRef != null) 'barcode_ref': barcodeRef,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (purchasePriceCents != null)
        'purchase_price_cents': purchasePriceCents,
      if (purchasePlace != null) 'purchase_place': purchasePlace,
      if (objective != null) 'objective': objective,
      if (photoRelPath != null) 'photo_rel_path': photoRelPath,
      if (iconKey != null) 'icon_key': iconKey,
      if (status != null) 'status': status,
      if (withdrawalReason != null) 'withdrawal_reason': withdrawalReason,
      if (withdrawnAt != null) 'withdrawn_at': withdrawnAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (awaitingSheetConsultation != null)
        'awaiting_sheet_consultation': awaitingSheetConsultation,
      if (hostNodeId != null) 'host_node_id': hostNodeId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NodesCompanion copyWith({
    Value<String>? id,
    Value<String>? inventoryId,
    Value<String?>? parentId,
    Value<String>? space,
    Value<String>? name,
    Value<String>? nodeType,
    Value<int?>? quantity,
    Value<String?>? condition,
    Value<String?>? valueMode,
    Value<int?>? financialValueCents,
    Value<int?>? sentimentalValue,
    Value<String?>? stockUnit,
    Value<int?>? stockReference,
    Value<int?>? desiredQuantity,
    Value<int?>? targetPriceCents,
    Value<int>? siblingOrder,
    Value<String?>? barcodeRef,
    Value<String?>? purchaseDate,
    Value<int?>? purchasePriceCents,
    Value<String?>? purchasePlace,
    Value<String>? objective,
    Value<String?>? photoRelPath,
    Value<String?>? iconKey,
    Value<String>? status,
    Value<String?>? withdrawalReason,
    Value<String?>? withdrawnAt,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<bool>? awaitingSheetConsultation,
    Value<String?>? hostNodeId,
    Value<int>? rowid,
  }) {
    return NodesCompanion(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      parentId: parentId ?? this.parentId,
      space: space ?? this.space,
      name: name ?? this.name,
      nodeType: nodeType ?? this.nodeType,
      quantity: quantity ?? this.quantity,
      condition: condition ?? this.condition,
      valueMode: valueMode ?? this.valueMode,
      financialValueCents: financialValueCents ?? this.financialValueCents,
      sentimentalValue: sentimentalValue ?? this.sentimentalValue,
      stockUnit: stockUnit ?? this.stockUnit,
      stockReference: stockReference ?? this.stockReference,
      desiredQuantity: desiredQuantity ?? this.desiredQuantity,
      targetPriceCents: targetPriceCents ?? this.targetPriceCents,
      siblingOrder: siblingOrder ?? this.siblingOrder,
      barcodeRef: barcodeRef ?? this.barcodeRef,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePriceCents: purchasePriceCents ?? this.purchasePriceCents,
      purchasePlace: purchasePlace ?? this.purchasePlace,
      objective: objective ?? this.objective,
      photoRelPath: photoRelPath ?? this.photoRelPath,
      iconKey: iconKey ?? this.iconKey,
      status: status ?? this.status,
      withdrawalReason: withdrawalReason ?? this.withdrawalReason,
      withdrawnAt: withdrawnAt ?? this.withdrawnAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      awaitingSheetConsultation:
          awaitingSheetConsultation ?? this.awaitingSheetConsultation,
      hostNodeId: hostNodeId ?? this.hostNodeId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (inventoryId.present) {
      map['inventory_id'] = Variable<String>(inventoryId.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (space.present) {
      map['space'] = Variable<String>(space.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nodeType.present) {
      map['node_type'] = Variable<String>(nodeType.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (condition.present) {
      map['condition'] = Variable<String>(condition.value);
    }
    if (valueMode.present) {
      map['value_mode'] = Variable<String>(valueMode.value);
    }
    if (financialValueCents.present) {
      map['financial_value_cents'] = Variable<int>(financialValueCents.value);
    }
    if (sentimentalValue.present) {
      map['sentimental_value'] = Variable<int>(sentimentalValue.value);
    }
    if (stockUnit.present) {
      map['stock_unit'] = Variable<String>(stockUnit.value);
    }
    if (stockReference.present) {
      map['stock_reference'] = Variable<int>(stockReference.value);
    }
    if (desiredQuantity.present) {
      map['desired_quantity'] = Variable<int>(desiredQuantity.value);
    }
    if (targetPriceCents.present) {
      map['target_price_cents'] = Variable<int>(targetPriceCents.value);
    }
    if (siblingOrder.present) {
      map['sibling_order'] = Variable<int>(siblingOrder.value);
    }
    if (barcodeRef.present) {
      map['barcode_ref'] = Variable<String>(barcodeRef.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<String>(purchaseDate.value);
    }
    if (purchasePriceCents.present) {
      map['purchase_price_cents'] = Variable<int>(purchasePriceCents.value);
    }
    if (purchasePlace.present) {
      map['purchase_place'] = Variable<String>(purchasePlace.value);
    }
    if (objective.present) {
      map['objective'] = Variable<String>(objective.value);
    }
    if (photoRelPath.present) {
      map['photo_rel_path'] = Variable<String>(photoRelPath.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (withdrawalReason.present) {
      map['withdrawal_reason'] = Variable<String>(withdrawalReason.value);
    }
    if (withdrawnAt.present) {
      map['withdrawn_at'] = Variable<String>(withdrawnAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (awaitingSheetConsultation.present) {
      map['awaiting_sheet_consultation'] = Variable<bool>(
        awaitingSheetConsultation.value,
      );
    }
    if (hostNodeId.present) {
      map['host_node_id'] = Variable<String>(hostNodeId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NodesCompanion(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('parentId: $parentId, ')
          ..write('space: $space, ')
          ..write('name: $name, ')
          ..write('nodeType: $nodeType, ')
          ..write('quantity: $quantity, ')
          ..write('condition: $condition, ')
          ..write('valueMode: $valueMode, ')
          ..write('financialValueCents: $financialValueCents, ')
          ..write('sentimentalValue: $sentimentalValue, ')
          ..write('stockUnit: $stockUnit, ')
          ..write('stockReference: $stockReference, ')
          ..write('desiredQuantity: $desiredQuantity, ')
          ..write('targetPriceCents: $targetPriceCents, ')
          ..write('siblingOrder: $siblingOrder, ')
          ..write('barcodeRef: $barcodeRef, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchasePriceCents: $purchasePriceCents, ')
          ..write('purchasePlace: $purchasePlace, ')
          ..write('objective: $objective, ')
          ..write('photoRelPath: $photoRelPath, ')
          ..write('iconKey: $iconKey, ')
          ..write('status: $status, ')
          ..write('withdrawalReason: $withdrawalReason, ')
          ..write('withdrawnAt: $withdrawnAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('awaitingSheetConsultation: $awaitingSheetConsultation, ')
          ..write('hostNodeId: $hostNodeId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryActionsTable extends InventoryActions
    with TableInfo<$InventoryActionsTable, InventoryActionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryActionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryIdMeta = const VerificationMeta(
    'inventoryId',
  );
  @override
  late final GeneratedColumn<String> inventoryId = GeneratedColumn<String>(
    'inventory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _targetNodeIdMeta = const VerificationMeta(
    'targetNodeId',
  );
  @override
  late final GeneratedColumn<String> targetNodeId = GeneratedColumn<String>(
    'target_node_id',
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
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _awaitingSheetConsultationMeta =
      const VerificationMeta('awaitingSheetConsultation');
  @override
  late final GeneratedColumn<bool> awaitingSheetConsultation =
      GeneratedColumn<bool>(
        'awaiting_sheet_consultation',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("awaiting_sheet_consultation" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryId,
    targetNodeId,
    title,
    origin,
    notes,
    createdAt,
    updatedAt,
    awaitingSheetConsultation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'actions';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryActionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('inventory_id')) {
      context.handle(
        _inventoryIdMeta,
        inventoryId.isAcceptableOrUnknown(
          data['inventory_id']!,
          _inventoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryIdMeta);
    }
    if (data.containsKey('target_node_id')) {
      context.handle(
        _targetNodeIdMeta,
        targetNodeId.isAcceptableOrUnknown(
          data['target_node_id']!,
          _targetNodeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetNodeIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('awaiting_sheet_consultation')) {
      context.handle(
        _awaitingSheetConsultationMeta,
        awaitingSheetConsultation.isAcceptableOrUnknown(
          data['awaiting_sheet_consultation']!,
          _awaitingSheetConsultationMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InventoryActionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryActionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      inventoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_id'],
      )!,
      targetNodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_node_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      awaitingSheetConsultation: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}awaiting_sheet_consultation'],
      )!,
    );
  }

  @override
  $InventoryActionsTable createAlias(String alias) {
    return $InventoryActionsTable(attachedDatabase, alias);
  }
}

class InventoryActionRow extends DataClass
    implements Insertable<InventoryActionRow> {
  final String id;
  final String inventoryId;
  final String targetNodeId;
  final String title;

  /// manual | objective_sell | objective_donate | objective_repair
  final String origin;

  /// Optional free-text précisions (V4-05-C4).
  final String? notes;
  final String createdAt;
  final String updatedAt;

  /// V4-ACT-05 / §3.8: true until the first full Action sheet open.
  final bool awaitingSheetConsultation;
  const InventoryActionRow({
    required this.id,
    required this.inventoryId,
    required this.targetNodeId,
    required this.title,
    required this.origin,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.awaitingSheetConsultation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['inventory_id'] = Variable<String>(inventoryId);
    map['target_node_id'] = Variable<String>(targetNodeId);
    map['title'] = Variable<String>(title);
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['awaiting_sheet_consultation'] = Variable<bool>(
      awaitingSheetConsultation,
    );
    return map;
  }

  InventoryActionsCompanion toCompanion(bool nullToAbsent) {
    return InventoryActionsCompanion(
      id: Value(id),
      inventoryId: Value(inventoryId),
      targetNodeId: Value(targetNodeId),
      title: Value(title),
      origin: Value(origin),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      awaitingSheetConsultation: Value(awaitingSheetConsultation),
    );
  }

  factory InventoryActionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryActionRow(
      id: serializer.fromJson<String>(json['id']),
      inventoryId: serializer.fromJson<String>(json['inventoryId']),
      targetNodeId: serializer.fromJson<String>(json['targetNodeId']),
      title: serializer.fromJson<String>(json['title']),
      origin: serializer.fromJson<String>(json['origin']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      awaitingSheetConsultation: serializer.fromJson<bool>(
        json['awaitingSheetConsultation'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'inventoryId': serializer.toJson<String>(inventoryId),
      'targetNodeId': serializer.toJson<String>(targetNodeId),
      'title': serializer.toJson<String>(title),
      'origin': serializer.toJson<String>(origin),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'awaitingSheetConsultation': serializer.toJson<bool>(
        awaitingSheetConsultation,
      ),
    };
  }

  InventoryActionRow copyWith({
    String? id,
    String? inventoryId,
    String? targetNodeId,
    String? title,
    String? origin,
    Value<String?> notes = const Value.absent(),
    String? createdAt,
    String? updatedAt,
    bool? awaitingSheetConsultation,
  }) => InventoryActionRow(
    id: id ?? this.id,
    inventoryId: inventoryId ?? this.inventoryId,
    targetNodeId: targetNodeId ?? this.targetNodeId,
    title: title ?? this.title,
    origin: origin ?? this.origin,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    awaitingSheetConsultation:
        awaitingSheetConsultation ?? this.awaitingSheetConsultation,
  );
  InventoryActionRow copyWithCompanion(InventoryActionsCompanion data) {
    return InventoryActionRow(
      id: data.id.present ? data.id.value : this.id,
      inventoryId: data.inventoryId.present
          ? data.inventoryId.value
          : this.inventoryId,
      targetNodeId: data.targetNodeId.present
          ? data.targetNodeId.value
          : this.targetNodeId,
      title: data.title.present ? data.title.value : this.title,
      origin: data.origin.present ? data.origin.value : this.origin,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      awaitingSheetConsultation: data.awaitingSheetConsultation.present
          ? data.awaitingSheetConsultation.value
          : this.awaitingSheetConsultation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryActionRow(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('targetNodeId: $targetNodeId, ')
          ..write('title: $title, ')
          ..write('origin: $origin, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('awaitingSheetConsultation: $awaitingSheetConsultation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    inventoryId,
    targetNodeId,
    title,
    origin,
    notes,
    createdAt,
    updatedAt,
    awaitingSheetConsultation,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryActionRow &&
          other.id == this.id &&
          other.inventoryId == this.inventoryId &&
          other.targetNodeId == this.targetNodeId &&
          other.title == this.title &&
          other.origin == this.origin &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.awaitingSheetConsultation == this.awaitingSheetConsultation);
}

class InventoryActionsCompanion extends UpdateCompanion<InventoryActionRow> {
  final Value<String> id;
  final Value<String> inventoryId;
  final Value<String> targetNodeId;
  final Value<String> title;
  final Value<String> origin;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<bool> awaitingSheetConsultation;
  final Value<int> rowid;
  const InventoryActionsCompanion({
    this.id = const Value.absent(),
    this.inventoryId = const Value.absent(),
    this.targetNodeId = const Value.absent(),
    this.title = const Value.absent(),
    this.origin = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.awaitingSheetConsultation = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryActionsCompanion.insert({
    required String id,
    required String inventoryId,
    required String targetNodeId,
    required String title,
    required String origin,
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.awaitingSheetConsultation = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       inventoryId = Value(inventoryId),
       targetNodeId = Value(targetNodeId),
       title = Value(title),
       origin = Value(origin),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<InventoryActionRow> custom({
    Expression<String>? id,
    Expression<String>? inventoryId,
    Expression<String>? targetNodeId,
    Expression<String>? title,
    Expression<String>? origin,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<bool>? awaitingSheetConsultation,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryId != null) 'inventory_id': inventoryId,
      if (targetNodeId != null) 'target_node_id': targetNodeId,
      if (title != null) 'title': title,
      if (origin != null) 'origin': origin,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (awaitingSheetConsultation != null)
        'awaiting_sheet_consultation': awaitingSheetConsultation,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryActionsCompanion copyWith({
    Value<String>? id,
    Value<String>? inventoryId,
    Value<String>? targetNodeId,
    Value<String>? title,
    Value<String>? origin,
    Value<String?>? notes,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<bool>? awaitingSheetConsultation,
    Value<int>? rowid,
  }) {
    return InventoryActionsCompanion(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      targetNodeId: targetNodeId ?? this.targetNodeId,
      title: title ?? this.title,
      origin: origin ?? this.origin,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      awaitingSheetConsultation:
          awaitingSheetConsultation ?? this.awaitingSheetConsultation,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (inventoryId.present) {
      map['inventory_id'] = Variable<String>(inventoryId.value);
    }
    if (targetNodeId.present) {
      map['target_node_id'] = Variable<String>(targetNodeId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (awaitingSheetConsultation.present) {
      map['awaiting_sheet_consultation'] = Variable<bool>(
        awaitingSheetConsultation.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryActionsCompanion(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('targetNodeId: $targetNodeId, ')
          ..write('title: $title, ')
          ..write('origin: $origin, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('awaitingSheetConsultation: $awaitingSheetConsultation, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryIdMeta = const VerificationMeta(
    'inventoryId',
  );
  @override
  late final GeneratedColumn<String> inventoryId = GeneratedColumn<String>(
    'inventory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
    'node_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actionIdMeta = const VerificationMeta(
    'actionId',
  );
  @override
  late final GeneratedColumn<String> actionId = GeneratedColumn<String>(
    'action_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _anchorAtMeta = const VerificationMeta(
    'anchorAt',
  );
  @override
  late final GeneratedColumn<String> anchorAt = GeneratedColumn<String>(
    'anchor_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snoozeUntilMeta = const VerificationMeta(
    'snoozeUntil',
  );
  @override
  late final GeneratedColumn<String> snoozeUntil = GeneratedColumn<String>(
    'snooze_until',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acknowledgedOccurrenceAtMeta =
      const VerificationMeta('acknowledgedOccurrenceAt');
  @override
  late final GeneratedColumn<String> acknowledgedOccurrenceAt =
      GeneratedColumn<String>(
        'acknowledged_occurrence_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _reminderHourMeta = const VerificationMeta(
    'reminderHour',
  );
  @override
  late final GeneratedColumn<int> reminderHour = GeneratedColumn<int>(
    'reminder_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8),
  );
  static const VerificationMeta _reminderMinuteMeta = const VerificationMeta(
    'reminderMinute',
  );
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
    'reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryId,
    nodeId,
    actionId,
    intervalDays,
    enabled,
    anchorAt,
    snoozeUntil,
    acknowledgedOccurrenceAt,
    reminderHour,
    reminderMinute,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('inventory_id')) {
      context.handle(
        _inventoryIdMeta,
        inventoryId.isAcceptableOrUnknown(
          data['inventory_id']!,
          _inventoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryIdMeta);
    }
    if (data.containsKey('node_id')) {
      context.handle(
        _nodeIdMeta,
        nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta),
      );
    }
    if (data.containsKey('action_id')) {
      context.handle(
        _actionIdMeta,
        actionId.isAcceptableOrUnknown(data['action_id']!, _actionIdMeta),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intervalDaysMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('anchor_at')) {
      context.handle(
        _anchorAtMeta,
        anchorAt.isAcceptableOrUnknown(data['anchor_at']!, _anchorAtMeta),
      );
    } else if (isInserting) {
      context.missing(_anchorAtMeta);
    }
    if (data.containsKey('snooze_until')) {
      context.handle(
        _snoozeUntilMeta,
        snoozeUntil.isAcceptableOrUnknown(
          data['snooze_until']!,
          _snoozeUntilMeta,
        ),
      );
    }
    if (data.containsKey('acknowledged_occurrence_at')) {
      context.handle(
        _acknowledgedOccurrenceAtMeta,
        acknowledgedOccurrenceAt.isAcceptableOrUnknown(
          data['acknowledged_occurrence_at']!,
          _acknowledgedOccurrenceAtMeta,
        ),
      );
    }
    if (data.containsKey('reminder_hour')) {
      context.handle(
        _reminderHourMeta,
        reminderHour.isAcceptableOrUnknown(
          data['reminder_hour']!,
          _reminderHourMeta,
        ),
      );
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
        _reminderMinuteMeta,
        reminderMinute.isAcceptableOrUnknown(
          data['reminder_minute']!,
          _reminderMinuteMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      inventoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_id'],
      )!,
      nodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_id'],
      ),
      actionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_id'],
      ),
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      anchorAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_at'],
      )!,
      snoozeUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snooze_until'],
      ),
      acknowledgedOccurrenceAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acknowledged_occurrence_at'],
      ),
      reminderHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_hour'],
      )!,
      reminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  final String id;
  final String inventoryId;
  final String? nodeId;
  final String? actionId;
  final int intervalDays;
  final bool enabled;
  final String anchorAt;
  final String? snoozeUntil;

  /// Occurrence due instant last acknowledged (V4-RAP-04-C2); null = never.
  final String? acknowledgedOccurrenceAt;
  final int reminderHour;
  final int reminderMinute;
  final String createdAt;
  final String updatedAt;
  const ReminderRow({
    required this.id,
    required this.inventoryId,
    this.nodeId,
    this.actionId,
    required this.intervalDays,
    required this.enabled,
    required this.anchorAt,
    this.snoozeUntil,
    this.acknowledgedOccurrenceAt,
    required this.reminderHour,
    required this.reminderMinute,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['inventory_id'] = Variable<String>(inventoryId);
    if (!nullToAbsent || nodeId != null) {
      map['node_id'] = Variable<String>(nodeId);
    }
    if (!nullToAbsent || actionId != null) {
      map['action_id'] = Variable<String>(actionId);
    }
    map['interval_days'] = Variable<int>(intervalDays);
    map['enabled'] = Variable<bool>(enabled);
    map['anchor_at'] = Variable<String>(anchorAt);
    if (!nullToAbsent || snoozeUntil != null) {
      map['snooze_until'] = Variable<String>(snoozeUntil);
    }
    if (!nullToAbsent || acknowledgedOccurrenceAt != null) {
      map['acknowledged_occurrence_at'] = Variable<String>(
        acknowledgedOccurrenceAt,
      );
    }
    map['reminder_hour'] = Variable<int>(reminderHour);
    map['reminder_minute'] = Variable<int>(reminderMinute);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      inventoryId: Value(inventoryId),
      nodeId: nodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(nodeId),
      actionId: actionId == null && nullToAbsent
          ? const Value.absent()
          : Value(actionId),
      intervalDays: Value(intervalDays),
      enabled: Value(enabled),
      anchorAt: Value(anchorAt),
      snoozeUntil: snoozeUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozeUntil),
      acknowledgedOccurrenceAt: acknowledgedOccurrenceAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acknowledgedOccurrenceAt),
      reminderHour: Value(reminderHour),
      reminderMinute: Value(reminderMinute),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      id: serializer.fromJson<String>(json['id']),
      inventoryId: serializer.fromJson<String>(json['inventoryId']),
      nodeId: serializer.fromJson<String?>(json['nodeId']),
      actionId: serializer.fromJson<String?>(json['actionId']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      anchorAt: serializer.fromJson<String>(json['anchorAt']),
      snoozeUntil: serializer.fromJson<String?>(json['snoozeUntil']),
      acknowledgedOccurrenceAt: serializer.fromJson<String?>(
        json['acknowledgedOccurrenceAt'],
      ),
      reminderHour: serializer.fromJson<int>(json['reminderHour']),
      reminderMinute: serializer.fromJson<int>(json['reminderMinute']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'inventoryId': serializer.toJson<String>(inventoryId),
      'nodeId': serializer.toJson<String?>(nodeId),
      'actionId': serializer.toJson<String?>(actionId),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'enabled': serializer.toJson<bool>(enabled),
      'anchorAt': serializer.toJson<String>(anchorAt),
      'snoozeUntil': serializer.toJson<String?>(snoozeUntil),
      'acknowledgedOccurrenceAt': serializer.toJson<String?>(
        acknowledgedOccurrenceAt,
      ),
      'reminderHour': serializer.toJson<int>(reminderHour),
      'reminderMinute': serializer.toJson<int>(reminderMinute),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  ReminderRow copyWith({
    String? id,
    String? inventoryId,
    Value<String?> nodeId = const Value.absent(),
    Value<String?> actionId = const Value.absent(),
    int? intervalDays,
    bool? enabled,
    String? anchorAt,
    Value<String?> snoozeUntil = const Value.absent(),
    Value<String?> acknowledgedOccurrenceAt = const Value.absent(),
    int? reminderHour,
    int? reminderMinute,
    String? createdAt,
    String? updatedAt,
  }) => ReminderRow(
    id: id ?? this.id,
    inventoryId: inventoryId ?? this.inventoryId,
    nodeId: nodeId.present ? nodeId.value : this.nodeId,
    actionId: actionId.present ? actionId.value : this.actionId,
    intervalDays: intervalDays ?? this.intervalDays,
    enabled: enabled ?? this.enabled,
    anchorAt: anchorAt ?? this.anchorAt,
    snoozeUntil: snoozeUntil.present ? snoozeUntil.value : this.snoozeUntil,
    acknowledgedOccurrenceAt: acknowledgedOccurrenceAt.present
        ? acknowledgedOccurrenceAt.value
        : this.acknowledgedOccurrenceAt,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReminderRow copyWithCompanion(RemindersCompanion data) {
    return ReminderRow(
      id: data.id.present ? data.id.value : this.id,
      inventoryId: data.inventoryId.present
          ? data.inventoryId.value
          : this.inventoryId,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      actionId: data.actionId.present ? data.actionId.value : this.actionId,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      anchorAt: data.anchorAt.present ? data.anchorAt.value : this.anchorAt,
      snoozeUntil: data.snoozeUntil.present
          ? data.snoozeUntil.value
          : this.snoozeUntil,
      acknowledgedOccurrenceAt: data.acknowledgedOccurrenceAt.present
          ? data.acknowledgedOccurrenceAt.value
          : this.acknowledgedOccurrenceAt,
      reminderHour: data.reminderHour.present
          ? data.reminderHour.value
          : this.reminderHour,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('nodeId: $nodeId, ')
          ..write('actionId: $actionId, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('enabled: $enabled, ')
          ..write('anchorAt: $anchorAt, ')
          ..write('snoozeUntil: $snoozeUntil, ')
          ..write('acknowledgedOccurrenceAt: $acknowledgedOccurrenceAt, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    inventoryId,
    nodeId,
    actionId,
    intervalDays,
    enabled,
    anchorAt,
    snoozeUntil,
    acknowledgedOccurrenceAt,
    reminderHour,
    reminderMinute,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.id == this.id &&
          other.inventoryId == this.inventoryId &&
          other.nodeId == this.nodeId &&
          other.actionId == this.actionId &&
          other.intervalDays == this.intervalDays &&
          other.enabled == this.enabled &&
          other.anchorAt == this.anchorAt &&
          other.snoozeUntil == this.snoozeUntil &&
          other.acknowledgedOccurrenceAt == this.acknowledgedOccurrenceAt &&
          other.reminderHour == this.reminderHour &&
          other.reminderMinute == this.reminderMinute &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RemindersCompanion extends UpdateCompanion<ReminderRow> {
  final Value<String> id;
  final Value<String> inventoryId;
  final Value<String?> nodeId;
  final Value<String?> actionId;
  final Value<int> intervalDays;
  final Value<bool> enabled;
  final Value<String> anchorAt;
  final Value<String?> snoozeUntil;
  final Value<String?> acknowledgedOccurrenceAt;
  final Value<int> reminderHour;
  final Value<int> reminderMinute;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.inventoryId = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.actionId = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.enabled = const Value.absent(),
    this.anchorAt = const Value.absent(),
    this.snoozeUntil = const Value.absent(),
    this.acknowledgedOccurrenceAt = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required String id,
    required String inventoryId,
    this.nodeId = const Value.absent(),
    this.actionId = const Value.absent(),
    required int intervalDays,
    required bool enabled,
    required String anchorAt,
    this.snoozeUntil = const Value.absent(),
    this.acknowledgedOccurrenceAt = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       inventoryId = Value(inventoryId),
       intervalDays = Value(intervalDays),
       enabled = Value(enabled),
       anchorAt = Value(anchorAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ReminderRow> custom({
    Expression<String>? id,
    Expression<String>? inventoryId,
    Expression<String>? nodeId,
    Expression<String>? actionId,
    Expression<int>? intervalDays,
    Expression<bool>? enabled,
    Expression<String>? anchorAt,
    Expression<String>? snoozeUntil,
    Expression<String>? acknowledgedOccurrenceAt,
    Expression<int>? reminderHour,
    Expression<int>? reminderMinute,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryId != null) 'inventory_id': inventoryId,
      if (nodeId != null) 'node_id': nodeId,
      if (actionId != null) 'action_id': actionId,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (enabled != null) 'enabled': enabled,
      if (anchorAt != null) 'anchor_at': anchorAt,
      if (snoozeUntil != null) 'snooze_until': snoozeUntil,
      if (acknowledgedOccurrenceAt != null)
        'acknowledged_occurrence_at': acknowledgedOccurrenceAt,
      if (reminderHour != null) 'reminder_hour': reminderHour,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith({
    Value<String>? id,
    Value<String>? inventoryId,
    Value<String?>? nodeId,
    Value<String?>? actionId,
    Value<int>? intervalDays,
    Value<bool>? enabled,
    Value<String>? anchorAt,
    Value<String?>? snoozeUntil,
    Value<String?>? acknowledgedOccurrenceAt,
    Value<int>? reminderHour,
    Value<int>? reminderMinute,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      nodeId: nodeId ?? this.nodeId,
      actionId: actionId ?? this.actionId,
      intervalDays: intervalDays ?? this.intervalDays,
      enabled: enabled ?? this.enabled,
      anchorAt: anchorAt ?? this.anchorAt,
      snoozeUntil: snoozeUntil ?? this.snoozeUntil,
      acknowledgedOccurrenceAt:
          acknowledgedOccurrenceAt ?? this.acknowledgedOccurrenceAt,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (inventoryId.present) {
      map['inventory_id'] = Variable<String>(inventoryId.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (actionId.present) {
      map['action_id'] = Variable<String>(actionId.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (anchorAt.present) {
      map['anchor_at'] = Variable<String>(anchorAt.value);
    }
    if (snoozeUntil.present) {
      map['snooze_until'] = Variable<String>(snoozeUntil.value);
    }
    if (acknowledgedOccurrenceAt.present) {
      map['acknowledged_occurrence_at'] = Variable<String>(
        acknowledgedOccurrenceAt.value,
      );
    }
    if (reminderHour.present) {
      map['reminder_hour'] = Variable<int>(reminderHour.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('nodeId: $nodeId, ')
          ..write('actionId: $actionId, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('enabled: $enabled, ')
          ..write('anchorAt: $anchorAt, ')
          ..write('snoozeUntil: $snoozeUntil, ')
          ..write('acknowledgedOccurrenceAt: $acknowledgedOccurrenceAt, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalVerificationEntriesTable extends LocalVerificationEntries
    with TableInfo<$LocalVerificationEntriesTable, LocalVerificationEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalVerificationEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_verification_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalVerificationEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalVerificationEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalVerificationEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $LocalVerificationEntriesTable createAlias(String alias) {
    return $LocalVerificationEntriesTable(attachedDatabase, alias);
  }
}

class LocalVerificationEntry extends DataClass
    implements Insertable<LocalVerificationEntry> {
  final int id;
  final String value;
  const LocalVerificationEntry({required this.id, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['value'] = Variable<String>(value);
    return map;
  }

  LocalVerificationEntriesCompanion toCompanion(bool nullToAbsent) {
    return LocalVerificationEntriesCompanion(
      id: Value(id),
      value: Value(value),
    );
  }

  factory LocalVerificationEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalVerificationEntry(
      id: serializer.fromJson<int>(json['id']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'value': serializer.toJson<String>(value),
    };
  }

  LocalVerificationEntry copyWith({int? id, String? value}) =>
      LocalVerificationEntry(id: id ?? this.id, value: value ?? this.value);
  LocalVerificationEntry copyWithCompanion(
    LocalVerificationEntriesCompanion data,
  ) {
    return LocalVerificationEntry(
      id: data.id.present ? data.id.value : this.id,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalVerificationEntry(')
          ..write('id: $id, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalVerificationEntry &&
          other.id == this.id &&
          other.value == this.value);
}

class LocalVerificationEntriesCompanion
    extends UpdateCompanion<LocalVerificationEntry> {
  final Value<int> id;
  final Value<String> value;
  const LocalVerificationEntriesCompanion({
    this.id = const Value.absent(),
    this.value = const Value.absent(),
  });
  LocalVerificationEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String value,
  }) : value = Value(value);
  static Insertable<LocalVerificationEntry> custom({
    Expression<int>? id,
    Expression<String>? value,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (value != null) 'value': value,
    });
  }

  LocalVerificationEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? value,
  }) {
    return LocalVerificationEntriesCompanion(
      id: id ?? this.id,
      value: value ?? this.value,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalVerificationEntriesCompanion(')
          ..write('id: $id, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

class $RestorationJournalEntriesTable extends RestorationJournalEntries
    with TableInfo<$RestorationJournalEntriesTable, RestorationJournalEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RestorationJournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [operationId, status, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'restoration_journal_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<RestorationJournalEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  RestorationJournalEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RestorationJournalEntry(
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RestorationJournalEntriesTable createAlias(String alias) {
    return $RestorationJournalEntriesTable(attachedDatabase, alias);
  }
}

class RestorationJournalEntry extends DataClass
    implements Insertable<RestorationJournalEntry> {
  final String operationId;
  final String status;
  final String createdAt;
  const RestorationJournalEntry({
    required this.operationId,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  RestorationJournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return RestorationJournalEntriesCompanion(
      operationId: Value(operationId),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory RestorationJournalEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RestorationJournalEntry(
      operationId: serializer.fromJson<String>(json['operationId']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operationId': serializer.toJson<String>(operationId),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  RestorationJournalEntry copyWith({
    String? operationId,
    String? status,
    String? createdAt,
  }) => RestorationJournalEntry(
    operationId: operationId ?? this.operationId,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  RestorationJournalEntry copyWithCompanion(
    RestorationJournalEntriesCompanion data,
  ) {
    return RestorationJournalEntry(
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RestorationJournalEntry(')
          ..write('operationId: $operationId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(operationId, status, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RestorationJournalEntry &&
          other.operationId == this.operationId &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class RestorationJournalEntriesCompanion
    extends UpdateCompanion<RestorationJournalEntry> {
  final Value<String> operationId;
  final Value<String> status;
  final Value<String> createdAt;
  final Value<int> rowid;
  const RestorationJournalEntriesCompanion({
    this.operationId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RestorationJournalEntriesCompanion.insert({
    required String operationId,
    required String status,
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<RestorationJournalEntry> custom({
    Expression<String>? operationId,
    Expression<String>? status,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RestorationJournalEntriesCompanion copyWith({
    Value<String>? operationId,
    Value<String>? status,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return RestorationJournalEntriesCompanion(
      operationId: operationId ?? this.operationId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RestorationJournalEntriesCompanion(')
          ..write('operationId: $operationId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryIdMeta = const VerificationMeta(
    'inventoryId',
  );
  @override
  late final GeneratedColumn<String> inventoryId = GeneratedColumn<String>(
    'inventory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
    'node_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movementTypeMeta = const VerificationMeta(
    'movementType',
  );
  @override
  late final GeneratedColumn<String> movementType = GeneratedColumn<String>(
    'movement_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deltaQuartersMeta = const VerificationMeta(
    'deltaQuarters',
  );
  @override
  late final GeneratedColumn<int> deltaQuarters = GeneratedColumn<int>(
    'delta_quarters',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _balanceAfterQuartersMeta =
      const VerificationMeta('balanceAfterQuarters');
  @override
  late final GeneratedColumn<int> balanceAfterQuarters = GeneratedColumn<int>(
    'balance_after_quarters',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryId,
    nodeId,
    movementType,
    deltaQuarters,
    balanceAfterQuarters,
    unit,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('inventory_id')) {
      context.handle(
        _inventoryIdMeta,
        inventoryId.isAcceptableOrUnknown(
          data['inventory_id']!,
          _inventoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryIdMeta);
    }
    if (data.containsKey('node_id')) {
      context.handle(
        _nodeIdMeta,
        nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeIdMeta);
    }
    if (data.containsKey('movement_type')) {
      context.handle(
        _movementTypeMeta,
        movementType.isAcceptableOrUnknown(
          data['movement_type']!,
          _movementTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_movementTypeMeta);
    }
    if (data.containsKey('delta_quarters')) {
      context.handle(
        _deltaQuartersMeta,
        deltaQuarters.isAcceptableOrUnknown(
          data['delta_quarters']!,
          _deltaQuartersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deltaQuartersMeta);
    }
    if (data.containsKey('balance_after_quarters')) {
      context.handle(
        _balanceAfterQuartersMeta,
        balanceAfterQuarters.isAcceptableOrUnknown(
          data['balance_after_quarters']!,
          _balanceAfterQuartersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_balanceAfterQuartersMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      inventoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_id'],
      )!,
      nodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_id'],
      )!,
      movementType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_type'],
      )!,
      deltaQuarters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta_quarters'],
      )!,
      balanceAfterQuarters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_after_quarters'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }
}

class StockMovement extends DataClass implements Insertable<StockMovement> {
  final String id;
  final String inventoryId;
  final String nodeId;
  final String movementType;
  final int deltaQuarters;
  final int balanceAfterQuarters;
  final String unit;
  final String createdAt;
  const StockMovement({
    required this.id,
    required this.inventoryId,
    required this.nodeId,
    required this.movementType,
    required this.deltaQuarters,
    required this.balanceAfterQuarters,
    required this.unit,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['inventory_id'] = Variable<String>(inventoryId);
    map['node_id'] = Variable<String>(nodeId);
    map['movement_type'] = Variable<String>(movementType);
    map['delta_quarters'] = Variable<int>(deltaQuarters);
    map['balance_after_quarters'] = Variable<int>(balanceAfterQuarters);
    map['unit'] = Variable<String>(unit);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      inventoryId: Value(inventoryId),
      nodeId: Value(nodeId),
      movementType: Value(movementType),
      deltaQuarters: Value(deltaQuarters),
      balanceAfterQuarters: Value(balanceAfterQuarters),
      unit: Value(unit),
      createdAt: Value(createdAt),
    );
  }

  factory StockMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovement(
      id: serializer.fromJson<String>(json['id']),
      inventoryId: serializer.fromJson<String>(json['inventoryId']),
      nodeId: serializer.fromJson<String>(json['nodeId']),
      movementType: serializer.fromJson<String>(json['movementType']),
      deltaQuarters: serializer.fromJson<int>(json['deltaQuarters']),
      balanceAfterQuarters: serializer.fromJson<int>(
        json['balanceAfterQuarters'],
      ),
      unit: serializer.fromJson<String>(json['unit']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'inventoryId': serializer.toJson<String>(inventoryId),
      'nodeId': serializer.toJson<String>(nodeId),
      'movementType': serializer.toJson<String>(movementType),
      'deltaQuarters': serializer.toJson<int>(deltaQuarters),
      'balanceAfterQuarters': serializer.toJson<int>(balanceAfterQuarters),
      'unit': serializer.toJson<String>(unit),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  StockMovement copyWith({
    String? id,
    String? inventoryId,
    String? nodeId,
    String? movementType,
    int? deltaQuarters,
    int? balanceAfterQuarters,
    String? unit,
    String? createdAt,
  }) => StockMovement(
    id: id ?? this.id,
    inventoryId: inventoryId ?? this.inventoryId,
    nodeId: nodeId ?? this.nodeId,
    movementType: movementType ?? this.movementType,
    deltaQuarters: deltaQuarters ?? this.deltaQuarters,
    balanceAfterQuarters: balanceAfterQuarters ?? this.balanceAfterQuarters,
    unit: unit ?? this.unit,
    createdAt: createdAt ?? this.createdAt,
  );
  StockMovement copyWithCompanion(StockMovementsCompanion data) {
    return StockMovement(
      id: data.id.present ? data.id.value : this.id,
      inventoryId: data.inventoryId.present
          ? data.inventoryId.value
          : this.inventoryId,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      movementType: data.movementType.present
          ? data.movementType.value
          : this.movementType,
      deltaQuarters: data.deltaQuarters.present
          ? data.deltaQuarters.value
          : this.deltaQuarters,
      balanceAfterQuarters: data.balanceAfterQuarters.present
          ? data.balanceAfterQuarters.value
          : this.balanceAfterQuarters,
      unit: data.unit.present ? data.unit.value : this.unit,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovement(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('nodeId: $nodeId, ')
          ..write('movementType: $movementType, ')
          ..write('deltaQuarters: $deltaQuarters, ')
          ..write('balanceAfterQuarters: $balanceAfterQuarters, ')
          ..write('unit: $unit, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    inventoryId,
    nodeId,
    movementType,
    deltaQuarters,
    balanceAfterQuarters,
    unit,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovement &&
          other.id == this.id &&
          other.inventoryId == this.inventoryId &&
          other.nodeId == this.nodeId &&
          other.movementType == this.movementType &&
          other.deltaQuarters == this.deltaQuarters &&
          other.balanceAfterQuarters == this.balanceAfterQuarters &&
          other.unit == this.unit &&
          other.createdAt == this.createdAt);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovement> {
  final Value<String> id;
  final Value<String> inventoryId;
  final Value<String> nodeId;
  final Value<String> movementType;
  final Value<int> deltaQuarters;
  final Value<int> balanceAfterQuarters;
  final Value<String> unit;
  final Value<String> createdAt;
  final Value<int> rowid;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.inventoryId = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.movementType = const Value.absent(),
    this.deltaQuarters = const Value.absent(),
    this.balanceAfterQuarters = const Value.absent(),
    this.unit = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    required String id,
    required String inventoryId,
    required String nodeId,
    required String movementType,
    required int deltaQuarters,
    required int balanceAfterQuarters,
    required String unit,
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       inventoryId = Value(inventoryId),
       nodeId = Value(nodeId),
       movementType = Value(movementType),
       deltaQuarters = Value(deltaQuarters),
       balanceAfterQuarters = Value(balanceAfterQuarters),
       unit = Value(unit),
       createdAt = Value(createdAt);
  static Insertable<StockMovement> custom({
    Expression<String>? id,
    Expression<String>? inventoryId,
    Expression<String>? nodeId,
    Expression<String>? movementType,
    Expression<int>? deltaQuarters,
    Expression<int>? balanceAfterQuarters,
    Expression<String>? unit,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryId != null) 'inventory_id': inventoryId,
      if (nodeId != null) 'node_id': nodeId,
      if (movementType != null) 'movement_type': movementType,
      if (deltaQuarters != null) 'delta_quarters': deltaQuarters,
      if (balanceAfterQuarters != null)
        'balance_after_quarters': balanceAfterQuarters,
      if (unit != null) 'unit': unit,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? inventoryId,
    Value<String>? nodeId,
    Value<String>? movementType,
    Value<int>? deltaQuarters,
    Value<int>? balanceAfterQuarters,
    Value<String>? unit,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      nodeId: nodeId ?? this.nodeId,
      movementType: movementType ?? this.movementType,
      deltaQuarters: deltaQuarters ?? this.deltaQuarters,
      balanceAfterQuarters: balanceAfterQuarters ?? this.balanceAfterQuarters,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (inventoryId.present) {
      map['inventory_id'] = Variable<String>(inventoryId.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (movementType.present) {
      map['movement_type'] = Variable<String>(movementType.value);
    }
    if (deltaQuarters.present) {
      map['delta_quarters'] = Variable<int>(deltaQuarters.value);
    }
    if (balanceAfterQuarters.present) {
      map['balance_after_quarters'] = Variable<int>(balanceAfterQuarters.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('nodeId: $nodeId, ')
          ..write('movementType: $movementType, ')
          ..write('deltaQuarters: $deltaQuarters, ')
          ..write('balanceAfterQuarters: $balanceAfterQuarters, ')
          ..write('unit: $unit, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchaseEventsTable extends PurchaseEvents
    with TableInfo<$PurchaseEventsTable, PurchaseEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryIdMeta = const VerificationMeta(
    'inventoryId',
  );
  @override
  late final GeneratedColumn<String> inventoryId = GeneratedColumn<String>(
    'inventory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _needNodeIdMeta = const VerificationMeta(
    'needNodeId',
  );
  @override
  late final GeneratedColumn<String> needNodeId = GeneratedColumn<String>(
    'need_node_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetPriceCentsMeta = const VerificationMeta(
    'targetPriceCents',
  );
  @override
  late final GeneratedColumn<int> targetPriceCents = GeneratedColumn<int>(
    'target_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paidPriceCentsMeta = const VerificationMeta(
    'paidPriceCents',
  );
  @override
  late final GeneratedColumn<int> paidPriceCents = GeneratedColumn<int>(
    'paid_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _destinationSpaceMeta = const VerificationMeta(
    'destinationSpace',
  );
  @override
  late final GeneratedColumn<String> destinationSpace = GeneratedColumn<String>(
    'destination_space',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _destinationNodeIdMeta = const VerificationMeta(
    'destinationNodeId',
  );
  @override
  late final GeneratedColumn<String> destinationNodeId =
      GeneratedColumn<String>(
        'destination_node_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _destinationParentIdMeta =
      const VerificationMeta('destinationParentId');
  @override
  late final GeneratedColumn<String> destinationParentId =
      GeneratedColumn<String>(
        'destination_parent_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryId,
    needNodeId,
    eventType,
    quantity,
    targetPriceCents,
    paidPriceCents,
    destinationSpace,
    destinationNodeId,
    destinationParentId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('inventory_id')) {
      context.handle(
        _inventoryIdMeta,
        inventoryId.isAcceptableOrUnknown(
          data['inventory_id']!,
          _inventoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryIdMeta);
    }
    if (data.containsKey('need_node_id')) {
      context.handle(
        _needNodeIdMeta,
        needNodeId.isAcceptableOrUnknown(
          data['need_node_id']!,
          _needNodeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_needNodeIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('target_price_cents')) {
      context.handle(
        _targetPriceCentsMeta,
        targetPriceCents.isAcceptableOrUnknown(
          data['target_price_cents']!,
          _targetPriceCentsMeta,
        ),
      );
    }
    if (data.containsKey('paid_price_cents')) {
      context.handle(
        _paidPriceCentsMeta,
        paidPriceCents.isAcceptableOrUnknown(
          data['paid_price_cents']!,
          _paidPriceCentsMeta,
        ),
      );
    }
    if (data.containsKey('destination_space')) {
      context.handle(
        _destinationSpaceMeta,
        destinationSpace.isAcceptableOrUnknown(
          data['destination_space']!,
          _destinationSpaceMeta,
        ),
      );
    }
    if (data.containsKey('destination_node_id')) {
      context.handle(
        _destinationNodeIdMeta,
        destinationNodeId.isAcceptableOrUnknown(
          data['destination_node_id']!,
          _destinationNodeIdMeta,
        ),
      );
    }
    if (data.containsKey('destination_parent_id')) {
      context.handle(
        _destinationParentIdMeta,
        destinationParentId.isAcceptableOrUnknown(
          data['destination_parent_id']!,
          _destinationParentIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      inventoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_id'],
      )!,
      needNodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}need_node_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      targetPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_price_cents'],
      ),
      paidPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_price_cents'],
      ),
      destinationSpace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_space'],
      ),
      destinationNodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_node_id'],
      ),
      destinationParentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_parent_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PurchaseEventsTable createAlias(String alias) {
    return $PurchaseEventsTable(attachedDatabase, alias);
  }
}

class PurchaseEvent extends DataClass implements Insertable<PurchaseEvent> {
  final String id;
  final String inventoryId;
  final String needNodeId;
  final String eventType;
  final int quantity;
  final int? targetPriceCents;
  final int? paidPriceCents;
  final String? destinationSpace;
  final String? destinationNodeId;
  final String? destinationParentId;
  final String createdAt;
  const PurchaseEvent({
    required this.id,
    required this.inventoryId,
    required this.needNodeId,
    required this.eventType,
    required this.quantity,
    this.targetPriceCents,
    this.paidPriceCents,
    this.destinationSpace,
    this.destinationNodeId,
    this.destinationParentId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['inventory_id'] = Variable<String>(inventoryId);
    map['need_node_id'] = Variable<String>(needNodeId);
    map['event_type'] = Variable<String>(eventType);
    map['quantity'] = Variable<int>(quantity);
    if (!nullToAbsent || targetPriceCents != null) {
      map['target_price_cents'] = Variable<int>(targetPriceCents);
    }
    if (!nullToAbsent || paidPriceCents != null) {
      map['paid_price_cents'] = Variable<int>(paidPriceCents);
    }
    if (!nullToAbsent || destinationSpace != null) {
      map['destination_space'] = Variable<String>(destinationSpace);
    }
    if (!nullToAbsent || destinationNodeId != null) {
      map['destination_node_id'] = Variable<String>(destinationNodeId);
    }
    if (!nullToAbsent || destinationParentId != null) {
      map['destination_parent_id'] = Variable<String>(destinationParentId);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  PurchaseEventsCompanion toCompanion(bool nullToAbsent) {
    return PurchaseEventsCompanion(
      id: Value(id),
      inventoryId: Value(inventoryId),
      needNodeId: Value(needNodeId),
      eventType: Value(eventType),
      quantity: Value(quantity),
      targetPriceCents: targetPriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(targetPriceCents),
      paidPriceCents: paidPriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(paidPriceCents),
      destinationSpace: destinationSpace == null && nullToAbsent
          ? const Value.absent()
          : Value(destinationSpace),
      destinationNodeId: destinationNodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(destinationNodeId),
      destinationParentId: destinationParentId == null && nullToAbsent
          ? const Value.absent()
          : Value(destinationParentId),
      createdAt: Value(createdAt),
    );
  }

  factory PurchaseEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseEvent(
      id: serializer.fromJson<String>(json['id']),
      inventoryId: serializer.fromJson<String>(json['inventoryId']),
      needNodeId: serializer.fromJson<String>(json['needNodeId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      quantity: serializer.fromJson<int>(json['quantity']),
      targetPriceCents: serializer.fromJson<int?>(json['targetPriceCents']),
      paidPriceCents: serializer.fromJson<int?>(json['paidPriceCents']),
      destinationSpace: serializer.fromJson<String?>(json['destinationSpace']),
      destinationNodeId: serializer.fromJson<String?>(
        json['destinationNodeId'],
      ),
      destinationParentId: serializer.fromJson<String?>(
        json['destinationParentId'],
      ),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'inventoryId': serializer.toJson<String>(inventoryId),
      'needNodeId': serializer.toJson<String>(needNodeId),
      'eventType': serializer.toJson<String>(eventType),
      'quantity': serializer.toJson<int>(quantity),
      'targetPriceCents': serializer.toJson<int?>(targetPriceCents),
      'paidPriceCents': serializer.toJson<int?>(paidPriceCents),
      'destinationSpace': serializer.toJson<String?>(destinationSpace),
      'destinationNodeId': serializer.toJson<String?>(destinationNodeId),
      'destinationParentId': serializer.toJson<String?>(destinationParentId),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  PurchaseEvent copyWith({
    String? id,
    String? inventoryId,
    String? needNodeId,
    String? eventType,
    int? quantity,
    Value<int?> targetPriceCents = const Value.absent(),
    Value<int?> paidPriceCents = const Value.absent(),
    Value<String?> destinationSpace = const Value.absent(),
    Value<String?> destinationNodeId = const Value.absent(),
    Value<String?> destinationParentId = const Value.absent(),
    String? createdAt,
  }) => PurchaseEvent(
    id: id ?? this.id,
    inventoryId: inventoryId ?? this.inventoryId,
    needNodeId: needNodeId ?? this.needNodeId,
    eventType: eventType ?? this.eventType,
    quantity: quantity ?? this.quantity,
    targetPriceCents: targetPriceCents.present
        ? targetPriceCents.value
        : this.targetPriceCents,
    paidPriceCents: paidPriceCents.present
        ? paidPriceCents.value
        : this.paidPriceCents,
    destinationSpace: destinationSpace.present
        ? destinationSpace.value
        : this.destinationSpace,
    destinationNodeId: destinationNodeId.present
        ? destinationNodeId.value
        : this.destinationNodeId,
    destinationParentId: destinationParentId.present
        ? destinationParentId.value
        : this.destinationParentId,
    createdAt: createdAt ?? this.createdAt,
  );
  PurchaseEvent copyWithCompanion(PurchaseEventsCompanion data) {
    return PurchaseEvent(
      id: data.id.present ? data.id.value : this.id,
      inventoryId: data.inventoryId.present
          ? data.inventoryId.value
          : this.inventoryId,
      needNodeId: data.needNodeId.present
          ? data.needNodeId.value
          : this.needNodeId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      targetPriceCents: data.targetPriceCents.present
          ? data.targetPriceCents.value
          : this.targetPriceCents,
      paidPriceCents: data.paidPriceCents.present
          ? data.paidPriceCents.value
          : this.paidPriceCents,
      destinationSpace: data.destinationSpace.present
          ? data.destinationSpace.value
          : this.destinationSpace,
      destinationNodeId: data.destinationNodeId.present
          ? data.destinationNodeId.value
          : this.destinationNodeId,
      destinationParentId: data.destinationParentId.present
          ? data.destinationParentId.value
          : this.destinationParentId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseEvent(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('needNodeId: $needNodeId, ')
          ..write('eventType: $eventType, ')
          ..write('quantity: $quantity, ')
          ..write('targetPriceCents: $targetPriceCents, ')
          ..write('paidPriceCents: $paidPriceCents, ')
          ..write('destinationSpace: $destinationSpace, ')
          ..write('destinationNodeId: $destinationNodeId, ')
          ..write('destinationParentId: $destinationParentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    inventoryId,
    needNodeId,
    eventType,
    quantity,
    targetPriceCents,
    paidPriceCents,
    destinationSpace,
    destinationNodeId,
    destinationParentId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseEvent &&
          other.id == this.id &&
          other.inventoryId == this.inventoryId &&
          other.needNodeId == this.needNodeId &&
          other.eventType == this.eventType &&
          other.quantity == this.quantity &&
          other.targetPriceCents == this.targetPriceCents &&
          other.paidPriceCents == this.paidPriceCents &&
          other.destinationSpace == this.destinationSpace &&
          other.destinationNodeId == this.destinationNodeId &&
          other.destinationParentId == this.destinationParentId &&
          other.createdAt == this.createdAt);
}

class PurchaseEventsCompanion extends UpdateCompanion<PurchaseEvent> {
  final Value<String> id;
  final Value<String> inventoryId;
  final Value<String> needNodeId;
  final Value<String> eventType;
  final Value<int> quantity;
  final Value<int?> targetPriceCents;
  final Value<int?> paidPriceCents;
  final Value<String?> destinationSpace;
  final Value<String?> destinationNodeId;
  final Value<String?> destinationParentId;
  final Value<String> createdAt;
  final Value<int> rowid;
  const PurchaseEventsCompanion({
    this.id = const Value.absent(),
    this.inventoryId = const Value.absent(),
    this.needNodeId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.quantity = const Value.absent(),
    this.targetPriceCents = const Value.absent(),
    this.paidPriceCents = const Value.absent(),
    this.destinationSpace = const Value.absent(),
    this.destinationNodeId = const Value.absent(),
    this.destinationParentId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchaseEventsCompanion.insert({
    required String id,
    required String inventoryId,
    required String needNodeId,
    required String eventType,
    required int quantity,
    this.targetPriceCents = const Value.absent(),
    this.paidPriceCents = const Value.absent(),
    this.destinationSpace = const Value.absent(),
    this.destinationNodeId = const Value.absent(),
    this.destinationParentId = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       inventoryId = Value(inventoryId),
       needNodeId = Value(needNodeId),
       eventType = Value(eventType),
       quantity = Value(quantity),
       createdAt = Value(createdAt);
  static Insertable<PurchaseEvent> custom({
    Expression<String>? id,
    Expression<String>? inventoryId,
    Expression<String>? needNodeId,
    Expression<String>? eventType,
    Expression<int>? quantity,
    Expression<int>? targetPriceCents,
    Expression<int>? paidPriceCents,
    Expression<String>? destinationSpace,
    Expression<String>? destinationNodeId,
    Expression<String>? destinationParentId,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryId != null) 'inventory_id': inventoryId,
      if (needNodeId != null) 'need_node_id': needNodeId,
      if (eventType != null) 'event_type': eventType,
      if (quantity != null) 'quantity': quantity,
      if (targetPriceCents != null) 'target_price_cents': targetPriceCents,
      if (paidPriceCents != null) 'paid_price_cents': paidPriceCents,
      if (destinationSpace != null) 'destination_space': destinationSpace,
      if (destinationNodeId != null) 'destination_node_id': destinationNodeId,
      if (destinationParentId != null)
        'destination_parent_id': destinationParentId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchaseEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? inventoryId,
    Value<String>? needNodeId,
    Value<String>? eventType,
    Value<int>? quantity,
    Value<int?>? targetPriceCents,
    Value<int?>? paidPriceCents,
    Value<String?>? destinationSpace,
    Value<String?>? destinationNodeId,
    Value<String?>? destinationParentId,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return PurchaseEventsCompanion(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      needNodeId: needNodeId ?? this.needNodeId,
      eventType: eventType ?? this.eventType,
      quantity: quantity ?? this.quantity,
      targetPriceCents: targetPriceCents ?? this.targetPriceCents,
      paidPriceCents: paidPriceCents ?? this.paidPriceCents,
      destinationSpace: destinationSpace ?? this.destinationSpace,
      destinationNodeId: destinationNodeId ?? this.destinationNodeId,
      destinationParentId: destinationParentId ?? this.destinationParentId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (inventoryId.present) {
      map['inventory_id'] = Variable<String>(inventoryId.value);
    }
    if (needNodeId.present) {
      map['need_node_id'] = Variable<String>(needNodeId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (targetPriceCents.present) {
      map['target_price_cents'] = Variable<int>(targetPriceCents.value);
    }
    if (paidPriceCents.present) {
      map['paid_price_cents'] = Variable<int>(paidPriceCents.value);
    }
    if (destinationSpace.present) {
      map['destination_space'] = Variable<String>(destinationSpace.value);
    }
    if (destinationNodeId.present) {
      map['destination_node_id'] = Variable<String>(destinationNodeId.value);
    }
    if (destinationParentId.present) {
      map['destination_parent_id'] = Variable<String>(
        destinationParentId.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseEventsCompanion(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('needNodeId: $needNodeId, ')
          ..write('eventType: $eventType, ')
          ..write('quantity: $quantity, ')
          ..write('targetPriceCents: $targetPriceCents, ')
          ..write('paidPriceCents: $paidPriceCents, ')
          ..write('destinationSpace: $destinationSpace, ')
          ..write('destinationNodeId: $destinationNodeId, ')
          ..write('destinationParentId: $destinationParentId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreference(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreference extends DataClass implements Insertable<AppPreference> {
  final String key;
  final String value;
  const AppPreference({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory AppPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreference(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppPreference copyWith({String? key, String? value}) =>
      AppPreference(key: key ?? this.key, value: value ?? this.value);
  AppPreference copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreference(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreference &&
          other.key == this.key &&
          other.value == this.value);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreference> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppPreference> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppPreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppPreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentsTable extends Documents
    with TableInfo<$DocumentsTable, DocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryIdMeta = const VerificationMeta(
    'inventoryId',
  );
  @override
  late final GeneratedColumn<String> inventoryId = GeneratedColumn<String>(
    'inventory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _relPathMeta = const VerificationMeta(
    'relPath',
  );
  @override
  late final GeneratedColumn<String> relPath = GeneratedColumn<String>(
    'rel_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta(
    'byteSize',
  );
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentSha256Meta = const VerificationMeta(
    'contentSha256',
  );
  @override
  late final GeneratedColumn<String> contentSha256 = GeneratedColumn<String>(
    'content_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qualificationMeta = const VerificationMeta(
    'qualification',
  );
  @override
  late final GeneratedColumn<String> qualification = GeneratedColumn<String>(
    'qualification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unqualified'),
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceRefMeta = const VerificationMeta(
    'sourceRef',
  );
  @override
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>(
    'source_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryId,
    relPath,
    displayName,
    mimeType,
    byteSize,
    contentSha256,
    qualification,
    origin,
    sourceRef,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('inventory_id')) {
      context.handle(
        _inventoryIdMeta,
        inventoryId.isAcceptableOrUnknown(
          data['inventory_id']!,
          _inventoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryIdMeta);
    }
    if (data.containsKey('rel_path')) {
      context.handle(
        _relPathMeta,
        relPath.isAcceptableOrUnknown(data['rel_path']!, _relPathMeta),
      );
    } else if (isInserting) {
      context.missing(_relPathMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_byteSizeMeta);
    }
    if (data.containsKey('content_sha256')) {
      context.handle(
        _contentSha256Meta,
        contentSha256.isAcceptableOrUnknown(
          data['content_sha256']!,
          _contentSha256Meta,
        ),
      );
    }
    if (data.containsKey('qualification')) {
      context.handle(
        _qualificationMeta,
        qualification.isAcceptableOrUnknown(
          data['qualification']!,
          _qualificationMeta,
        ),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('source_ref')) {
      context.handle(
        _sourceRefMeta,
        sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {inventoryId, id},
  ];
  @override
  DocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      inventoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_id'],
      )!,
      relPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rel_path'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      contentSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_sha256'],
      ),
      qualification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qualification'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      sourceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_ref'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DocumentsTable createAlias(String alias) {
    return $DocumentsTable(attachedDatabase, alias);
  }
}

class DocumentRow extends DataClass implements Insertable<DocumentRow> {
  final String id;
  final String inventoryId;

  /// Relative path under the profile root (`documents/….ext`).
  final String relPath;

  /// Original display name when available.
  final String displayName;
  final String mimeType;
  final int byteSize;

  /// Lowercase hex SHA-256 of the file; null until computed (migrated rows).
  final String? contentSha256;

  /// purchase_proof | other | unqualified
  final String qualification;

  /// fiche | import | share | migration | restore
  final String origin;

  /// Unique with [origin] when present (idempotent reception).
  final String? sourceRef;
  final String createdAt;
  final String updatedAt;
  const DocumentRow({
    required this.id,
    required this.inventoryId,
    required this.relPath,
    required this.displayName,
    required this.mimeType,
    required this.byteSize,
    this.contentSha256,
    required this.qualification,
    required this.origin,
    this.sourceRef,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['inventory_id'] = Variable<String>(inventoryId);
    map['rel_path'] = Variable<String>(relPath);
    map['display_name'] = Variable<String>(displayName);
    map['mime_type'] = Variable<String>(mimeType);
    map['byte_size'] = Variable<int>(byteSize);
    if (!nullToAbsent || contentSha256 != null) {
      map['content_sha256'] = Variable<String>(contentSha256);
    }
    map['qualification'] = Variable<String>(qualification);
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || sourceRef != null) {
      map['source_ref'] = Variable<String>(sourceRef);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  DocumentsCompanion toCompanion(bool nullToAbsent) {
    return DocumentsCompanion(
      id: Value(id),
      inventoryId: Value(inventoryId),
      relPath: Value(relPath),
      displayName: Value(displayName),
      mimeType: Value(mimeType),
      byteSize: Value(byteSize),
      contentSha256: contentSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(contentSha256),
      qualification: Value(qualification),
      origin: Value(origin),
      sourceRef: sourceRef == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRef),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DocumentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentRow(
      id: serializer.fromJson<String>(json['id']),
      inventoryId: serializer.fromJson<String>(json['inventoryId']),
      relPath: serializer.fromJson<String>(json['relPath']),
      displayName: serializer.fromJson<String>(json['displayName']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      byteSize: serializer.fromJson<int>(json['byteSize']),
      contentSha256: serializer.fromJson<String?>(json['contentSha256']),
      qualification: serializer.fromJson<String>(json['qualification']),
      origin: serializer.fromJson<String>(json['origin']),
      sourceRef: serializer.fromJson<String?>(json['sourceRef']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'inventoryId': serializer.toJson<String>(inventoryId),
      'relPath': serializer.toJson<String>(relPath),
      'displayName': serializer.toJson<String>(displayName),
      'mimeType': serializer.toJson<String>(mimeType),
      'byteSize': serializer.toJson<int>(byteSize),
      'contentSha256': serializer.toJson<String?>(contentSha256),
      'qualification': serializer.toJson<String>(qualification),
      'origin': serializer.toJson<String>(origin),
      'sourceRef': serializer.toJson<String?>(sourceRef),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  DocumentRow copyWith({
    String? id,
    String? inventoryId,
    String? relPath,
    String? displayName,
    String? mimeType,
    int? byteSize,
    Value<String?> contentSha256 = const Value.absent(),
    String? qualification,
    String? origin,
    Value<String?> sourceRef = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => DocumentRow(
    id: id ?? this.id,
    inventoryId: inventoryId ?? this.inventoryId,
    relPath: relPath ?? this.relPath,
    displayName: displayName ?? this.displayName,
    mimeType: mimeType ?? this.mimeType,
    byteSize: byteSize ?? this.byteSize,
    contentSha256: contentSha256.present
        ? contentSha256.value
        : this.contentSha256,
    qualification: qualification ?? this.qualification,
    origin: origin ?? this.origin,
    sourceRef: sourceRef.present ? sourceRef.value : this.sourceRef,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DocumentRow copyWithCompanion(DocumentsCompanion data) {
    return DocumentRow(
      id: data.id.present ? data.id.value : this.id,
      inventoryId: data.inventoryId.present
          ? data.inventoryId.value
          : this.inventoryId,
      relPath: data.relPath.present ? data.relPath.value : this.relPath,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      contentSha256: data.contentSha256.present
          ? data.contentSha256.value
          : this.contentSha256,
      qualification: data.qualification.present
          ? data.qualification.value
          : this.qualification,
      origin: data.origin.present ? data.origin.value : this.origin,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentRow(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('relPath: $relPath, ')
          ..write('displayName: $displayName, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('contentSha256: $contentSha256, ')
          ..write('qualification: $qualification, ')
          ..write('origin: $origin, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    inventoryId,
    relPath,
    displayName,
    mimeType,
    byteSize,
    contentSha256,
    qualification,
    origin,
    sourceRef,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentRow &&
          other.id == this.id &&
          other.inventoryId == this.inventoryId &&
          other.relPath == this.relPath &&
          other.displayName == this.displayName &&
          other.mimeType == this.mimeType &&
          other.byteSize == this.byteSize &&
          other.contentSha256 == this.contentSha256 &&
          other.qualification == this.qualification &&
          other.origin == this.origin &&
          other.sourceRef == this.sourceRef &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DocumentsCompanion extends UpdateCompanion<DocumentRow> {
  final Value<String> id;
  final Value<String> inventoryId;
  final Value<String> relPath;
  final Value<String> displayName;
  final Value<String> mimeType;
  final Value<int> byteSize;
  final Value<String?> contentSha256;
  final Value<String> qualification;
  final Value<String> origin;
  final Value<String?> sourceRef;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const DocumentsCompanion({
    this.id = const Value.absent(),
    this.inventoryId = const Value.absent(),
    this.relPath = const Value.absent(),
    this.displayName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.contentSha256 = const Value.absent(),
    this.qualification = const Value.absent(),
    this.origin = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentsCompanion.insert({
    required String id,
    required String inventoryId,
    required String relPath,
    required String displayName,
    required String mimeType,
    required int byteSize,
    this.contentSha256 = const Value.absent(),
    this.qualification = const Value.absent(),
    required String origin,
    this.sourceRef = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       inventoryId = Value(inventoryId),
       relPath = Value(relPath),
       displayName = Value(displayName),
       mimeType = Value(mimeType),
       byteSize = Value(byteSize),
       origin = Value(origin),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DocumentRow> custom({
    Expression<String>? id,
    Expression<String>? inventoryId,
    Expression<String>? relPath,
    Expression<String>? displayName,
    Expression<String>? mimeType,
    Expression<int>? byteSize,
    Expression<String>? contentSha256,
    Expression<String>? qualification,
    Expression<String>? origin,
    Expression<String>? sourceRef,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryId != null) 'inventory_id': inventoryId,
      if (relPath != null) 'rel_path': relPath,
      if (displayName != null) 'display_name': displayName,
      if (mimeType != null) 'mime_type': mimeType,
      if (byteSize != null) 'byte_size': byteSize,
      if (contentSha256 != null) 'content_sha256': contentSha256,
      if (qualification != null) 'qualification': qualification,
      if (origin != null) 'origin': origin,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentsCompanion copyWith({
    Value<String>? id,
    Value<String>? inventoryId,
    Value<String>? relPath,
    Value<String>? displayName,
    Value<String>? mimeType,
    Value<int>? byteSize,
    Value<String?>? contentSha256,
    Value<String>? qualification,
    Value<String>? origin,
    Value<String?>? sourceRef,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return DocumentsCompanion(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      relPath: relPath ?? this.relPath,
      displayName: displayName ?? this.displayName,
      mimeType: mimeType ?? this.mimeType,
      byteSize: byteSize ?? this.byteSize,
      contentSha256: contentSha256 ?? this.contentSha256,
      qualification: qualification ?? this.qualification,
      origin: origin ?? this.origin,
      sourceRef: sourceRef ?? this.sourceRef,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (inventoryId.present) {
      map['inventory_id'] = Variable<String>(inventoryId.value);
    }
    if (relPath.present) {
      map['rel_path'] = Variable<String>(relPath.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (contentSha256.present) {
      map['content_sha256'] = Variable<String>(contentSha256.value);
    }
    if (qualification.present) {
      map['qualification'] = Variable<String>(qualification.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentsCompanion(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('relPath: $relPath, ')
          ..write('displayName: $displayName, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('contentSha256: $contentSha256, ')
          ..write('qualification: $qualification, ')
          ..write('origin: $origin, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AcquisitionsTable extends Acquisitions
    with TableInfo<$AcquisitionsTable, AcquisitionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AcquisitionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryIdMeta = const VerificationMeta(
    'inventoryId',
  );
  @override
  late final GeneratedColumn<String> inventoryId = GeneratedColumn<String>(
    'inventory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _acquiredOnMeta = const VerificationMeta(
    'acquiredOn',
  );
  @override
  late final GeneratedColumn<String> acquiredOn = GeneratedColumn<String>(
    'acquired_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supplierMeta = const VerificationMeta(
    'supplier',
  );
  @override
  late final GeneratedColumn<String> supplier = GeneratedColumn<String>(
    'supplier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('CAD'),
  );
  static const VerificationMeta _amountScaleMeta = const VerificationMeta(
    'amountScale',
  );
  @override
  late final GeneratedColumn<int> amountScale = GeneratedColumn<int>(
    'amount_scale',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _subtotalAmountMeta = const VerificationMeta(
    'subtotalAmount',
  );
  @override
  late final GeneratedColumn<int> subtotalAmount = GeneratedColumn<int>(
    'subtotal_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxAmountMeta = const VerificationMeta(
    'taxAmount',
  );
  @override
  late final GeneratedColumn<int> taxAmount = GeneratedColumn<int>(
    'tax_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feesAmountMeta = const VerificationMeta(
    'feesAmount',
  );
  @override
  late final GeneratedColumn<int> feesAmount = GeneratedColumn<int>(
    'fees_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<int> totalAmount = GeneratedColumn<int>(
    'total_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceRefMeta = const VerificationMeta(
    'sourceRef',
  );
  @override
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>(
    'source_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewStateMeta = const VerificationMeta(
    'reviewState',
  );
  @override
  late final GeneratedColumn<String> reviewState = GeneratedColumn<String>(
    'review_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('confirmed'),
  );
  static const VerificationMeta _duplicateOfIdMeta = const VerificationMeta(
    'duplicateOfId',
  );
  @override
  late final GeneratedColumn<String> duplicateOfId = GeneratedColumn<String>(
    'duplicate_of_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryId,
    acquiredOn,
    supplier,
    reference,
    currency,
    amountScale,
    subtotalAmount,
    taxAmount,
    feesAmount,
    totalAmount,
    origin,
    sourceRef,
    reviewState,
    duplicateOfId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'acquisitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<AcquisitionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('inventory_id')) {
      context.handle(
        _inventoryIdMeta,
        inventoryId.isAcceptableOrUnknown(
          data['inventory_id']!,
          _inventoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryIdMeta);
    }
    if (data.containsKey('acquired_on')) {
      context.handle(
        _acquiredOnMeta,
        acquiredOn.isAcceptableOrUnknown(data['acquired_on']!, _acquiredOnMeta),
      );
    }
    if (data.containsKey('supplier')) {
      context.handle(
        _supplierMeta,
        supplier.isAcceptableOrUnknown(data['supplier']!, _supplierMeta),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('amount_scale')) {
      context.handle(
        _amountScaleMeta,
        amountScale.isAcceptableOrUnknown(
          data['amount_scale']!,
          _amountScaleMeta,
        ),
      );
    }
    if (data.containsKey('subtotal_amount')) {
      context.handle(
        _subtotalAmountMeta,
        subtotalAmount.isAcceptableOrUnknown(
          data['subtotal_amount']!,
          _subtotalAmountMeta,
        ),
      );
    }
    if (data.containsKey('tax_amount')) {
      context.handle(
        _taxAmountMeta,
        taxAmount.isAcceptableOrUnknown(data['tax_amount']!, _taxAmountMeta),
      );
    }
    if (data.containsKey('fees_amount')) {
      context.handle(
        _feesAmountMeta,
        feesAmount.isAcceptableOrUnknown(data['fees_amount']!, _feesAmountMeta),
      );
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('source_ref')) {
      context.handle(
        _sourceRefMeta,
        sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta),
      );
    }
    if (data.containsKey('review_state')) {
      context.handle(
        _reviewStateMeta,
        reviewState.isAcceptableOrUnknown(
          data['review_state']!,
          _reviewStateMeta,
        ),
      );
    }
    if (data.containsKey('duplicate_of_id')) {
      context.handle(
        _duplicateOfIdMeta,
        duplicateOfId.isAcceptableOrUnknown(
          data['duplicate_of_id']!,
          _duplicateOfIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {inventoryId, id},
  ];
  @override
  AcquisitionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AcquisitionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      inventoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_id'],
      )!,
      acquiredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acquired_on'],
      ),
      supplier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      amountScale: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_scale'],
      )!,
      subtotalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal_amount'],
      ),
      taxAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_amount'],
      ),
      feesAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fees_amount'],
      ),
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_amount'],
      ),
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      sourceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_ref'],
      ),
      reviewState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_state'],
      )!,
      duplicateOfId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duplicate_of_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AcquisitionsTable createAlias(String alias) {
    return $AcquisitionsTable(attachedDatabase, alias);
  }
}

class AcquisitionRow extends DataClass implements Insertable<AcquisitionRow> {
  final String id;
  final String inventoryId;

  /// Local date `yyyy-MM-dd`.
  final String? acquiredOn;
  final String? supplier;
  final String? reference;

  /// ISO 4217 code.
  final String currency;

  /// Decimal places of every amount of this acquisition and its lines.
  final int amountScale;
  final int? subtotalAmount;
  final int? taxAmount;
  final int? feesAmount;
  final int? totalAmount;

  /// manual | document | to_buy | legacy_fields | engine
  final String origin;
  final String? sourceRef;

  /// confirmed | to_review | proposed
  final String reviewState;
  final String? duplicateOfId;
  final String createdAt;
  final String updatedAt;
  const AcquisitionRow({
    required this.id,
    required this.inventoryId,
    this.acquiredOn,
    this.supplier,
    this.reference,
    required this.currency,
    required this.amountScale,
    this.subtotalAmount,
    this.taxAmount,
    this.feesAmount,
    this.totalAmount,
    required this.origin,
    this.sourceRef,
    required this.reviewState,
    this.duplicateOfId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['inventory_id'] = Variable<String>(inventoryId);
    if (!nullToAbsent || acquiredOn != null) {
      map['acquired_on'] = Variable<String>(acquiredOn);
    }
    if (!nullToAbsent || supplier != null) {
      map['supplier'] = Variable<String>(supplier);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['currency'] = Variable<String>(currency);
    map['amount_scale'] = Variable<int>(amountScale);
    if (!nullToAbsent || subtotalAmount != null) {
      map['subtotal_amount'] = Variable<int>(subtotalAmount);
    }
    if (!nullToAbsent || taxAmount != null) {
      map['tax_amount'] = Variable<int>(taxAmount);
    }
    if (!nullToAbsent || feesAmount != null) {
      map['fees_amount'] = Variable<int>(feesAmount);
    }
    if (!nullToAbsent || totalAmount != null) {
      map['total_amount'] = Variable<int>(totalAmount);
    }
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || sourceRef != null) {
      map['source_ref'] = Variable<String>(sourceRef);
    }
    map['review_state'] = Variable<String>(reviewState);
    if (!nullToAbsent || duplicateOfId != null) {
      map['duplicate_of_id'] = Variable<String>(duplicateOfId);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  AcquisitionsCompanion toCompanion(bool nullToAbsent) {
    return AcquisitionsCompanion(
      id: Value(id),
      inventoryId: Value(inventoryId),
      acquiredOn: acquiredOn == null && nullToAbsent
          ? const Value.absent()
          : Value(acquiredOn),
      supplier: supplier == null && nullToAbsent
          ? const Value.absent()
          : Value(supplier),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      currency: Value(currency),
      amountScale: Value(amountScale),
      subtotalAmount: subtotalAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(subtotalAmount),
      taxAmount: taxAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(taxAmount),
      feesAmount: feesAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(feesAmount),
      totalAmount: totalAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(totalAmount),
      origin: Value(origin),
      sourceRef: sourceRef == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRef),
      reviewState: Value(reviewState),
      duplicateOfId: duplicateOfId == null && nullToAbsent
          ? const Value.absent()
          : Value(duplicateOfId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AcquisitionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AcquisitionRow(
      id: serializer.fromJson<String>(json['id']),
      inventoryId: serializer.fromJson<String>(json['inventoryId']),
      acquiredOn: serializer.fromJson<String?>(json['acquiredOn']),
      supplier: serializer.fromJson<String?>(json['supplier']),
      reference: serializer.fromJson<String?>(json['reference']),
      currency: serializer.fromJson<String>(json['currency']),
      amountScale: serializer.fromJson<int>(json['amountScale']),
      subtotalAmount: serializer.fromJson<int?>(json['subtotalAmount']),
      taxAmount: serializer.fromJson<int?>(json['taxAmount']),
      feesAmount: serializer.fromJson<int?>(json['feesAmount']),
      totalAmount: serializer.fromJson<int?>(json['totalAmount']),
      origin: serializer.fromJson<String>(json['origin']),
      sourceRef: serializer.fromJson<String?>(json['sourceRef']),
      reviewState: serializer.fromJson<String>(json['reviewState']),
      duplicateOfId: serializer.fromJson<String?>(json['duplicateOfId']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'inventoryId': serializer.toJson<String>(inventoryId),
      'acquiredOn': serializer.toJson<String?>(acquiredOn),
      'supplier': serializer.toJson<String?>(supplier),
      'reference': serializer.toJson<String?>(reference),
      'currency': serializer.toJson<String>(currency),
      'amountScale': serializer.toJson<int>(amountScale),
      'subtotalAmount': serializer.toJson<int?>(subtotalAmount),
      'taxAmount': serializer.toJson<int?>(taxAmount),
      'feesAmount': serializer.toJson<int?>(feesAmount),
      'totalAmount': serializer.toJson<int?>(totalAmount),
      'origin': serializer.toJson<String>(origin),
      'sourceRef': serializer.toJson<String?>(sourceRef),
      'reviewState': serializer.toJson<String>(reviewState),
      'duplicateOfId': serializer.toJson<String?>(duplicateOfId),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  AcquisitionRow copyWith({
    String? id,
    String? inventoryId,
    Value<String?> acquiredOn = const Value.absent(),
    Value<String?> supplier = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    String? currency,
    int? amountScale,
    Value<int?> subtotalAmount = const Value.absent(),
    Value<int?> taxAmount = const Value.absent(),
    Value<int?> feesAmount = const Value.absent(),
    Value<int?> totalAmount = const Value.absent(),
    String? origin,
    Value<String?> sourceRef = const Value.absent(),
    String? reviewState,
    Value<String?> duplicateOfId = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => AcquisitionRow(
    id: id ?? this.id,
    inventoryId: inventoryId ?? this.inventoryId,
    acquiredOn: acquiredOn.present ? acquiredOn.value : this.acquiredOn,
    supplier: supplier.present ? supplier.value : this.supplier,
    reference: reference.present ? reference.value : this.reference,
    currency: currency ?? this.currency,
    amountScale: amountScale ?? this.amountScale,
    subtotalAmount: subtotalAmount.present
        ? subtotalAmount.value
        : this.subtotalAmount,
    taxAmount: taxAmount.present ? taxAmount.value : this.taxAmount,
    feesAmount: feesAmount.present ? feesAmount.value : this.feesAmount,
    totalAmount: totalAmount.present ? totalAmount.value : this.totalAmount,
    origin: origin ?? this.origin,
    sourceRef: sourceRef.present ? sourceRef.value : this.sourceRef,
    reviewState: reviewState ?? this.reviewState,
    duplicateOfId: duplicateOfId.present
        ? duplicateOfId.value
        : this.duplicateOfId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AcquisitionRow copyWithCompanion(AcquisitionsCompanion data) {
    return AcquisitionRow(
      id: data.id.present ? data.id.value : this.id,
      inventoryId: data.inventoryId.present
          ? data.inventoryId.value
          : this.inventoryId,
      acquiredOn: data.acquiredOn.present
          ? data.acquiredOn.value
          : this.acquiredOn,
      supplier: data.supplier.present ? data.supplier.value : this.supplier,
      reference: data.reference.present ? data.reference.value : this.reference,
      currency: data.currency.present ? data.currency.value : this.currency,
      amountScale: data.amountScale.present
          ? data.amountScale.value
          : this.amountScale,
      subtotalAmount: data.subtotalAmount.present
          ? data.subtotalAmount.value
          : this.subtotalAmount,
      taxAmount: data.taxAmount.present ? data.taxAmount.value : this.taxAmount,
      feesAmount: data.feesAmount.present
          ? data.feesAmount.value
          : this.feesAmount,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      origin: data.origin.present ? data.origin.value : this.origin,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      reviewState: data.reviewState.present
          ? data.reviewState.value
          : this.reviewState,
      duplicateOfId: data.duplicateOfId.present
          ? data.duplicateOfId.value
          : this.duplicateOfId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AcquisitionRow(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('acquiredOn: $acquiredOn, ')
          ..write('supplier: $supplier, ')
          ..write('reference: $reference, ')
          ..write('currency: $currency, ')
          ..write('amountScale: $amountScale, ')
          ..write('subtotalAmount: $subtotalAmount, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('feesAmount: $feesAmount, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('origin: $origin, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('reviewState: $reviewState, ')
          ..write('duplicateOfId: $duplicateOfId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    inventoryId,
    acquiredOn,
    supplier,
    reference,
    currency,
    amountScale,
    subtotalAmount,
    taxAmount,
    feesAmount,
    totalAmount,
    origin,
    sourceRef,
    reviewState,
    duplicateOfId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AcquisitionRow &&
          other.id == this.id &&
          other.inventoryId == this.inventoryId &&
          other.acquiredOn == this.acquiredOn &&
          other.supplier == this.supplier &&
          other.reference == this.reference &&
          other.currency == this.currency &&
          other.amountScale == this.amountScale &&
          other.subtotalAmount == this.subtotalAmount &&
          other.taxAmount == this.taxAmount &&
          other.feesAmount == this.feesAmount &&
          other.totalAmount == this.totalAmount &&
          other.origin == this.origin &&
          other.sourceRef == this.sourceRef &&
          other.reviewState == this.reviewState &&
          other.duplicateOfId == this.duplicateOfId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AcquisitionsCompanion extends UpdateCompanion<AcquisitionRow> {
  final Value<String> id;
  final Value<String> inventoryId;
  final Value<String?> acquiredOn;
  final Value<String?> supplier;
  final Value<String?> reference;
  final Value<String> currency;
  final Value<int> amountScale;
  final Value<int?> subtotalAmount;
  final Value<int?> taxAmount;
  final Value<int?> feesAmount;
  final Value<int?> totalAmount;
  final Value<String> origin;
  final Value<String?> sourceRef;
  final Value<String> reviewState;
  final Value<String?> duplicateOfId;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const AcquisitionsCompanion({
    this.id = const Value.absent(),
    this.inventoryId = const Value.absent(),
    this.acquiredOn = const Value.absent(),
    this.supplier = const Value.absent(),
    this.reference = const Value.absent(),
    this.currency = const Value.absent(),
    this.amountScale = const Value.absent(),
    this.subtotalAmount = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.feesAmount = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.origin = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.reviewState = const Value.absent(),
    this.duplicateOfId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AcquisitionsCompanion.insert({
    required String id,
    required String inventoryId,
    this.acquiredOn = const Value.absent(),
    this.supplier = const Value.absent(),
    this.reference = const Value.absent(),
    this.currency = const Value.absent(),
    this.amountScale = const Value.absent(),
    this.subtotalAmount = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.feesAmount = const Value.absent(),
    this.totalAmount = const Value.absent(),
    required String origin,
    this.sourceRef = const Value.absent(),
    this.reviewState = const Value.absent(),
    this.duplicateOfId = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       inventoryId = Value(inventoryId),
       origin = Value(origin),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AcquisitionRow> custom({
    Expression<String>? id,
    Expression<String>? inventoryId,
    Expression<String>? acquiredOn,
    Expression<String>? supplier,
    Expression<String>? reference,
    Expression<String>? currency,
    Expression<int>? amountScale,
    Expression<int>? subtotalAmount,
    Expression<int>? taxAmount,
    Expression<int>? feesAmount,
    Expression<int>? totalAmount,
    Expression<String>? origin,
    Expression<String>? sourceRef,
    Expression<String>? reviewState,
    Expression<String>? duplicateOfId,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryId != null) 'inventory_id': inventoryId,
      if (acquiredOn != null) 'acquired_on': acquiredOn,
      if (supplier != null) 'supplier': supplier,
      if (reference != null) 'reference': reference,
      if (currency != null) 'currency': currency,
      if (amountScale != null) 'amount_scale': amountScale,
      if (subtotalAmount != null) 'subtotal_amount': subtotalAmount,
      if (taxAmount != null) 'tax_amount': taxAmount,
      if (feesAmount != null) 'fees_amount': feesAmount,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (origin != null) 'origin': origin,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (reviewState != null) 'review_state': reviewState,
      if (duplicateOfId != null) 'duplicate_of_id': duplicateOfId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AcquisitionsCompanion copyWith({
    Value<String>? id,
    Value<String>? inventoryId,
    Value<String?>? acquiredOn,
    Value<String?>? supplier,
    Value<String?>? reference,
    Value<String>? currency,
    Value<int>? amountScale,
    Value<int?>? subtotalAmount,
    Value<int?>? taxAmount,
    Value<int?>? feesAmount,
    Value<int?>? totalAmount,
    Value<String>? origin,
    Value<String?>? sourceRef,
    Value<String>? reviewState,
    Value<String?>? duplicateOfId,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return AcquisitionsCompanion(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      acquiredOn: acquiredOn ?? this.acquiredOn,
      supplier: supplier ?? this.supplier,
      reference: reference ?? this.reference,
      currency: currency ?? this.currency,
      amountScale: amountScale ?? this.amountScale,
      subtotalAmount: subtotalAmount ?? this.subtotalAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      feesAmount: feesAmount ?? this.feesAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      origin: origin ?? this.origin,
      sourceRef: sourceRef ?? this.sourceRef,
      reviewState: reviewState ?? this.reviewState,
      duplicateOfId: duplicateOfId ?? this.duplicateOfId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (inventoryId.present) {
      map['inventory_id'] = Variable<String>(inventoryId.value);
    }
    if (acquiredOn.present) {
      map['acquired_on'] = Variable<String>(acquiredOn.value);
    }
    if (supplier.present) {
      map['supplier'] = Variable<String>(supplier.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (amountScale.present) {
      map['amount_scale'] = Variable<int>(amountScale.value);
    }
    if (subtotalAmount.present) {
      map['subtotal_amount'] = Variable<int>(subtotalAmount.value);
    }
    if (taxAmount.present) {
      map['tax_amount'] = Variable<int>(taxAmount.value);
    }
    if (feesAmount.present) {
      map['fees_amount'] = Variable<int>(feesAmount.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<int>(totalAmount.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (reviewState.present) {
      map['review_state'] = Variable<String>(reviewState.value);
    }
    if (duplicateOfId.present) {
      map['duplicate_of_id'] = Variable<String>(duplicateOfId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AcquisitionsCompanion(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('acquiredOn: $acquiredOn, ')
          ..write('supplier: $supplier, ')
          ..write('reference: $reference, ')
          ..write('currency: $currency, ')
          ..write('amountScale: $amountScale, ')
          ..write('subtotalAmount: $subtotalAmount, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('feesAmount: $feesAmount, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('origin: $origin, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('reviewState: $reviewState, ')
          ..write('duplicateOfId: $duplicateOfId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentLinksTable extends DocumentLinks
    with TableInfo<$DocumentLinksTable, DocumentLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryIdMeta = const VerificationMeta(
    'inventoryId',
  );
  @override
  late final GeneratedColumn<String> inventoryId = GeneratedColumn<String>(
    'inventory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
    'node_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acquisitionIdMeta = const VerificationMeta(
    'acquisitionId',
  );
  @override
  late final GeneratedColumn<String> acquisitionId = GeneratedColumn<String>(
    'acquisition_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortIndexMeta = const VerificationMeta(
    'sortIndex',
  );
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
    'sort_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryId,
    documentId,
    nodeId,
    acquisitionId,
    sortIndex,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('inventory_id')) {
      context.handle(
        _inventoryIdMeta,
        inventoryId.isAcceptableOrUnknown(
          data['inventory_id']!,
          _inventoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryIdMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('node_id')) {
      context.handle(
        _nodeIdMeta,
        nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta),
      );
    }
    if (data.containsKey('acquisition_id')) {
      context.handle(
        _acquisitionIdMeta,
        acquisitionId.isAcceptableOrUnknown(
          data['acquisition_id']!,
          _acquisitionIdMeta,
        ),
      );
    }
    if (data.containsKey('sort_index')) {
      context.handle(
        _sortIndexMeta,
        sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentLinkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      inventoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      nodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_id'],
      ),
      acquisitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acquisition_id'],
      ),
      sortIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_index'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DocumentLinksTable createAlias(String alias) {
    return $DocumentLinksTable(attachedDatabase, alias);
  }
}

class DocumentLinkRow extends DataClass implements Insertable<DocumentLinkRow> {
  final String id;
  final String inventoryId;
  final String documentId;
  final String? nodeId;
  final String? acquisitionId;
  final int sortIndex;
  final String createdAt;
  const DocumentLinkRow({
    required this.id,
    required this.inventoryId,
    required this.documentId,
    this.nodeId,
    this.acquisitionId,
    required this.sortIndex,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['inventory_id'] = Variable<String>(inventoryId);
    map['document_id'] = Variable<String>(documentId);
    if (!nullToAbsent || nodeId != null) {
      map['node_id'] = Variable<String>(nodeId);
    }
    if (!nullToAbsent || acquisitionId != null) {
      map['acquisition_id'] = Variable<String>(acquisitionId);
    }
    map['sort_index'] = Variable<int>(sortIndex);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  DocumentLinksCompanion toCompanion(bool nullToAbsent) {
    return DocumentLinksCompanion(
      id: Value(id),
      inventoryId: Value(inventoryId),
      documentId: Value(documentId),
      nodeId: nodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(nodeId),
      acquisitionId: acquisitionId == null && nullToAbsent
          ? const Value.absent()
          : Value(acquisitionId),
      sortIndex: Value(sortIndex),
      createdAt: Value(createdAt),
    );
  }

  factory DocumentLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentLinkRow(
      id: serializer.fromJson<String>(json['id']),
      inventoryId: serializer.fromJson<String>(json['inventoryId']),
      documentId: serializer.fromJson<String>(json['documentId']),
      nodeId: serializer.fromJson<String?>(json['nodeId']),
      acquisitionId: serializer.fromJson<String?>(json['acquisitionId']),
      sortIndex: serializer.fromJson<int>(json['sortIndex']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'inventoryId': serializer.toJson<String>(inventoryId),
      'documentId': serializer.toJson<String>(documentId),
      'nodeId': serializer.toJson<String?>(nodeId),
      'acquisitionId': serializer.toJson<String?>(acquisitionId),
      'sortIndex': serializer.toJson<int>(sortIndex),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  DocumentLinkRow copyWith({
    String? id,
    String? inventoryId,
    String? documentId,
    Value<String?> nodeId = const Value.absent(),
    Value<String?> acquisitionId = const Value.absent(),
    int? sortIndex,
    String? createdAt,
  }) => DocumentLinkRow(
    id: id ?? this.id,
    inventoryId: inventoryId ?? this.inventoryId,
    documentId: documentId ?? this.documentId,
    nodeId: nodeId.present ? nodeId.value : this.nodeId,
    acquisitionId: acquisitionId.present
        ? acquisitionId.value
        : this.acquisitionId,
    sortIndex: sortIndex ?? this.sortIndex,
    createdAt: createdAt ?? this.createdAt,
  );
  DocumentLinkRow copyWithCompanion(DocumentLinksCompanion data) {
    return DocumentLinkRow(
      id: data.id.present ? data.id.value : this.id,
      inventoryId: data.inventoryId.present
          ? data.inventoryId.value
          : this.inventoryId,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      acquisitionId: data.acquisitionId.present
          ? data.acquisitionId.value
          : this.acquisitionId,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentLinkRow(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('documentId: $documentId, ')
          ..write('nodeId: $nodeId, ')
          ..write('acquisitionId: $acquisitionId, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    inventoryId,
    documentId,
    nodeId,
    acquisitionId,
    sortIndex,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentLinkRow &&
          other.id == this.id &&
          other.inventoryId == this.inventoryId &&
          other.documentId == this.documentId &&
          other.nodeId == this.nodeId &&
          other.acquisitionId == this.acquisitionId &&
          other.sortIndex == this.sortIndex &&
          other.createdAt == this.createdAt);
}

class DocumentLinksCompanion extends UpdateCompanion<DocumentLinkRow> {
  final Value<String> id;
  final Value<String> inventoryId;
  final Value<String> documentId;
  final Value<String?> nodeId;
  final Value<String?> acquisitionId;
  final Value<int> sortIndex;
  final Value<String> createdAt;
  final Value<int> rowid;
  const DocumentLinksCompanion({
    this.id = const Value.absent(),
    this.inventoryId = const Value.absent(),
    this.documentId = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.acquisitionId = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentLinksCompanion.insert({
    required String id,
    required String inventoryId,
    required String documentId,
    this.nodeId = const Value.absent(),
    this.acquisitionId = const Value.absent(),
    this.sortIndex = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       inventoryId = Value(inventoryId),
       documentId = Value(documentId),
       createdAt = Value(createdAt);
  static Insertable<DocumentLinkRow> custom({
    Expression<String>? id,
    Expression<String>? inventoryId,
    Expression<String>? documentId,
    Expression<String>? nodeId,
    Expression<String>? acquisitionId,
    Expression<int>? sortIndex,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryId != null) 'inventory_id': inventoryId,
      if (documentId != null) 'document_id': documentId,
      if (nodeId != null) 'node_id': nodeId,
      if (acquisitionId != null) 'acquisition_id': acquisitionId,
      if (sortIndex != null) 'sort_index': sortIndex,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? inventoryId,
    Value<String>? documentId,
    Value<String?>? nodeId,
    Value<String?>? acquisitionId,
    Value<int>? sortIndex,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return DocumentLinksCompanion(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      documentId: documentId ?? this.documentId,
      nodeId: nodeId ?? this.nodeId,
      acquisitionId: acquisitionId ?? this.acquisitionId,
      sortIndex: sortIndex ?? this.sortIndex,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (inventoryId.present) {
      map['inventory_id'] = Variable<String>(inventoryId.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (acquisitionId.present) {
      map['acquisition_id'] = Variable<String>(acquisitionId.value);
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentLinksCompanion(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('documentId: $documentId, ')
          ..write('nodeId: $nodeId, ')
          ..write('acquisitionId: $acquisitionId, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AcquisitionLinesTable extends AcquisitionLines
    with TableInfo<$AcquisitionLinesTable, AcquisitionLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AcquisitionLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryIdMeta = const VerificationMeta(
    'inventoryId',
  );
  @override
  late final GeneratedColumn<String> inventoryId = GeneratedColumn<String>(
    'inventory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _acquisitionIdMeta = const VerificationMeta(
    'acquisitionId',
  );
  @override
  late final GeneratedColumn<String> acquisitionId = GeneratedColumn<String>(
    'acquisition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectNodeIdMeta = const VerificationMeta(
    'subjectNodeId',
  );
  @override
  late final GeneratedColumn<String> subjectNodeId = GeneratedColumn<String>(
    'subject_node_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityValueMeta = const VerificationMeta(
    'quantityValue',
  );
  @override
  late final GeneratedColumn<int> quantityValue = GeneratedColumn<int>(
    'quantity_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityScaleMeta = const VerificationMeta(
    'quantityScale',
  );
  @override
  late final GeneratedColumn<int> quantityScale = GeneratedColumn<int>(
    'quantity_scale',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityUnitMeta = const VerificationMeta(
    'quantityUnit',
  );
  @override
  late final GeneratedColumn<String> quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitAmountMeta = const VerificationMeta(
    'unitAmount',
  );
  @override
  late final GeneratedColumn<int> unitAmount = GeneratedColumn<int>(
    'unit_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lineAmountMeta = const VerificationMeta(
    'lineAmount',
  );
  @override
  late final GeneratedColumn<int> lineAmount = GeneratedColumn<int>(
    'line_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lineTaxMeta = const VerificationMeta(
    'lineTax',
  );
  @override
  late final GeneratedColumn<int> lineTax = GeneratedColumn<int>(
    'line_tax',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortIndexMeta = const VerificationMeta(
    'sortIndex',
  );
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
    'sort_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryId,
    acquisitionId,
    subjectNodeId,
    description,
    reference,
    quantityValue,
    quantityScale,
    quantityUnit,
    unitAmount,
    lineAmount,
    lineTax,
    sortIndex,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'acquisition_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<AcquisitionLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('inventory_id')) {
      context.handle(
        _inventoryIdMeta,
        inventoryId.isAcceptableOrUnknown(
          data['inventory_id']!,
          _inventoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryIdMeta);
    }
    if (data.containsKey('acquisition_id')) {
      context.handle(
        _acquisitionIdMeta,
        acquisitionId.isAcceptableOrUnknown(
          data['acquisition_id']!,
          _acquisitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_acquisitionIdMeta);
    }
    if (data.containsKey('subject_node_id')) {
      context.handle(
        _subjectNodeIdMeta,
        subjectNodeId.isAcceptableOrUnknown(
          data['subject_node_id']!,
          _subjectNodeIdMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('quantity_value')) {
      context.handle(
        _quantityValueMeta,
        quantityValue.isAcceptableOrUnknown(
          data['quantity_value']!,
          _quantityValueMeta,
        ),
      );
    }
    if (data.containsKey('quantity_scale')) {
      context.handle(
        _quantityScaleMeta,
        quantityScale.isAcceptableOrUnknown(
          data['quantity_scale']!,
          _quantityScaleMeta,
        ),
      );
    }
    if (data.containsKey('quantity_unit')) {
      context.handle(
        _quantityUnitMeta,
        quantityUnit.isAcceptableOrUnknown(
          data['quantity_unit']!,
          _quantityUnitMeta,
        ),
      );
    }
    if (data.containsKey('unit_amount')) {
      context.handle(
        _unitAmountMeta,
        unitAmount.isAcceptableOrUnknown(data['unit_amount']!, _unitAmountMeta),
      );
    }
    if (data.containsKey('line_amount')) {
      context.handle(
        _lineAmountMeta,
        lineAmount.isAcceptableOrUnknown(data['line_amount']!, _lineAmountMeta),
      );
    }
    if (data.containsKey('line_tax')) {
      context.handle(
        _lineTaxMeta,
        lineTax.isAcceptableOrUnknown(data['line_tax']!, _lineTaxMeta),
      );
    }
    if (data.containsKey('sort_index')) {
      context.handle(
        _sortIndexMeta,
        sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {inventoryId, id},
    {acquisitionId, id},
  ];
  @override
  AcquisitionLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AcquisitionLineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      inventoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_id'],
      )!,
      acquisitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acquisition_id'],
      )!,
      subjectNodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_node_id'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      quantityValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_value'],
      ),
      quantityScale: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_scale'],
      ),
      quantityUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_unit'],
      ),
      unitAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_amount'],
      ),
      lineAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_amount'],
      ),
      lineTax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_tax'],
      ),
      sortIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_index'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AcquisitionLinesTable createAlias(String alias) {
    return $AcquisitionLinesTable(attachedDatabase, alias);
  }
}

class AcquisitionLineRow extends DataClass
    implements Insertable<AcquisitionLineRow> {
  final String id;
  final String inventoryId;
  final String acquisitionId;

  /// Good or Analyse element; null for an unattributed line.
  final String? subjectNodeId;
  final String? description;
  final String? reference;
  final int? quantityValue;
  final int? quantityScale;
  final String? quantityUnit;

  /// In the acquisition's currency and scale.
  final int? unitAmount;
  final int? lineAmount;
  final int? lineTax;
  final int sortIndex;
  final String createdAt;
  final String updatedAt;
  const AcquisitionLineRow({
    required this.id,
    required this.inventoryId,
    required this.acquisitionId,
    this.subjectNodeId,
    this.description,
    this.reference,
    this.quantityValue,
    this.quantityScale,
    this.quantityUnit,
    this.unitAmount,
    this.lineAmount,
    this.lineTax,
    required this.sortIndex,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['inventory_id'] = Variable<String>(inventoryId);
    map['acquisition_id'] = Variable<String>(acquisitionId);
    if (!nullToAbsent || subjectNodeId != null) {
      map['subject_node_id'] = Variable<String>(subjectNodeId);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || quantityValue != null) {
      map['quantity_value'] = Variable<int>(quantityValue);
    }
    if (!nullToAbsent || quantityScale != null) {
      map['quantity_scale'] = Variable<int>(quantityScale);
    }
    if (!nullToAbsent || quantityUnit != null) {
      map['quantity_unit'] = Variable<String>(quantityUnit);
    }
    if (!nullToAbsent || unitAmount != null) {
      map['unit_amount'] = Variable<int>(unitAmount);
    }
    if (!nullToAbsent || lineAmount != null) {
      map['line_amount'] = Variable<int>(lineAmount);
    }
    if (!nullToAbsent || lineTax != null) {
      map['line_tax'] = Variable<int>(lineTax);
    }
    map['sort_index'] = Variable<int>(sortIndex);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  AcquisitionLinesCompanion toCompanion(bool nullToAbsent) {
    return AcquisitionLinesCompanion(
      id: Value(id),
      inventoryId: Value(inventoryId),
      acquisitionId: Value(acquisitionId),
      subjectNodeId: subjectNodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectNodeId),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      quantityValue: quantityValue == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityValue),
      quantityScale: quantityScale == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityScale),
      quantityUnit: quantityUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityUnit),
      unitAmount: unitAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(unitAmount),
      lineAmount: lineAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(lineAmount),
      lineTax: lineTax == null && nullToAbsent
          ? const Value.absent()
          : Value(lineTax),
      sortIndex: Value(sortIndex),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AcquisitionLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AcquisitionLineRow(
      id: serializer.fromJson<String>(json['id']),
      inventoryId: serializer.fromJson<String>(json['inventoryId']),
      acquisitionId: serializer.fromJson<String>(json['acquisitionId']),
      subjectNodeId: serializer.fromJson<String?>(json['subjectNodeId']),
      description: serializer.fromJson<String?>(json['description']),
      reference: serializer.fromJson<String?>(json['reference']),
      quantityValue: serializer.fromJson<int?>(json['quantityValue']),
      quantityScale: serializer.fromJson<int?>(json['quantityScale']),
      quantityUnit: serializer.fromJson<String?>(json['quantityUnit']),
      unitAmount: serializer.fromJson<int?>(json['unitAmount']),
      lineAmount: serializer.fromJson<int?>(json['lineAmount']),
      lineTax: serializer.fromJson<int?>(json['lineTax']),
      sortIndex: serializer.fromJson<int>(json['sortIndex']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'inventoryId': serializer.toJson<String>(inventoryId),
      'acquisitionId': serializer.toJson<String>(acquisitionId),
      'subjectNodeId': serializer.toJson<String?>(subjectNodeId),
      'description': serializer.toJson<String?>(description),
      'reference': serializer.toJson<String?>(reference),
      'quantityValue': serializer.toJson<int?>(quantityValue),
      'quantityScale': serializer.toJson<int?>(quantityScale),
      'quantityUnit': serializer.toJson<String?>(quantityUnit),
      'unitAmount': serializer.toJson<int?>(unitAmount),
      'lineAmount': serializer.toJson<int?>(lineAmount),
      'lineTax': serializer.toJson<int?>(lineTax),
      'sortIndex': serializer.toJson<int>(sortIndex),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  AcquisitionLineRow copyWith({
    String? id,
    String? inventoryId,
    String? acquisitionId,
    Value<String?> subjectNodeId = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    Value<int?> quantityValue = const Value.absent(),
    Value<int?> quantityScale = const Value.absent(),
    Value<String?> quantityUnit = const Value.absent(),
    Value<int?> unitAmount = const Value.absent(),
    Value<int?> lineAmount = const Value.absent(),
    Value<int?> lineTax = const Value.absent(),
    int? sortIndex,
    String? createdAt,
    String? updatedAt,
  }) => AcquisitionLineRow(
    id: id ?? this.id,
    inventoryId: inventoryId ?? this.inventoryId,
    acquisitionId: acquisitionId ?? this.acquisitionId,
    subjectNodeId: subjectNodeId.present
        ? subjectNodeId.value
        : this.subjectNodeId,
    description: description.present ? description.value : this.description,
    reference: reference.present ? reference.value : this.reference,
    quantityValue: quantityValue.present
        ? quantityValue.value
        : this.quantityValue,
    quantityScale: quantityScale.present
        ? quantityScale.value
        : this.quantityScale,
    quantityUnit: quantityUnit.present ? quantityUnit.value : this.quantityUnit,
    unitAmount: unitAmount.present ? unitAmount.value : this.unitAmount,
    lineAmount: lineAmount.present ? lineAmount.value : this.lineAmount,
    lineTax: lineTax.present ? lineTax.value : this.lineTax,
    sortIndex: sortIndex ?? this.sortIndex,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AcquisitionLineRow copyWithCompanion(AcquisitionLinesCompanion data) {
    return AcquisitionLineRow(
      id: data.id.present ? data.id.value : this.id,
      inventoryId: data.inventoryId.present
          ? data.inventoryId.value
          : this.inventoryId,
      acquisitionId: data.acquisitionId.present
          ? data.acquisitionId.value
          : this.acquisitionId,
      subjectNodeId: data.subjectNodeId.present
          ? data.subjectNodeId.value
          : this.subjectNodeId,
      description: data.description.present
          ? data.description.value
          : this.description,
      reference: data.reference.present ? data.reference.value : this.reference,
      quantityValue: data.quantityValue.present
          ? data.quantityValue.value
          : this.quantityValue,
      quantityScale: data.quantityScale.present
          ? data.quantityScale.value
          : this.quantityScale,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
      unitAmount: data.unitAmount.present
          ? data.unitAmount.value
          : this.unitAmount,
      lineAmount: data.lineAmount.present
          ? data.lineAmount.value
          : this.lineAmount,
      lineTax: data.lineTax.present ? data.lineTax.value : this.lineTax,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AcquisitionLineRow(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('acquisitionId: $acquisitionId, ')
          ..write('subjectNodeId: $subjectNodeId, ')
          ..write('description: $description, ')
          ..write('reference: $reference, ')
          ..write('quantityValue: $quantityValue, ')
          ..write('quantityScale: $quantityScale, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('unitAmount: $unitAmount, ')
          ..write('lineAmount: $lineAmount, ')
          ..write('lineTax: $lineTax, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    inventoryId,
    acquisitionId,
    subjectNodeId,
    description,
    reference,
    quantityValue,
    quantityScale,
    quantityUnit,
    unitAmount,
    lineAmount,
    lineTax,
    sortIndex,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AcquisitionLineRow &&
          other.id == this.id &&
          other.inventoryId == this.inventoryId &&
          other.acquisitionId == this.acquisitionId &&
          other.subjectNodeId == this.subjectNodeId &&
          other.description == this.description &&
          other.reference == this.reference &&
          other.quantityValue == this.quantityValue &&
          other.quantityScale == this.quantityScale &&
          other.quantityUnit == this.quantityUnit &&
          other.unitAmount == this.unitAmount &&
          other.lineAmount == this.lineAmount &&
          other.lineTax == this.lineTax &&
          other.sortIndex == this.sortIndex &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AcquisitionLinesCompanion extends UpdateCompanion<AcquisitionLineRow> {
  final Value<String> id;
  final Value<String> inventoryId;
  final Value<String> acquisitionId;
  final Value<String?> subjectNodeId;
  final Value<String?> description;
  final Value<String?> reference;
  final Value<int?> quantityValue;
  final Value<int?> quantityScale;
  final Value<String?> quantityUnit;
  final Value<int?> unitAmount;
  final Value<int?> lineAmount;
  final Value<int?> lineTax;
  final Value<int> sortIndex;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const AcquisitionLinesCompanion({
    this.id = const Value.absent(),
    this.inventoryId = const Value.absent(),
    this.acquisitionId = const Value.absent(),
    this.subjectNodeId = const Value.absent(),
    this.description = const Value.absent(),
    this.reference = const Value.absent(),
    this.quantityValue = const Value.absent(),
    this.quantityScale = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.unitAmount = const Value.absent(),
    this.lineAmount = const Value.absent(),
    this.lineTax = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AcquisitionLinesCompanion.insert({
    required String id,
    required String inventoryId,
    required String acquisitionId,
    this.subjectNodeId = const Value.absent(),
    this.description = const Value.absent(),
    this.reference = const Value.absent(),
    this.quantityValue = const Value.absent(),
    this.quantityScale = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.unitAmount = const Value.absent(),
    this.lineAmount = const Value.absent(),
    this.lineTax = const Value.absent(),
    this.sortIndex = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       inventoryId = Value(inventoryId),
       acquisitionId = Value(acquisitionId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AcquisitionLineRow> custom({
    Expression<String>? id,
    Expression<String>? inventoryId,
    Expression<String>? acquisitionId,
    Expression<String>? subjectNodeId,
    Expression<String>? description,
    Expression<String>? reference,
    Expression<int>? quantityValue,
    Expression<int>? quantityScale,
    Expression<String>? quantityUnit,
    Expression<int>? unitAmount,
    Expression<int>? lineAmount,
    Expression<int>? lineTax,
    Expression<int>? sortIndex,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryId != null) 'inventory_id': inventoryId,
      if (acquisitionId != null) 'acquisition_id': acquisitionId,
      if (subjectNodeId != null) 'subject_node_id': subjectNodeId,
      if (description != null) 'description': description,
      if (reference != null) 'reference': reference,
      if (quantityValue != null) 'quantity_value': quantityValue,
      if (quantityScale != null) 'quantity_scale': quantityScale,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
      if (unitAmount != null) 'unit_amount': unitAmount,
      if (lineAmount != null) 'line_amount': lineAmount,
      if (lineTax != null) 'line_tax': lineTax,
      if (sortIndex != null) 'sort_index': sortIndex,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AcquisitionLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? inventoryId,
    Value<String>? acquisitionId,
    Value<String?>? subjectNodeId,
    Value<String?>? description,
    Value<String?>? reference,
    Value<int?>? quantityValue,
    Value<int?>? quantityScale,
    Value<String?>? quantityUnit,
    Value<int?>? unitAmount,
    Value<int?>? lineAmount,
    Value<int?>? lineTax,
    Value<int>? sortIndex,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return AcquisitionLinesCompanion(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      acquisitionId: acquisitionId ?? this.acquisitionId,
      subjectNodeId: subjectNodeId ?? this.subjectNodeId,
      description: description ?? this.description,
      reference: reference ?? this.reference,
      quantityValue: quantityValue ?? this.quantityValue,
      quantityScale: quantityScale ?? this.quantityScale,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      unitAmount: unitAmount ?? this.unitAmount,
      lineAmount: lineAmount ?? this.lineAmount,
      lineTax: lineTax ?? this.lineTax,
      sortIndex: sortIndex ?? this.sortIndex,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (inventoryId.present) {
      map['inventory_id'] = Variable<String>(inventoryId.value);
    }
    if (acquisitionId.present) {
      map['acquisition_id'] = Variable<String>(acquisitionId.value);
    }
    if (subjectNodeId.present) {
      map['subject_node_id'] = Variable<String>(subjectNodeId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (quantityValue.present) {
      map['quantity_value'] = Variable<int>(quantityValue.value);
    }
    if (quantityScale.present) {
      map['quantity_scale'] = Variable<int>(quantityScale.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(quantityUnit.value);
    }
    if (unitAmount.present) {
      map['unit_amount'] = Variable<int>(unitAmount.value);
    }
    if (lineAmount.present) {
      map['line_amount'] = Variable<int>(lineAmount.value);
    }
    if (lineTax.present) {
      map['line_tax'] = Variable<int>(lineTax.value);
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AcquisitionLinesCompanion(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('acquisitionId: $acquisitionId, ')
          ..write('subjectNodeId: $subjectNodeId, ')
          ..write('description: $description, ')
          ..write('reference: $reference, ')
          ..write('quantityValue: $quantityValue, ')
          ..write('quantityScale: $quantityScale, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('unitAmount: $unitAmount, ')
          ..write('lineAmount: $lineAmount, ')
          ..write('lineTax: $lineTax, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AcquisitionFieldStatesTable extends AcquisitionFieldStates
    with TableInfo<$AcquisitionFieldStatesTable, AcquisitionFieldStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AcquisitionFieldStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryIdMeta = const VerificationMeta(
    'inventoryId',
  );
  @override
  late final GeneratedColumn<String> inventoryId = GeneratedColumn<String>(
    'inventory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _acquisitionIdMeta = const VerificationMeta(
    'acquisitionId',
  );
  @override
  late final GeneratedColumn<String> acquisitionId = GeneratedColumn<String>(
    'acquisition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineIdMeta = const VerificationMeta('lineId');
  @override
  late final GeneratedColumn<String> lineId = GeneratedColumn<String>(
    'line_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fieldMeta = const VerificationMeta('field');
  @override
  late final GeneratedColumn<String> field = GeneratedColumn<String>(
    'field',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _provenanceMeta = const VerificationMeta(
    'provenance',
  );
  @override
  late final GeneratedColumn<String> provenance = GeneratedColumn<String>(
    'provenance',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryId,
    acquisitionId,
    lineId,
    field,
    state,
    provenance,
    detail,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'acquisition_field_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<AcquisitionFieldStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('inventory_id')) {
      context.handle(
        _inventoryIdMeta,
        inventoryId.isAcceptableOrUnknown(
          data['inventory_id']!,
          _inventoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryIdMeta);
    }
    if (data.containsKey('acquisition_id')) {
      context.handle(
        _acquisitionIdMeta,
        acquisitionId.isAcceptableOrUnknown(
          data['acquisition_id']!,
          _acquisitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_acquisitionIdMeta);
    }
    if (data.containsKey('line_id')) {
      context.handle(
        _lineIdMeta,
        lineId.isAcceptableOrUnknown(data['line_id']!, _lineIdMeta),
      );
    }
    if (data.containsKey('field')) {
      context.handle(
        _fieldMeta,
        field.isAcceptableOrUnknown(data['field']!, _fieldMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('provenance')) {
      context.handle(
        _provenanceMeta,
        provenance.isAcceptableOrUnknown(data['provenance']!, _provenanceMeta),
      );
    } else if (isInserting) {
      context.missing(_provenanceMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AcquisitionFieldStateRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AcquisitionFieldStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      inventoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_id'],
      )!,
      acquisitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acquisition_id'],
      )!,
      lineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}line_id'],
      ),
      field: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      provenance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provenance'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
    );
  }

  @override
  $AcquisitionFieldStatesTable createAlias(String alias) {
    return $AcquisitionFieldStatesTable(attachedDatabase, alias);
  }
}

class AcquisitionFieldStateRow extends DataClass
    implements Insertable<AcquisitionFieldStateRow> {
  final String id;
  final String inventoryId;
  final String acquisitionId;
  final String? lineId;
  final String field;

  /// uncertain | user_corrected | proposed
  final String state;

  /// Same values as [Acquisitions.origin].
  final String provenance;

  /// JSON object (original value, reason) or null.
  final String? detail;
  const AcquisitionFieldStateRow({
    required this.id,
    required this.inventoryId,
    required this.acquisitionId,
    this.lineId,
    required this.field,
    required this.state,
    required this.provenance,
    this.detail,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['inventory_id'] = Variable<String>(inventoryId);
    map['acquisition_id'] = Variable<String>(acquisitionId);
    if (!nullToAbsent || lineId != null) {
      map['line_id'] = Variable<String>(lineId);
    }
    map['field'] = Variable<String>(field);
    map['state'] = Variable<String>(state);
    map['provenance'] = Variable<String>(provenance);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    return map;
  }

  AcquisitionFieldStatesCompanion toCompanion(bool nullToAbsent) {
    return AcquisitionFieldStatesCompanion(
      id: Value(id),
      inventoryId: Value(inventoryId),
      acquisitionId: Value(acquisitionId),
      lineId: lineId == null && nullToAbsent
          ? const Value.absent()
          : Value(lineId),
      field: Value(field),
      state: Value(state),
      provenance: Value(provenance),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
    );
  }

  factory AcquisitionFieldStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AcquisitionFieldStateRow(
      id: serializer.fromJson<String>(json['id']),
      inventoryId: serializer.fromJson<String>(json['inventoryId']),
      acquisitionId: serializer.fromJson<String>(json['acquisitionId']),
      lineId: serializer.fromJson<String?>(json['lineId']),
      field: serializer.fromJson<String>(json['field']),
      state: serializer.fromJson<String>(json['state']),
      provenance: serializer.fromJson<String>(json['provenance']),
      detail: serializer.fromJson<String?>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'inventoryId': serializer.toJson<String>(inventoryId),
      'acquisitionId': serializer.toJson<String>(acquisitionId),
      'lineId': serializer.toJson<String?>(lineId),
      'field': serializer.toJson<String>(field),
      'state': serializer.toJson<String>(state),
      'provenance': serializer.toJson<String>(provenance),
      'detail': serializer.toJson<String?>(detail),
    };
  }

  AcquisitionFieldStateRow copyWith({
    String? id,
    String? inventoryId,
    String? acquisitionId,
    Value<String?> lineId = const Value.absent(),
    String? field,
    String? state,
    String? provenance,
    Value<String?> detail = const Value.absent(),
  }) => AcquisitionFieldStateRow(
    id: id ?? this.id,
    inventoryId: inventoryId ?? this.inventoryId,
    acquisitionId: acquisitionId ?? this.acquisitionId,
    lineId: lineId.present ? lineId.value : this.lineId,
    field: field ?? this.field,
    state: state ?? this.state,
    provenance: provenance ?? this.provenance,
    detail: detail.present ? detail.value : this.detail,
  );
  AcquisitionFieldStateRow copyWithCompanion(
    AcquisitionFieldStatesCompanion data,
  ) {
    return AcquisitionFieldStateRow(
      id: data.id.present ? data.id.value : this.id,
      inventoryId: data.inventoryId.present
          ? data.inventoryId.value
          : this.inventoryId,
      acquisitionId: data.acquisitionId.present
          ? data.acquisitionId.value
          : this.acquisitionId,
      lineId: data.lineId.present ? data.lineId.value : this.lineId,
      field: data.field.present ? data.field.value : this.field,
      state: data.state.present ? data.state.value : this.state,
      provenance: data.provenance.present
          ? data.provenance.value
          : this.provenance,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AcquisitionFieldStateRow(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('acquisitionId: $acquisitionId, ')
          ..write('lineId: $lineId, ')
          ..write('field: $field, ')
          ..write('state: $state, ')
          ..write('provenance: $provenance, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    inventoryId,
    acquisitionId,
    lineId,
    field,
    state,
    provenance,
    detail,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AcquisitionFieldStateRow &&
          other.id == this.id &&
          other.inventoryId == this.inventoryId &&
          other.acquisitionId == this.acquisitionId &&
          other.lineId == this.lineId &&
          other.field == this.field &&
          other.state == this.state &&
          other.provenance == this.provenance &&
          other.detail == this.detail);
}

class AcquisitionFieldStatesCompanion
    extends UpdateCompanion<AcquisitionFieldStateRow> {
  final Value<String> id;
  final Value<String> inventoryId;
  final Value<String> acquisitionId;
  final Value<String?> lineId;
  final Value<String> field;
  final Value<String> state;
  final Value<String> provenance;
  final Value<String?> detail;
  final Value<int> rowid;
  const AcquisitionFieldStatesCompanion({
    this.id = const Value.absent(),
    this.inventoryId = const Value.absent(),
    this.acquisitionId = const Value.absent(),
    this.lineId = const Value.absent(),
    this.field = const Value.absent(),
    this.state = const Value.absent(),
    this.provenance = const Value.absent(),
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AcquisitionFieldStatesCompanion.insert({
    required String id,
    required String inventoryId,
    required String acquisitionId,
    this.lineId = const Value.absent(),
    required String field,
    required String state,
    required String provenance,
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       inventoryId = Value(inventoryId),
       acquisitionId = Value(acquisitionId),
       field = Value(field),
       state = Value(state),
       provenance = Value(provenance);
  static Insertable<AcquisitionFieldStateRow> custom({
    Expression<String>? id,
    Expression<String>? inventoryId,
    Expression<String>? acquisitionId,
    Expression<String>? lineId,
    Expression<String>? field,
    Expression<String>? state,
    Expression<String>? provenance,
    Expression<String>? detail,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryId != null) 'inventory_id': inventoryId,
      if (acquisitionId != null) 'acquisition_id': acquisitionId,
      if (lineId != null) 'line_id': lineId,
      if (field != null) 'field': field,
      if (state != null) 'state': state,
      if (provenance != null) 'provenance': provenance,
      if (detail != null) 'detail': detail,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AcquisitionFieldStatesCompanion copyWith({
    Value<String>? id,
    Value<String>? inventoryId,
    Value<String>? acquisitionId,
    Value<String?>? lineId,
    Value<String>? field,
    Value<String>? state,
    Value<String>? provenance,
    Value<String?>? detail,
    Value<int>? rowid,
  }) {
    return AcquisitionFieldStatesCompanion(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      acquisitionId: acquisitionId ?? this.acquisitionId,
      lineId: lineId ?? this.lineId,
      field: field ?? this.field,
      state: state ?? this.state,
      provenance: provenance ?? this.provenance,
      detail: detail ?? this.detail,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (inventoryId.present) {
      map['inventory_id'] = Variable<String>(inventoryId.value);
    }
    if (acquisitionId.present) {
      map['acquisition_id'] = Variable<String>(acquisitionId.value);
    }
    if (lineId.present) {
      map['line_id'] = Variable<String>(lineId.value);
    }
    if (field.present) {
      map['field'] = Variable<String>(field.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (provenance.present) {
      map['provenance'] = Variable<String>(provenance.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AcquisitionFieldStatesCompanion(')
          ..write('id: $id, ')
          ..write('inventoryId: $inventoryId, ')
          ..write('acquisitionId: $acquisitionId, ')
          ..write('lineId: $lineId, ')
          ..write('field: $field, ')
          ..write('state: $state, ')
          ..write('provenance: $provenance, ')
          ..write('detail: $detail, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$InventoryDatabase extends GeneratedDatabase {
  _$InventoryDatabase(QueryExecutor e) : super(e);
  $InventoryDatabaseManager get managers => $InventoryDatabaseManager(this);
  late final $InventoriesTable inventories = $InventoriesTable(this);
  late final $NodesTable nodes = $NodesTable(this);
  late final $InventoryActionsTable inventoryActions = $InventoryActionsTable(
    this,
  );
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $LocalVerificationEntriesTable localVerificationEntries =
      $LocalVerificationEntriesTable(this);
  late final $RestorationJournalEntriesTable restorationJournalEntries =
      $RestorationJournalEntriesTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $PurchaseEventsTable purchaseEvents = $PurchaseEventsTable(this);
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  late final $DocumentsTable documents = $DocumentsTable(this);
  late final $AcquisitionsTable acquisitions = $AcquisitionsTable(this);
  late final $DocumentLinksTable documentLinks = $DocumentLinksTable(this);
  late final $AcquisitionLinesTable acquisitionLines = $AcquisitionLinesTable(
    this,
  );
  late final $AcquisitionFieldStatesTable acquisitionFieldStates =
      $AcquisitionFieldStatesTable(this);
  late final Index nodesParentIdx = Index(
    'nodes_parent_idx',
    'CREATE INDEX nodes_parent_idx ON nodes (inventory_id, parent_id)',
  );
  late final Index nodesActiveNameIdx = Index(
    'nodes_active_name_idx',
    'CREATE INDEX nodes_active_name_idx ON nodes (inventory_id, status, name)',
  );
  late final Index actionsTargetIdx = Index(
    'actions_target_idx',
    'CREATE INDEX actions_target_idx ON actions (inventory_id, target_node_id)',
  );
  late final Index actionsOriginIdx = Index(
    'actions_origin_idx',
    'CREATE INDEX actions_origin_idx ON actions (inventory_id, target_node_id, origin)',
  );
  late final Index remindersEnabledIdx = Index(
    'reminders_enabled_idx',
    'CREATE INDEX reminders_enabled_idx ON reminders (inventory_id, enabled)',
  );
  late final Index remindersNodeIdx = Index(
    'reminders_node_idx',
    'CREATE INDEX reminders_node_idx ON reminders (inventory_id, node_id)',
  );
  late final Index remindersActionIdx = Index(
    'reminders_action_idx',
    'CREATE INDEX reminders_action_idx ON reminders (inventory_id, action_id)',
  );
  late final Index stockMovementsNodeIdx = Index(
    'stock_movements_node_idx',
    'CREATE INDEX stock_movements_node_idx ON stock_movements (inventory_id, node_id, created_at)',
  );
  late final Index purchaseEventsNeedIdx = Index(
    'purchase_events_need_idx',
    'CREATE INDEX purchase_events_need_idx ON purchase_events (inventory_id, need_node_id, created_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    inventories,
    nodes,
    inventoryActions,
    reminders,
    localVerificationEntries,
    restorationJournalEntries,
    stockMovements,
    purchaseEvents,
    appPreferences,
    documents,
    acquisitions,
    documentLinks,
    acquisitionLines,
    acquisitionFieldStates,
    nodesParentIdx,
    nodesActiveNameIdx,
    actionsTargetIdx,
    actionsOriginIdx,
    remindersEnabledIdx,
    remindersNodeIdx,
    remindersActionIdx,
    stockMovementsNodeIdx,
    purchaseEventsNeedIdx,
  ];
}

typedef $$InventoriesTableCreateCompanionBuilder =
    InventoriesCompanion Function({
      required String id,
      Value<int> singletonKey,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$InventoriesTableUpdateCompanionBuilder =
    InventoriesCompanion Function({
      Value<String> id,
      Value<int> singletonKey,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$InventoriesTableReferences
    extends BaseReferences<_$InventoryDatabase, $InventoriesTable, Inventory> {
  $$InventoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NodesTable, List<Node>> _nodesRefsTable(
    _$InventoryDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.nodes,
    aliasName: 'inventories__id__nodes__inventory_id',
  );

  $$NodesTableProcessedTableManager get nodesRefs {
    final manager = $$NodesTableTableManager(
      $_db,
      $_db.nodes,
    ).filter((f) => f.inventoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_nodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InventoryActionsTable, List<InventoryActionRow>>
  _inventoryActionsRefsTable(_$InventoryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inventoryActions,
        aliasName: 'inventories__id__actions__inventory_id',
      );

  $$InventoryActionsTableProcessedTableManager get inventoryActionsRefs {
    final manager = $$InventoryActionsTableTableManager(
      $_db,
      $_db.inventoryActions,
    ).filter((f) => f.inventoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inventoryActionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<ReminderRow>>
  _remindersRefsTable(_$InventoryDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'inventories__id__reminders__inventory_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.inventoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$InventoryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.stockMovements,
        aliasName: 'inventories__id__stock_movements__inventory_id',
      );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.inventoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PurchaseEventsTable, List<PurchaseEvent>>
  _purchaseEventsRefsTable(_$InventoryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.purchaseEvents,
        aliasName: 'inventories__id__purchase_events__inventory_id',
      );

  $$PurchaseEventsTableProcessedTableManager get purchaseEventsRefs {
    final manager = $$PurchaseEventsTableTableManager(
      $_db,
      $_db.purchaseEvents,
    ).filter((f) => f.inventoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_purchaseEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentsTable, List<DocumentRow>>
  _documentsRefsTable(_$InventoryDatabase db) => MultiTypedResultKey.fromTable(
    db.documents,
    aliasName: 'inventories__id__documents__inventory_id',
  );

  $$DocumentsTableProcessedTableManager get documentsRefs {
    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.inventoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AcquisitionsTable, List<AcquisitionRow>>
  _acquisitionsRefsTable(_$InventoryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.acquisitions,
        aliasName: 'inventories__id__acquisitions__inventory_id',
      );

  $$AcquisitionsTableProcessedTableManager get acquisitionsRefs {
    final manager = $$AcquisitionsTableTableManager(
      $_db,
      $_db.acquisitions,
    ).filter((f) => f.inventoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_acquisitionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentLinksTable, List<DocumentLinkRow>>
  _documentLinksRefsTable(_$InventoryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.documentLinks,
        aliasName: 'inventories__id__document_links__inventory_id',
      );

  $$DocumentLinksTableProcessedTableManager get documentLinksRefs {
    final manager = $$DocumentLinksTableTableManager(
      $_db,
      $_db.documentLinks,
    ).filter((f) => f.inventoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AcquisitionLinesTable, List<AcquisitionLineRow>>
  _acquisitionLinesRefsTable(_$InventoryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.acquisitionLines,
        aliasName: 'inventories__id__acquisition_lines__inventory_id',
      );

  $$AcquisitionLinesTableProcessedTableManager get acquisitionLinesRefs {
    final manager = $$AcquisitionLinesTableTableManager(
      $_db,
      $_db.acquisitionLines,
    ).filter((f) => f.inventoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _acquisitionLinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AcquisitionFieldStatesTable,
    List<AcquisitionFieldStateRow>
  >
  _acquisitionFieldStatesRefsTable(_$InventoryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.acquisitionFieldStates,
        aliasName: 'inventories__id__acquisition_field_states__inventory_id',
      );

  $$AcquisitionFieldStatesTableProcessedTableManager
  get acquisitionFieldStatesRefs {
    final manager = $$AcquisitionFieldStatesTableTableManager(
      $_db,
      $_db.acquisitionFieldStates,
    ).filter((f) => f.inventoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _acquisitionFieldStatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InventoriesTableFilterComposer
    extends Composer<_$InventoryDatabase, $InventoriesTable> {
  $$InventoriesTableFilterComposer({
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

  ColumnFilters<int> get singletonKey => $composableBuilder(
    column: $table.singletonKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> nodesRefs(
    Expression<bool> Function($$NodesTableFilterComposer f) f,
  ) {
    final $$NodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableFilterComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inventoryActionsRefs(
    Expression<bool> Function($$InventoryActionsTableFilterComposer f) f,
  ) {
    final $$InventoryActionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryActions,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryActionsTableFilterComposer(
            $db: $db,
            $table: $db.inventoryActions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> purchaseEventsRefs(
    Expression<bool> Function($$PurchaseEventsTableFilterComposer f) f,
  ) {
    final $$PurchaseEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseEvents,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseEventsTableFilterComposer(
            $db: $db,
            $table: $db.purchaseEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentsRefs(
    Expression<bool> Function($$DocumentsTableFilterComposer f) f,
  ) {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> acquisitionsRefs(
    Expression<bool> Function($$AcquisitionsTableFilterComposer f) f,
  ) {
    final $$AcquisitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acquisitions,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcquisitionsTableFilterComposer(
            $db: $db,
            $table: $db.acquisitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentLinksRefs(
    Expression<bool> Function($$DocumentLinksTableFilterComposer f) f,
  ) {
    final $$DocumentLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentLinks,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentLinksTableFilterComposer(
            $db: $db,
            $table: $db.documentLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> acquisitionLinesRefs(
    Expression<bool> Function($$AcquisitionLinesTableFilterComposer f) f,
  ) {
    final $$AcquisitionLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acquisitionLines,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcquisitionLinesTableFilterComposer(
            $db: $db,
            $table: $db.acquisitionLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> acquisitionFieldStatesRefs(
    Expression<bool> Function($$AcquisitionFieldStatesTableFilterComposer f) f,
  ) {
    final $$AcquisitionFieldStatesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.acquisitionFieldStates,
          getReferencedColumn: (t) => t.inventoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AcquisitionFieldStatesTableFilterComposer(
                $db: $db,
                $table: $db.acquisitionFieldStates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$InventoriesTableOrderingComposer
    extends Composer<_$InventoryDatabase, $InventoriesTable> {
  $$InventoriesTableOrderingComposer({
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

  ColumnOrderings<int> get singletonKey => $composableBuilder(
    column: $table.singletonKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InventoriesTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $InventoriesTable> {
  $$InventoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get singletonKey => $composableBuilder(
    column: $table.singletonKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> nodesRefs<T extends Object>(
    Expression<T> Function($$NodesTableAnnotationComposer a) f,
  ) {
    final $$NodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableAnnotationComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> inventoryActionsRefs<T extends Object>(
    Expression<T> Function($$InventoryActionsTableAnnotationComposer a) f,
  ) {
    final $$InventoryActionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryActions,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryActionsTableAnnotationComposer(
            $db: $db,
            $table: $db.inventoryActions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> purchaseEventsRefs<T extends Object>(
    Expression<T> Function($$PurchaseEventsTableAnnotationComposer a) f,
  ) {
    final $$PurchaseEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseEvents,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.purchaseEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentsRefs<T extends Object>(
    Expression<T> Function($$DocumentsTableAnnotationComposer a) f,
  ) {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> acquisitionsRefs<T extends Object>(
    Expression<T> Function($$AcquisitionsTableAnnotationComposer a) f,
  ) {
    final $$AcquisitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acquisitions,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcquisitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.acquisitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentLinksRefs<T extends Object>(
    Expression<T> Function($$DocumentLinksTableAnnotationComposer a) f,
  ) {
    final $$DocumentLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentLinks,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.documentLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> acquisitionLinesRefs<T extends Object>(
    Expression<T> Function($$AcquisitionLinesTableAnnotationComposer a) f,
  ) {
    final $$AcquisitionLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acquisitionLines,
      getReferencedColumn: (t) => t.inventoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcquisitionLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.acquisitionLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> acquisitionFieldStatesRefs<T extends Object>(
    Expression<T> Function($$AcquisitionFieldStatesTableAnnotationComposer a) f,
  ) {
    final $$AcquisitionFieldStatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.acquisitionFieldStates,
          getReferencedColumn: (t) => t.inventoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AcquisitionFieldStatesTableAnnotationComposer(
                $db: $db,
                $table: $db.acquisitionFieldStates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$InventoriesTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $InventoriesTable,
          Inventory,
          $$InventoriesTableFilterComposer,
          $$InventoriesTableOrderingComposer,
          $$InventoriesTableAnnotationComposer,
          $$InventoriesTableCreateCompanionBuilder,
          $$InventoriesTableUpdateCompanionBuilder,
          (Inventory, $$InventoriesTableReferences),
          Inventory,
          PrefetchHooks Function({
            bool nodesRefs,
            bool inventoryActionsRefs,
            bool remindersRefs,
            bool stockMovementsRefs,
            bool purchaseEventsRefs,
            bool documentsRefs,
            bool acquisitionsRefs,
            bool documentLinksRefs,
            bool acquisitionLinesRefs,
            bool acquisitionFieldStatesRefs,
          })
        > {
  $$InventoriesTableTableManager(
    _$InventoryDatabase db,
    $InventoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> singletonKey = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoriesCompanion(
                id: id,
                singletonKey: singletonKey,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> singletonKey = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => InventoriesCompanion.insert(
                id: id,
                singletonKey: singletonKey,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InventoriesTable, Inventory>(table),
                  $$InventoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                nodesRefs = false,
                inventoryActionsRefs = false,
                remindersRefs = false,
                stockMovementsRefs = false,
                purchaseEventsRefs = false,
                documentsRefs = false,
                acquisitionsRefs = false,
                documentLinksRefs = false,
                acquisitionLinesRefs = false,
                acquisitionFieldStatesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (nodesRefs) db.nodes,
                    if (inventoryActionsRefs) db.inventoryActions,
                    if (remindersRefs) db.reminders,
                    if (stockMovementsRefs) db.stockMovements,
                    if (purchaseEventsRefs) db.purchaseEvents,
                    if (documentsRefs) db.documents,
                    if (acquisitionsRefs) db.acquisitions,
                    if (documentLinksRefs) db.documentLinks,
                    if (acquisitionLinesRefs) db.acquisitionLines,
                    if (acquisitionFieldStatesRefs) db.acquisitionFieldStates,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (nodesRefs)
                        await $_getPrefetchedDataByColumns<
                          Inventory,
                          $InventoriesTable,
                          Node,
                          $NodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoriesTableReferences
                              ._nodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).nodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_id',
                          typedResults: items,
                        ),
                      if (inventoryActionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Inventory,
                          $InventoriesTable,
                          InventoryActionRow,
                          $InventoryActionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoriesTableReferences
                              ._inventoryActionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).inventoryActionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_id',
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          Inventory,
                          $InventoriesTable,
                          ReminderRow,
                          $RemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoriesTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_id',
                          typedResults: items,
                        ),
                      if (stockMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          Inventory,
                          $InventoriesTable,
                          StockMovement,
                          $StockMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoriesTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_id',
                          typedResults: items,
                        ),
                      if (purchaseEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Inventory,
                          $InventoriesTable,
                          PurchaseEvent,
                          $PurchaseEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoriesTableReferences
                              ._purchaseEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).purchaseEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_id',
                          typedResults: items,
                        ),
                      if (documentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Inventory,
                          $InventoriesTable,
                          DocumentRow,
                          $DocumentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoriesTableReferences
                              ._documentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).documentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_id',
                          typedResults: items,
                        ),
                      if (acquisitionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Inventory,
                          $InventoriesTable,
                          AcquisitionRow,
                          $AcquisitionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoriesTableReferences
                              ._acquisitionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).acquisitionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_id',
                          typedResults: items,
                        ),
                      if (documentLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          Inventory,
                          $InventoriesTable,
                          DocumentLinkRow,
                          $DocumentLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoriesTableReferences
                              ._documentLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).documentLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_id',
                          typedResults: items,
                        ),
                      if (acquisitionLinesRefs)
                        await $_getPrefetchedDataByColumns<
                          Inventory,
                          $InventoriesTable,
                          AcquisitionLineRow,
                          $AcquisitionLinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoriesTableReferences
                              ._acquisitionLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).acquisitionLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_id',
                          typedResults: items,
                        ),
                      if (acquisitionFieldStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          Inventory,
                          $InventoriesTable,
                          AcquisitionFieldStateRow,
                          $AcquisitionFieldStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoriesTableReferences
                              ._acquisitionFieldStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).acquisitionFieldStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InventoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $InventoriesTable,
      Inventory,
      $$InventoriesTableFilterComposer,
      $$InventoriesTableOrderingComposer,
      $$InventoriesTableAnnotationComposer,
      $$InventoriesTableCreateCompanionBuilder,
      $$InventoriesTableUpdateCompanionBuilder,
      (Inventory, $$InventoriesTableReferences),
      Inventory,
      PrefetchHooks Function({
        bool nodesRefs,
        bool inventoryActionsRefs,
        bool remindersRefs,
        bool stockMovementsRefs,
        bool purchaseEventsRefs,
        bool documentsRefs,
        bool acquisitionsRefs,
        bool documentLinksRefs,
        bool acquisitionLinesRefs,
        bool acquisitionFieldStatesRefs,
      })
    >;
typedef $$NodesTableCreateCompanionBuilder =
    NodesCompanion Function({
      required String id,
      required String inventoryId,
      Value<String?> parentId,
      Value<String> space,
      required String name,
      required String nodeType,
      Value<int?> quantity,
      Value<String?> condition,
      Value<String?> valueMode,
      Value<int?> financialValueCents,
      Value<int?> sentimentalValue,
      Value<String?> stockUnit,
      Value<int?> stockReference,
      Value<int?> desiredQuantity,
      Value<int?> targetPriceCents,
      Value<int> siblingOrder,
      Value<String?> barcodeRef,
      Value<String?> purchaseDate,
      Value<int?> purchasePriceCents,
      Value<String?> purchasePlace,
      Value<String> objective,
      Value<String?> photoRelPath,
      Value<String?> iconKey,
      Value<String> status,
      Value<String?> withdrawalReason,
      Value<String?> withdrawnAt,
      required String createdAt,
      required String updatedAt,
      Value<bool> awaitingSheetConsultation,
      Value<String?> hostNodeId,
      Value<int> rowid,
    });
typedef $$NodesTableUpdateCompanionBuilder =
    NodesCompanion Function({
      Value<String> id,
      Value<String> inventoryId,
      Value<String?> parentId,
      Value<String> space,
      Value<String> name,
      Value<String> nodeType,
      Value<int?> quantity,
      Value<String?> condition,
      Value<String?> valueMode,
      Value<int?> financialValueCents,
      Value<int?> sentimentalValue,
      Value<String?> stockUnit,
      Value<int?> stockReference,
      Value<int?> desiredQuantity,
      Value<int?> targetPriceCents,
      Value<int> siblingOrder,
      Value<String?> barcodeRef,
      Value<String?> purchaseDate,
      Value<int?> purchasePriceCents,
      Value<String?> purchasePlace,
      Value<String> objective,
      Value<String?> photoRelPath,
      Value<String?> iconKey,
      Value<String> status,
      Value<String?> withdrawalReason,
      Value<String?> withdrawnAt,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<bool> awaitingSheetConsultation,
      Value<String?> hostNodeId,
      Value<int> rowid,
    });

final class $$NodesTableReferences
    extends BaseReferences<_$InventoryDatabase, $NodesTable, Node> {
  $$NodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InventoriesTable _inventoryIdTable(_$InventoryDatabase db) =>
      db.inventories.createAlias('nodes__inventory_id__inventories__id');

  $$InventoriesTableProcessedTableManager get inventoryId {
    final $_column = $_itemColumn<String>('inventory_id')!;

    final manager = $$InventoriesTableTableManager(
      $_db,
      $_db.inventories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NodesTableFilterComposer
    extends Composer<_$InventoryDatabase, $NodesTable> {
  $$NodesTableFilterComposer({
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

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get space => $composableBuilder(
    column: $table.space,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeType => $composableBuilder(
    column: $table.nodeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueMode => $composableBuilder(
    column: $table.valueMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get financialValueCents => $composableBuilder(
    column: $table.financialValueCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sentimentalValue => $composableBuilder(
    column: $table.sentimentalValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stockUnit => $composableBuilder(
    column: $table.stockUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stockReference => $composableBuilder(
    column: $table.stockReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get desiredQuantity => $composableBuilder(
    column: $table.desiredQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetPriceCents => $composableBuilder(
    column: $table.targetPriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get siblingOrder => $composableBuilder(
    column: $table.siblingOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcodeRef => $composableBuilder(
    column: $table.barcodeRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchasePriceCents => $composableBuilder(
    column: $table.purchasePriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchasePlace => $composableBuilder(
    column: $table.purchasePlace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get objective => $composableBuilder(
    column: $table.objective,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoRelPath => $composableBuilder(
    column: $table.photoRelPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get withdrawalReason => $composableBuilder(
    column: $table.withdrawalReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get awaitingSheetConsultation => $composableBuilder(
    column: $table.awaitingSheetConsultation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hostNodeId => $composableBuilder(
    column: $table.hostNodeId,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoriesTableFilterComposer get inventoryId {
    final $$InventoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableFilterComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NodesTableOrderingComposer
    extends Composer<_$InventoryDatabase, $NodesTable> {
  $$NodesTableOrderingComposer({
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

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get space => $composableBuilder(
    column: $table.space,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeType => $composableBuilder(
    column: $table.nodeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueMode => $composableBuilder(
    column: $table.valueMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get financialValueCents => $composableBuilder(
    column: $table.financialValueCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentimentalValue => $composableBuilder(
    column: $table.sentimentalValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stockUnit => $composableBuilder(
    column: $table.stockUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stockReference => $composableBuilder(
    column: $table.stockReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get desiredQuantity => $composableBuilder(
    column: $table.desiredQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetPriceCents => $composableBuilder(
    column: $table.targetPriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get siblingOrder => $composableBuilder(
    column: $table.siblingOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcodeRef => $composableBuilder(
    column: $table.barcodeRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchasePriceCents => $composableBuilder(
    column: $table.purchasePriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchasePlace => $composableBuilder(
    column: $table.purchasePlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get objective => $composableBuilder(
    column: $table.objective,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoRelPath => $composableBuilder(
    column: $table.photoRelPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get withdrawalReason => $composableBuilder(
    column: $table.withdrawalReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get awaitingSheetConsultation => $composableBuilder(
    column: $table.awaitingSheetConsultation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hostNodeId => $composableBuilder(
    column: $table.hostNodeId,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoriesTableOrderingComposer get inventoryId {
    final $$InventoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableOrderingComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NodesTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $NodesTable> {
  $$NodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get space =>
      $composableBuilder(column: $table.space, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nodeType =>
      $composableBuilder(column: $table.nodeType, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get condition =>
      $composableBuilder(column: $table.condition, builder: (column) => column);

  GeneratedColumn<String> get valueMode =>
      $composableBuilder(column: $table.valueMode, builder: (column) => column);

  GeneratedColumn<int> get financialValueCents => $composableBuilder(
    column: $table.financialValueCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sentimentalValue => $composableBuilder(
    column: $table.sentimentalValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stockUnit =>
      $composableBuilder(column: $table.stockUnit, builder: (column) => column);

  GeneratedColumn<int> get stockReference => $composableBuilder(
    column: $table.stockReference,
    builder: (column) => column,
  );

  GeneratedColumn<int> get desiredQuantity => $composableBuilder(
    column: $table.desiredQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetPriceCents => $composableBuilder(
    column: $table.targetPriceCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get siblingOrder => $composableBuilder(
    column: $table.siblingOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get barcodeRef => $composableBuilder(
    column: $table.barcodeRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get purchasePriceCents => $composableBuilder(
    column: $table.purchasePriceCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purchasePlace => $composableBuilder(
    column: $table.purchasePlace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get objective =>
      $composableBuilder(column: $table.objective, builder: (column) => column);

  GeneratedColumn<String> get photoRelPath => $composableBuilder(
    column: $table.photoRelPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get withdrawalReason => $composableBuilder(
    column: $table.withdrawalReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get awaitingSheetConsultation => $composableBuilder(
    column: $table.awaitingSheetConsultation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hostNodeId => $composableBuilder(
    column: $table.hostNodeId,
    builder: (column) => column,
  );

  $$InventoriesTableAnnotationComposer get inventoryId {
    final $$InventoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NodesTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $NodesTable,
          Node,
          $$NodesTableFilterComposer,
          $$NodesTableOrderingComposer,
          $$NodesTableAnnotationComposer,
          $$NodesTableCreateCompanionBuilder,
          $$NodesTableUpdateCompanionBuilder,
          (Node, $$NodesTableReferences),
          Node,
          PrefetchHooks Function({bool inventoryId})
        > {
  $$NodesTableTableManager(_$InventoryDatabase db, $NodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> inventoryId = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> space = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> nodeType = const Value.absent(),
                Value<int?> quantity = const Value.absent(),
                Value<String?> condition = const Value.absent(),
                Value<String?> valueMode = const Value.absent(),
                Value<int?> financialValueCents = const Value.absent(),
                Value<int?> sentimentalValue = const Value.absent(),
                Value<String?> stockUnit = const Value.absent(),
                Value<int?> stockReference = const Value.absent(),
                Value<int?> desiredQuantity = const Value.absent(),
                Value<int?> targetPriceCents = const Value.absent(),
                Value<int> siblingOrder = const Value.absent(),
                Value<String?> barcodeRef = const Value.absent(),
                Value<String?> purchaseDate = const Value.absent(),
                Value<int?> purchasePriceCents = const Value.absent(),
                Value<String?> purchasePlace = const Value.absent(),
                Value<String> objective = const Value.absent(),
                Value<String?> photoRelPath = const Value.absent(),
                Value<String?> iconKey = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> withdrawalReason = const Value.absent(),
                Value<String?> withdrawnAt = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<bool> awaitingSheetConsultation = const Value.absent(),
                Value<String?> hostNodeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NodesCompanion(
                id: id,
                inventoryId: inventoryId,
                parentId: parentId,
                space: space,
                name: name,
                nodeType: nodeType,
                quantity: quantity,
                condition: condition,
                valueMode: valueMode,
                financialValueCents: financialValueCents,
                sentimentalValue: sentimentalValue,
                stockUnit: stockUnit,
                stockReference: stockReference,
                desiredQuantity: desiredQuantity,
                targetPriceCents: targetPriceCents,
                siblingOrder: siblingOrder,
                barcodeRef: barcodeRef,
                purchaseDate: purchaseDate,
                purchasePriceCents: purchasePriceCents,
                purchasePlace: purchasePlace,
                objective: objective,
                photoRelPath: photoRelPath,
                iconKey: iconKey,
                status: status,
                withdrawalReason: withdrawalReason,
                withdrawnAt: withdrawnAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                awaitingSheetConsultation: awaitingSheetConsultation,
                hostNodeId: hostNodeId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String inventoryId,
                Value<String?> parentId = const Value.absent(),
                Value<String> space = const Value.absent(),
                required String name,
                required String nodeType,
                Value<int?> quantity = const Value.absent(),
                Value<String?> condition = const Value.absent(),
                Value<String?> valueMode = const Value.absent(),
                Value<int?> financialValueCents = const Value.absent(),
                Value<int?> sentimentalValue = const Value.absent(),
                Value<String?> stockUnit = const Value.absent(),
                Value<int?> stockReference = const Value.absent(),
                Value<int?> desiredQuantity = const Value.absent(),
                Value<int?> targetPriceCents = const Value.absent(),
                Value<int> siblingOrder = const Value.absent(),
                Value<String?> barcodeRef = const Value.absent(),
                Value<String?> purchaseDate = const Value.absent(),
                Value<int?> purchasePriceCents = const Value.absent(),
                Value<String?> purchasePlace = const Value.absent(),
                Value<String> objective = const Value.absent(),
                Value<String?> photoRelPath = const Value.absent(),
                Value<String?> iconKey = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> withdrawalReason = const Value.absent(),
                Value<String?> withdrawnAt = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<bool> awaitingSheetConsultation = const Value.absent(),
                Value<String?> hostNodeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NodesCompanion.insert(
                id: id,
                inventoryId: inventoryId,
                parentId: parentId,
                space: space,
                name: name,
                nodeType: nodeType,
                quantity: quantity,
                condition: condition,
                valueMode: valueMode,
                financialValueCents: financialValueCents,
                sentimentalValue: sentimentalValue,
                stockUnit: stockUnit,
                stockReference: stockReference,
                desiredQuantity: desiredQuantity,
                targetPriceCents: targetPriceCents,
                siblingOrder: siblingOrder,
                barcodeRef: barcodeRef,
                purchaseDate: purchaseDate,
                purchasePriceCents: purchasePriceCents,
                purchasePlace: purchasePlace,
                objective: objective,
                photoRelPath: photoRelPath,
                iconKey: iconKey,
                status: status,
                withdrawalReason: withdrawalReason,
                withdrawnAt: withdrawnAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                awaitingSheetConsultation: awaitingSheetConsultation,
                hostNodeId: hostNodeId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NodesTable, Node>(table),
                  $$NodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.inventoryId,
                                referencedTable: $$NodesTableReferences
                                    ._inventoryIdTable(db),
                                referencedColumn: $$NodesTableReferences
                                    ._inventoryIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NodesTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $NodesTable,
      Node,
      $$NodesTableFilterComposer,
      $$NodesTableOrderingComposer,
      $$NodesTableAnnotationComposer,
      $$NodesTableCreateCompanionBuilder,
      $$NodesTableUpdateCompanionBuilder,
      (Node, $$NodesTableReferences),
      Node,
      PrefetchHooks Function({bool inventoryId})
    >;
typedef $$InventoryActionsTableCreateCompanionBuilder =
    InventoryActionsCompanion Function({
      required String id,
      required String inventoryId,
      required String targetNodeId,
      required String title,
      required String origin,
      Value<String?> notes,
      required String createdAt,
      required String updatedAt,
      Value<bool> awaitingSheetConsultation,
      Value<int> rowid,
    });
typedef $$InventoryActionsTableUpdateCompanionBuilder =
    InventoryActionsCompanion Function({
      Value<String> id,
      Value<String> inventoryId,
      Value<String> targetNodeId,
      Value<String> title,
      Value<String> origin,
      Value<String?> notes,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<bool> awaitingSheetConsultation,
      Value<int> rowid,
    });

final class $$InventoryActionsTableReferences
    extends
        BaseReferences<
          _$InventoryDatabase,
          $InventoryActionsTable,
          InventoryActionRow
        > {
  $$InventoryActionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InventoriesTable _inventoryIdTable(_$InventoryDatabase db) =>
      db.inventories.createAlias('actions__inventory_id__inventories__id');

  $$InventoriesTableProcessedTableManager get inventoryId {
    final $_column = $_itemColumn<String>('inventory_id')!;

    final manager = $$InventoriesTableTableManager(
      $_db,
      $_db.inventories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventoryActionsTableFilterComposer
    extends Composer<_$InventoryDatabase, $InventoryActionsTable> {
  $$InventoryActionsTableFilterComposer({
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

  ColumnFilters<String> get targetNodeId => $composableBuilder(
    column: $table.targetNodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get awaitingSheetConsultation => $composableBuilder(
    column: $table.awaitingSheetConsultation,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoriesTableFilterComposer get inventoryId {
    final $$InventoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableFilterComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryActionsTableOrderingComposer
    extends Composer<_$InventoryDatabase, $InventoryActionsTable> {
  $$InventoryActionsTableOrderingComposer({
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

  ColumnOrderings<String> get targetNodeId => $composableBuilder(
    column: $table.targetNodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get awaitingSheetConsultation => $composableBuilder(
    column: $table.awaitingSheetConsultation,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoriesTableOrderingComposer get inventoryId {
    final $$InventoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableOrderingComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryActionsTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $InventoryActionsTable> {
  $$InventoryActionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get targetNodeId => $composableBuilder(
    column: $table.targetNodeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get awaitingSheetConsultation => $composableBuilder(
    column: $table.awaitingSheetConsultation,
    builder: (column) => column,
  );

  $$InventoriesTableAnnotationComposer get inventoryId {
    final $$InventoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryActionsTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $InventoryActionsTable,
          InventoryActionRow,
          $$InventoryActionsTableFilterComposer,
          $$InventoryActionsTableOrderingComposer,
          $$InventoryActionsTableAnnotationComposer,
          $$InventoryActionsTableCreateCompanionBuilder,
          $$InventoryActionsTableUpdateCompanionBuilder,
          (InventoryActionRow, $$InventoryActionsTableReferences),
          InventoryActionRow,
          PrefetchHooks Function({bool inventoryId})
        > {
  $$InventoryActionsTableTableManager(
    _$InventoryDatabase db,
    $InventoryActionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryActionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryActionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryActionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> inventoryId = const Value.absent(),
                Value<String> targetNodeId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<bool> awaitingSheetConsultation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryActionsCompanion(
                id: id,
                inventoryId: inventoryId,
                targetNodeId: targetNodeId,
                title: title,
                origin: origin,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                awaitingSheetConsultation: awaitingSheetConsultation,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String inventoryId,
                required String targetNodeId,
                required String title,
                required String origin,
                Value<String?> notes = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<bool> awaitingSheetConsultation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryActionsCompanion.insert(
                id: id,
                inventoryId: inventoryId,
                targetNodeId: targetNodeId,
                title: title,
                origin: origin,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                awaitingSheetConsultation: awaitingSheetConsultation,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InventoryActionsTable, InventoryActionRow>(
                    table,
                  ),
                  $$InventoryActionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.inventoryId,
                                referencedTable:
                                    $$InventoryActionsTableReferences
                                        ._inventoryIdTable(db),
                                referencedColumn:
                                    $$InventoryActionsTableReferences
                                        ._inventoryIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$InventoryActionsTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $InventoryActionsTable,
      InventoryActionRow,
      $$InventoryActionsTableFilterComposer,
      $$InventoryActionsTableOrderingComposer,
      $$InventoryActionsTableAnnotationComposer,
      $$InventoryActionsTableCreateCompanionBuilder,
      $$InventoryActionsTableUpdateCompanionBuilder,
      (InventoryActionRow, $$InventoryActionsTableReferences),
      InventoryActionRow,
      PrefetchHooks Function({bool inventoryId})
    >;
typedef $$RemindersTableCreateCompanionBuilder =
    RemindersCompanion Function({
      required String id,
      required String inventoryId,
      Value<String?> nodeId,
      Value<String?> actionId,
      required int intervalDays,
      required bool enabled,
      required String anchorAt,
      Value<String?> snoozeUntil,
      Value<String?> acknowledgedOccurrenceAt,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$RemindersTableUpdateCompanionBuilder =
    RemindersCompanion Function({
      Value<String> id,
      Value<String> inventoryId,
      Value<String?> nodeId,
      Value<String?> actionId,
      Value<int> intervalDays,
      Value<bool> enabled,
      Value<String> anchorAt,
      Value<String?> snoozeUntil,
      Value<String?> acknowledgedOccurrenceAt,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$RemindersTableReferences
    extends BaseReferences<_$InventoryDatabase, $RemindersTable, ReminderRow> {
  $$RemindersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InventoriesTable _inventoryIdTable(_$InventoryDatabase db) =>
      db.inventories.createAlias('reminders__inventory_id__inventories__id');

  $$InventoriesTableProcessedTableManager get inventoryId {
    final $_column = $_itemColumn<String>('inventory_id')!;

    final manager = $$InventoriesTableTableManager(
      $_db,
      $_db.inventories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RemindersTableFilterComposer
    extends Composer<_$InventoryDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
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

  ColumnFilters<String> get nodeId => $composableBuilder(
    column: $table.nodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionId => $composableBuilder(
    column: $table.actionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorAt => $composableBuilder(
    column: $table.anchorAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acknowledgedOccurrenceAt => $composableBuilder(
    column: $table.acknowledgedOccurrenceAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoriesTableFilterComposer get inventoryId {
    final $$InventoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableFilterComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableOrderingComposer
    extends Composer<_$InventoryDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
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

  ColumnOrderings<String> get nodeId => $composableBuilder(
    column: $table.nodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionId => $composableBuilder(
    column: $table.actionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorAt => $composableBuilder(
    column: $table.anchorAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acknowledgedOccurrenceAt => $composableBuilder(
    column: $table.acknowledgedOccurrenceAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoriesTableOrderingComposer get inventoryId {
    final $$InventoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableOrderingComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nodeId =>
      $composableBuilder(column: $table.nodeId, builder: (column) => column);

  GeneratedColumn<String> get actionId =>
      $composableBuilder(column: $table.actionId, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get anchorAt =>
      $composableBuilder(column: $table.anchorAt, builder: (column) => column);

  GeneratedColumn<String> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => column,
  );

  GeneratedColumn<String> get acknowledgedOccurrenceAt => $composableBuilder(
    column: $table.acknowledgedOccurrenceAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InventoriesTableAnnotationComposer get inventoryId {
    final $$InventoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $RemindersTable,
          ReminderRow,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (ReminderRow, $$RemindersTableReferences),
          ReminderRow,
          PrefetchHooks Function({bool inventoryId})
        > {
  $$RemindersTableTableManager(_$InventoryDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> inventoryId = const Value.absent(),
                Value<String?> nodeId = const Value.absent(),
                Value<String?> actionId = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> anchorAt = const Value.absent(),
                Value<String?> snoozeUntil = const Value.absent(),
                Value<String?> acknowledgedOccurrenceAt = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                inventoryId: inventoryId,
                nodeId: nodeId,
                actionId: actionId,
                intervalDays: intervalDays,
                enabled: enabled,
                anchorAt: anchorAt,
                snoozeUntil: snoozeUntil,
                acknowledgedOccurrenceAt: acknowledgedOccurrenceAt,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String inventoryId,
                Value<String?> nodeId = const Value.absent(),
                Value<String?> actionId = const Value.absent(),
                required int intervalDays,
                required bool enabled,
                required String anchorAt,
                Value<String?> snoozeUntil = const Value.absent(),
                Value<String?> acknowledgedOccurrenceAt = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                inventoryId: inventoryId,
                nodeId: nodeId,
                actionId: actionId,
                intervalDays: intervalDays,
                enabled: enabled,
                anchorAt: anchorAt,
                snoozeUntil: snoozeUntil,
                acknowledgedOccurrenceAt: acknowledgedOccurrenceAt,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, ReminderRow>(table),
                  $$RemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.inventoryId,
                                referencedTable: $$RemindersTableReferences
                                    ._inventoryIdTable(db),
                                referencedColumn: $$RemindersTableReferences
                                    ._inventoryIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $RemindersTable,
      ReminderRow,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (ReminderRow, $$RemindersTableReferences),
      ReminderRow,
      PrefetchHooks Function({bool inventoryId})
    >;
typedef $$LocalVerificationEntriesTableCreateCompanionBuilder =
    LocalVerificationEntriesCompanion Function({
      Value<int> id,
      required String value,
    });
typedef $$LocalVerificationEntriesTableUpdateCompanionBuilder =
    LocalVerificationEntriesCompanion Function({
      Value<int> id,
      Value<String> value,
    });

class $$LocalVerificationEntriesTableFilterComposer
    extends Composer<_$InventoryDatabase, $LocalVerificationEntriesTable> {
  $$LocalVerificationEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalVerificationEntriesTableOrderingComposer
    extends Composer<_$InventoryDatabase, $LocalVerificationEntriesTable> {
  $$LocalVerificationEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalVerificationEntriesTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $LocalVerificationEntriesTable> {
  $$LocalVerificationEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$LocalVerificationEntriesTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $LocalVerificationEntriesTable,
          LocalVerificationEntry,
          $$LocalVerificationEntriesTableFilterComposer,
          $$LocalVerificationEntriesTableOrderingComposer,
          $$LocalVerificationEntriesTableAnnotationComposer,
          $$LocalVerificationEntriesTableCreateCompanionBuilder,
          $$LocalVerificationEntriesTableUpdateCompanionBuilder,
          (
            LocalVerificationEntry,
            BaseReferences<
              _$InventoryDatabase,
              $LocalVerificationEntriesTable,
              LocalVerificationEntry
            >,
          ),
          LocalVerificationEntry,
          PrefetchHooks Function()
        > {
  $$LocalVerificationEntriesTableTableManager(
    _$InventoryDatabase db,
    $LocalVerificationEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalVerificationEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalVerificationEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalVerificationEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> value = const Value.absent(),
              }) => LocalVerificationEntriesCompanion(id: id, value: value),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String value}) =>
                  LocalVerificationEntriesCompanion.insert(
                    id: id,
                    value: value,
                  ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $LocalVerificationEntriesTable,
                    LocalVerificationEntry
                  >(table),
                  BaseReferences<
                    _$InventoryDatabase,
                    $LocalVerificationEntriesTable,
                    LocalVerificationEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalVerificationEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $LocalVerificationEntriesTable,
      LocalVerificationEntry,
      $$LocalVerificationEntriesTableFilterComposer,
      $$LocalVerificationEntriesTableOrderingComposer,
      $$LocalVerificationEntriesTableAnnotationComposer,
      $$LocalVerificationEntriesTableCreateCompanionBuilder,
      $$LocalVerificationEntriesTableUpdateCompanionBuilder,
      (
        LocalVerificationEntry,
        BaseReferences<
          _$InventoryDatabase,
          $LocalVerificationEntriesTable,
          LocalVerificationEntry
        >,
      ),
      LocalVerificationEntry,
      PrefetchHooks Function()
    >;
typedef $$RestorationJournalEntriesTableCreateCompanionBuilder =
    RestorationJournalEntriesCompanion Function({
      required String operationId,
      required String status,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$RestorationJournalEntriesTableUpdateCompanionBuilder =
    RestorationJournalEntriesCompanion Function({
      Value<String> operationId,
      Value<String> status,
      Value<String> createdAt,
      Value<int> rowid,
    });

class $$RestorationJournalEntriesTableFilterComposer
    extends Composer<_$InventoryDatabase, $RestorationJournalEntriesTable> {
  $$RestorationJournalEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RestorationJournalEntriesTableOrderingComposer
    extends Composer<_$InventoryDatabase, $RestorationJournalEntriesTable> {
  $$RestorationJournalEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RestorationJournalEntriesTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $RestorationJournalEntriesTable> {
  $$RestorationJournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RestorationJournalEntriesTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $RestorationJournalEntriesTable,
          RestorationJournalEntry,
          $$RestorationJournalEntriesTableFilterComposer,
          $$RestorationJournalEntriesTableOrderingComposer,
          $$RestorationJournalEntriesTableAnnotationComposer,
          $$RestorationJournalEntriesTableCreateCompanionBuilder,
          $$RestorationJournalEntriesTableUpdateCompanionBuilder,
          (
            RestorationJournalEntry,
            BaseReferences<
              _$InventoryDatabase,
              $RestorationJournalEntriesTable,
              RestorationJournalEntry
            >,
          ),
          RestorationJournalEntry,
          PrefetchHooks Function()
        > {
  $$RestorationJournalEntriesTableTableManager(
    _$InventoryDatabase db,
    $RestorationJournalEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RestorationJournalEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RestorationJournalEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RestorationJournalEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> operationId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RestorationJournalEntriesCompanion(
                operationId: operationId,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationId,
                required String status,
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => RestorationJournalEntriesCompanion.insert(
                operationId: operationId,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $RestorationJournalEntriesTable,
                    RestorationJournalEntry
                  >(table),
                  BaseReferences<
                    _$InventoryDatabase,
                    $RestorationJournalEntriesTable,
                    RestorationJournalEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RestorationJournalEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $RestorationJournalEntriesTable,
      RestorationJournalEntry,
      $$RestorationJournalEntriesTableFilterComposer,
      $$RestorationJournalEntriesTableOrderingComposer,
      $$RestorationJournalEntriesTableAnnotationComposer,
      $$RestorationJournalEntriesTableCreateCompanionBuilder,
      $$RestorationJournalEntriesTableUpdateCompanionBuilder,
      (
        RestorationJournalEntry,
        BaseReferences<
          _$InventoryDatabase,
          $RestorationJournalEntriesTable,
          RestorationJournalEntry
        >,
      ),
      RestorationJournalEntry,
      PrefetchHooks Function()
    >;
typedef $$StockMovementsTableCreateCompanionBuilder =
    StockMovementsCompanion Function({
      required String id,
      required String inventoryId,
      required String nodeId,
      required String movementType,
      required int deltaQuarters,
      required int balanceAfterQuarters,
      required String unit,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$StockMovementsTableUpdateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<String> id,
      Value<String> inventoryId,
      Value<String> nodeId,
      Value<String> movementType,
      Value<int> deltaQuarters,
      Value<int> balanceAfterQuarters,
      Value<String> unit,
      Value<String> createdAt,
      Value<int> rowid,
    });

final class $$StockMovementsTableReferences
    extends
        BaseReferences<
          _$InventoryDatabase,
          $StockMovementsTable,
          StockMovement
        > {
  $$StockMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InventoriesTable _inventoryIdTable(_$InventoryDatabase db) => db
      .inventories
      .createAlias('stock_movements__inventory_id__inventories__id');

  $$InventoriesTableProcessedTableManager get inventoryId {
    final $_column = $_itemColumn<String>('inventory_id')!;

    final manager = $$InventoriesTableTableManager(
      $_db,
      $_db.inventories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StockMovementsTableFilterComposer
    extends Composer<_$InventoryDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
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

  ColumnFilters<String> get nodeId => $composableBuilder(
    column: $table.nodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deltaQuarters => $composableBuilder(
    column: $table.deltaQuarters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceAfterQuarters => $composableBuilder(
    column: $table.balanceAfterQuarters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoriesTableFilterComposer get inventoryId {
    final $$InventoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableFilterComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableOrderingComposer
    extends Composer<_$InventoryDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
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

  ColumnOrderings<String> get nodeId => $composableBuilder(
    column: $table.nodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deltaQuarters => $composableBuilder(
    column: $table.deltaQuarters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceAfterQuarters => $composableBuilder(
    column: $table.balanceAfterQuarters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoriesTableOrderingComposer get inventoryId {
    final $$InventoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableOrderingComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nodeId =>
      $composableBuilder(column: $table.nodeId, builder: (column) => column);

  GeneratedColumn<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deltaQuarters => $composableBuilder(
    column: $table.deltaQuarters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get balanceAfterQuarters => $composableBuilder(
    column: $table.balanceAfterQuarters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$InventoriesTableAnnotationComposer get inventoryId {
    final $$InventoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $StockMovementsTable,
          StockMovement,
          $$StockMovementsTableFilterComposer,
          $$StockMovementsTableOrderingComposer,
          $$StockMovementsTableAnnotationComposer,
          $$StockMovementsTableCreateCompanionBuilder,
          $$StockMovementsTableUpdateCompanionBuilder,
          (StockMovement, $$StockMovementsTableReferences),
          StockMovement,
          PrefetchHooks Function({bool inventoryId})
        > {
  $$StockMovementsTableTableManager(
    _$InventoryDatabase db,
    $StockMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> inventoryId = const Value.absent(),
                Value<String> nodeId = const Value.absent(),
                Value<String> movementType = const Value.absent(),
                Value<int> deltaQuarters = const Value.absent(),
                Value<int> balanceAfterQuarters = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion(
                id: id,
                inventoryId: inventoryId,
                nodeId: nodeId,
                movementType: movementType,
                deltaQuarters: deltaQuarters,
                balanceAfterQuarters: balanceAfterQuarters,
                unit: unit,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String inventoryId,
                required String nodeId,
                required String movementType,
                required int deltaQuarters,
                required int balanceAfterQuarters,
                required String unit,
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion.insert(
                id: id,
                inventoryId: inventoryId,
                nodeId: nodeId,
                movementType: movementType,
                deltaQuarters: deltaQuarters,
                balanceAfterQuarters: balanceAfterQuarters,
                unit: unit,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockMovementsTable, StockMovement>(table),
                  $$StockMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.inventoryId,
                                referencedTable: $$StockMovementsTableReferences
                                    ._inventoryIdTable(db),
                                referencedColumn:
                                    $$StockMovementsTableReferences
                                        ._inventoryIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StockMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $StockMovementsTable,
      StockMovement,
      $$StockMovementsTableFilterComposer,
      $$StockMovementsTableOrderingComposer,
      $$StockMovementsTableAnnotationComposer,
      $$StockMovementsTableCreateCompanionBuilder,
      $$StockMovementsTableUpdateCompanionBuilder,
      (StockMovement, $$StockMovementsTableReferences),
      StockMovement,
      PrefetchHooks Function({bool inventoryId})
    >;
typedef $$PurchaseEventsTableCreateCompanionBuilder =
    PurchaseEventsCompanion Function({
      required String id,
      required String inventoryId,
      required String needNodeId,
      required String eventType,
      required int quantity,
      Value<int?> targetPriceCents,
      Value<int?> paidPriceCents,
      Value<String?> destinationSpace,
      Value<String?> destinationNodeId,
      Value<String?> destinationParentId,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$PurchaseEventsTableUpdateCompanionBuilder =
    PurchaseEventsCompanion Function({
      Value<String> id,
      Value<String> inventoryId,
      Value<String> needNodeId,
      Value<String> eventType,
      Value<int> quantity,
      Value<int?> targetPriceCents,
      Value<int?> paidPriceCents,
      Value<String?> destinationSpace,
      Value<String?> destinationNodeId,
      Value<String?> destinationParentId,
      Value<String> createdAt,
      Value<int> rowid,
    });

final class $$PurchaseEventsTableReferences
    extends
        BaseReferences<
          _$InventoryDatabase,
          $PurchaseEventsTable,
          PurchaseEvent
        > {
  $$PurchaseEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InventoriesTable _inventoryIdTable(_$InventoryDatabase db) => db
      .inventories
      .createAlias('purchase_events__inventory_id__inventories__id');

  $$InventoriesTableProcessedTableManager get inventoryId {
    final $_column = $_itemColumn<String>('inventory_id')!;

    final manager = $$InventoriesTableTableManager(
      $_db,
      $_db.inventories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PurchaseEventsTableFilterComposer
    extends Composer<_$InventoryDatabase, $PurchaseEventsTable> {
  $$PurchaseEventsTableFilterComposer({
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

  ColumnFilters<String> get needNodeId => $composableBuilder(
    column: $table.needNodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetPriceCents => $composableBuilder(
    column: $table.targetPriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidPriceCents => $composableBuilder(
    column: $table.paidPriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationSpace => $composableBuilder(
    column: $table.destinationSpace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationNodeId => $composableBuilder(
    column: $table.destinationNodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationParentId => $composableBuilder(
    column: $table.destinationParentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoriesTableFilterComposer get inventoryId {
    final $$InventoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableFilterComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseEventsTableOrderingComposer
    extends Composer<_$InventoryDatabase, $PurchaseEventsTable> {
  $$PurchaseEventsTableOrderingComposer({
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

  ColumnOrderings<String> get needNodeId => $composableBuilder(
    column: $table.needNodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetPriceCents => $composableBuilder(
    column: $table.targetPriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidPriceCents => $composableBuilder(
    column: $table.paidPriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationSpace => $composableBuilder(
    column: $table.destinationSpace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationNodeId => $composableBuilder(
    column: $table.destinationNodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationParentId => $composableBuilder(
    column: $table.destinationParentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoriesTableOrderingComposer get inventoryId {
    final $$InventoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableOrderingComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseEventsTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $PurchaseEventsTable> {
  $$PurchaseEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get needNodeId => $composableBuilder(
    column: $table.needNodeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get targetPriceCents => $composableBuilder(
    column: $table.targetPriceCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get paidPriceCents => $composableBuilder(
    column: $table.paidPriceCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get destinationSpace => $composableBuilder(
    column: $table.destinationSpace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get destinationNodeId => $composableBuilder(
    column: $table.destinationNodeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get destinationParentId => $composableBuilder(
    column: $table.destinationParentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$InventoriesTableAnnotationComposer get inventoryId {
    final $$InventoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseEventsTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $PurchaseEventsTable,
          PurchaseEvent,
          $$PurchaseEventsTableFilterComposer,
          $$PurchaseEventsTableOrderingComposer,
          $$PurchaseEventsTableAnnotationComposer,
          $$PurchaseEventsTableCreateCompanionBuilder,
          $$PurchaseEventsTableUpdateCompanionBuilder,
          (PurchaseEvent, $$PurchaseEventsTableReferences),
          PurchaseEvent,
          PrefetchHooks Function({bool inventoryId})
        > {
  $$PurchaseEventsTableTableManager(
    _$InventoryDatabase db,
    $PurchaseEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchaseEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> inventoryId = const Value.absent(),
                Value<String> needNodeId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int?> targetPriceCents = const Value.absent(),
                Value<int?> paidPriceCents = const Value.absent(),
                Value<String?> destinationSpace = const Value.absent(),
                Value<String?> destinationNodeId = const Value.absent(),
                Value<String?> destinationParentId = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchaseEventsCompanion(
                id: id,
                inventoryId: inventoryId,
                needNodeId: needNodeId,
                eventType: eventType,
                quantity: quantity,
                targetPriceCents: targetPriceCents,
                paidPriceCents: paidPriceCents,
                destinationSpace: destinationSpace,
                destinationNodeId: destinationNodeId,
                destinationParentId: destinationParentId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String inventoryId,
                required String needNodeId,
                required String eventType,
                required int quantity,
                Value<int?> targetPriceCents = const Value.absent(),
                Value<int?> paidPriceCents = const Value.absent(),
                Value<String?> destinationSpace = const Value.absent(),
                Value<String?> destinationNodeId = const Value.absent(),
                Value<String?> destinationParentId = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PurchaseEventsCompanion.insert(
                id: id,
                inventoryId: inventoryId,
                needNodeId: needNodeId,
                eventType: eventType,
                quantity: quantity,
                targetPriceCents: targetPriceCents,
                paidPriceCents: paidPriceCents,
                destinationSpace: destinationSpace,
                destinationNodeId: destinationNodeId,
                destinationParentId: destinationParentId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchaseEventsTable, PurchaseEvent>(table),
                  $$PurchaseEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.inventoryId,
                                referencedTable: $$PurchaseEventsTableReferences
                                    ._inventoryIdTable(db),
                                referencedColumn:
                                    $$PurchaseEventsTableReferences
                                        ._inventoryIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PurchaseEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $PurchaseEventsTable,
      PurchaseEvent,
      $$PurchaseEventsTableFilterComposer,
      $$PurchaseEventsTableOrderingComposer,
      $$PurchaseEventsTableAnnotationComposer,
      $$PurchaseEventsTableCreateCompanionBuilder,
      $$PurchaseEventsTableUpdateCompanionBuilder,
      (PurchaseEvent, $$PurchaseEventsTableReferences),
      PurchaseEvent,
      PrefetchHooks Function({bool inventoryId})
    >;
typedef $$AppPreferencesTableCreateCompanionBuilder =
    AppPreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppPreferencesTableUpdateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppPreferencesTableFilterComposer
    extends Composer<_$InventoryDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$InventoryDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppPreferencesTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $AppPreferencesTable,
          AppPreference,
          $$AppPreferencesTableFilterComposer,
          $$AppPreferencesTableOrderingComposer,
          $$AppPreferencesTableAnnotationComposer,
          $$AppPreferencesTableCreateCompanionBuilder,
          $$AppPreferencesTableUpdateCompanionBuilder,
          (
            AppPreference,
            BaseReferences<
              _$InventoryDatabase,
              $AppPreferencesTable,
              AppPreference
            >,
          ),
          AppPreference,
          PrefetchHooks Function()
        > {
  $$AppPreferencesTableTableManager(
    _$InventoryDatabase db,
    $AppPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  AppPreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppPreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppPreferencesTable, AppPreference>(table),
                  BaseReferences<
                    _$InventoryDatabase,
                    $AppPreferencesTable,
                    AppPreference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $AppPreferencesTable,
      AppPreference,
      $$AppPreferencesTableFilterComposer,
      $$AppPreferencesTableOrderingComposer,
      $$AppPreferencesTableAnnotationComposer,
      $$AppPreferencesTableCreateCompanionBuilder,
      $$AppPreferencesTableUpdateCompanionBuilder,
      (
        AppPreference,
        BaseReferences<
          _$InventoryDatabase,
          $AppPreferencesTable,
          AppPreference
        >,
      ),
      AppPreference,
      PrefetchHooks Function()
    >;
typedef $$DocumentsTableCreateCompanionBuilder =
    DocumentsCompanion Function({
      required String id,
      required String inventoryId,
      required String relPath,
      required String displayName,
      required String mimeType,
      required int byteSize,
      Value<String?> contentSha256,
      Value<String> qualification,
      required String origin,
      Value<String?> sourceRef,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$DocumentsTableUpdateCompanionBuilder =
    DocumentsCompanion Function({
      Value<String> id,
      Value<String> inventoryId,
      Value<String> relPath,
      Value<String> displayName,
      Value<String> mimeType,
      Value<int> byteSize,
      Value<String?> contentSha256,
      Value<String> qualification,
      Value<String> origin,
      Value<String?> sourceRef,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$DocumentsTableReferences
    extends BaseReferences<_$InventoryDatabase, $DocumentsTable, DocumentRow> {
  $$DocumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InventoriesTable _inventoryIdTable(_$InventoryDatabase db) =>
      db.inventories.createAlias('documents__inventory_id__inventories__id');

  $$InventoriesTableProcessedTableManager get inventoryId {
    final $_column = $_itemColumn<String>('inventory_id')!;

    final manager = $$InventoriesTableTableManager(
      $_db,
      $_db.inventories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DocumentsTableFilterComposer
    extends Composer<_$InventoryDatabase, $DocumentsTable> {
  $$DocumentsTableFilterComposer({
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

  ColumnFilters<String> get relPath => $composableBuilder(
    column: $table.relPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentSha256 => $composableBuilder(
    column: $table.contentSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qualification => $composableBuilder(
    column: $table.qualification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoriesTableFilterComposer get inventoryId {
    final $$InventoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableFilterComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentsTableOrderingComposer
    extends Composer<_$InventoryDatabase, $DocumentsTable> {
  $$DocumentsTableOrderingComposer({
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

  ColumnOrderings<String> get relPath => $composableBuilder(
    column: $table.relPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentSha256 => $composableBuilder(
    column: $table.contentSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qualification => $composableBuilder(
    column: $table.qualification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoriesTableOrderingComposer get inventoryId {
    final $$InventoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableOrderingComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentsTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $DocumentsTable> {
  $$DocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get relPath =>
      $composableBuilder(column: $table.relPath, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<String> get contentSha256 => $composableBuilder(
    column: $table.contentSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get qualification => $composableBuilder(
    column: $table.qualification,
    builder: (column) => column,
  );

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get sourceRef =>
      $composableBuilder(column: $table.sourceRef, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InventoriesTableAnnotationComposer get inventoryId {
    final $$InventoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentsTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $DocumentsTable,
          DocumentRow,
          $$DocumentsTableFilterComposer,
          $$DocumentsTableOrderingComposer,
          $$DocumentsTableAnnotationComposer,
          $$DocumentsTableCreateCompanionBuilder,
          $$DocumentsTableUpdateCompanionBuilder,
          (DocumentRow, $$DocumentsTableReferences),
          DocumentRow,
          PrefetchHooks Function({bool inventoryId})
        > {
  $$DocumentsTableTableManager(_$InventoryDatabase db, $DocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> inventoryId = const Value.absent(),
                Value<String> relPath = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<String?> contentSha256 = const Value.absent(),
                Value<String> qualification = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> sourceRef = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentsCompanion(
                id: id,
                inventoryId: inventoryId,
                relPath: relPath,
                displayName: displayName,
                mimeType: mimeType,
                byteSize: byteSize,
                contentSha256: contentSha256,
                qualification: qualification,
                origin: origin,
                sourceRef: sourceRef,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String inventoryId,
                required String relPath,
                required String displayName,
                required String mimeType,
                required int byteSize,
                Value<String?> contentSha256 = const Value.absent(),
                Value<String> qualification = const Value.absent(),
                required String origin,
                Value<String?> sourceRef = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DocumentsCompanion.insert(
                id: id,
                inventoryId: inventoryId,
                relPath: relPath,
                displayName: displayName,
                mimeType: mimeType,
                byteSize: byteSize,
                contentSha256: contentSha256,
                qualification: qualification,
                origin: origin,
                sourceRef: sourceRef,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentsTable, DocumentRow>(table),
                  $$DocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.inventoryId,
                                referencedTable: $$DocumentsTableReferences
                                    ._inventoryIdTable(db),
                                referencedColumn: $$DocumentsTableReferences
                                    ._inventoryIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $DocumentsTable,
      DocumentRow,
      $$DocumentsTableFilterComposer,
      $$DocumentsTableOrderingComposer,
      $$DocumentsTableAnnotationComposer,
      $$DocumentsTableCreateCompanionBuilder,
      $$DocumentsTableUpdateCompanionBuilder,
      (DocumentRow, $$DocumentsTableReferences),
      DocumentRow,
      PrefetchHooks Function({bool inventoryId})
    >;
typedef $$AcquisitionsTableCreateCompanionBuilder =
    AcquisitionsCompanion Function({
      required String id,
      required String inventoryId,
      Value<String?> acquiredOn,
      Value<String?> supplier,
      Value<String?> reference,
      Value<String> currency,
      Value<int> amountScale,
      Value<int?> subtotalAmount,
      Value<int?> taxAmount,
      Value<int?> feesAmount,
      Value<int?> totalAmount,
      required String origin,
      Value<String?> sourceRef,
      Value<String> reviewState,
      Value<String?> duplicateOfId,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$AcquisitionsTableUpdateCompanionBuilder =
    AcquisitionsCompanion Function({
      Value<String> id,
      Value<String> inventoryId,
      Value<String?> acquiredOn,
      Value<String?> supplier,
      Value<String?> reference,
      Value<String> currency,
      Value<int> amountScale,
      Value<int?> subtotalAmount,
      Value<int?> taxAmount,
      Value<int?> feesAmount,
      Value<int?> totalAmount,
      Value<String> origin,
      Value<String?> sourceRef,
      Value<String> reviewState,
      Value<String?> duplicateOfId,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$AcquisitionsTableReferences
    extends
        BaseReferences<
          _$InventoryDatabase,
          $AcquisitionsTable,
          AcquisitionRow
        > {
  $$AcquisitionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InventoriesTable _inventoryIdTable(_$InventoryDatabase db) =>
      db.inventories.createAlias('acquisitions__inventory_id__inventories__id');

  $$InventoriesTableProcessedTableManager get inventoryId {
    final $_column = $_itemColumn<String>('inventory_id')!;

    final manager = $$InventoriesTableTableManager(
      $_db,
      $_db.inventories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AcquisitionsTableFilterComposer
    extends Composer<_$InventoryDatabase, $AcquisitionsTable> {
  $$AcquisitionsTableFilterComposer({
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

  ColumnFilters<String> get acquiredOn => $composableBuilder(
    column: $table.acquiredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountScale => $composableBuilder(
    column: $table.amountScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtotalAmount => $composableBuilder(
    column: $table.subtotalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxAmount => $composableBuilder(
    column: $table.taxAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feesAmount => $composableBuilder(
    column: $table.feesAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewState => $composableBuilder(
    column: $table.reviewState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get duplicateOfId => $composableBuilder(
    column: $table.duplicateOfId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoriesTableFilterComposer get inventoryId {
    final $$InventoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableFilterComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcquisitionsTableOrderingComposer
    extends Composer<_$InventoryDatabase, $AcquisitionsTable> {
  $$AcquisitionsTableOrderingComposer({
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

  ColumnOrderings<String> get acquiredOn => $composableBuilder(
    column: $table.acquiredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountScale => $composableBuilder(
    column: $table.amountScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotalAmount => $composableBuilder(
    column: $table.subtotalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxAmount => $composableBuilder(
    column: $table.taxAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feesAmount => $composableBuilder(
    column: $table.feesAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewState => $composableBuilder(
    column: $table.reviewState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get duplicateOfId => $composableBuilder(
    column: $table.duplicateOfId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoriesTableOrderingComposer get inventoryId {
    final $$InventoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableOrderingComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcquisitionsTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $AcquisitionsTable> {
  $$AcquisitionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get acquiredOn => $composableBuilder(
    column: $table.acquiredOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplier =>
      $composableBuilder(column: $table.supplier, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get amountScale => $composableBuilder(
    column: $table.amountScale,
    builder: (column) => column,
  );

  GeneratedColumn<int> get subtotalAmount => $composableBuilder(
    column: $table.subtotalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get taxAmount =>
      $composableBuilder(column: $table.taxAmount, builder: (column) => column);

  GeneratedColumn<int> get feesAmount => $composableBuilder(
    column: $table.feesAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get sourceRef =>
      $composableBuilder(column: $table.sourceRef, builder: (column) => column);

  GeneratedColumn<String> get reviewState => $composableBuilder(
    column: $table.reviewState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get duplicateOfId => $composableBuilder(
    column: $table.duplicateOfId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InventoriesTableAnnotationComposer get inventoryId {
    final $$InventoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcquisitionsTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $AcquisitionsTable,
          AcquisitionRow,
          $$AcquisitionsTableFilterComposer,
          $$AcquisitionsTableOrderingComposer,
          $$AcquisitionsTableAnnotationComposer,
          $$AcquisitionsTableCreateCompanionBuilder,
          $$AcquisitionsTableUpdateCompanionBuilder,
          (AcquisitionRow, $$AcquisitionsTableReferences),
          AcquisitionRow,
          PrefetchHooks Function({bool inventoryId})
        > {
  $$AcquisitionsTableTableManager(
    _$InventoryDatabase db,
    $AcquisitionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AcquisitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AcquisitionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AcquisitionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> inventoryId = const Value.absent(),
                Value<String?> acquiredOn = const Value.absent(),
                Value<String?> supplier = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> amountScale = const Value.absent(),
                Value<int?> subtotalAmount = const Value.absent(),
                Value<int?> taxAmount = const Value.absent(),
                Value<int?> feesAmount = const Value.absent(),
                Value<int?> totalAmount = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> sourceRef = const Value.absent(),
                Value<String> reviewState = const Value.absent(),
                Value<String?> duplicateOfId = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AcquisitionsCompanion(
                id: id,
                inventoryId: inventoryId,
                acquiredOn: acquiredOn,
                supplier: supplier,
                reference: reference,
                currency: currency,
                amountScale: amountScale,
                subtotalAmount: subtotalAmount,
                taxAmount: taxAmount,
                feesAmount: feesAmount,
                totalAmount: totalAmount,
                origin: origin,
                sourceRef: sourceRef,
                reviewState: reviewState,
                duplicateOfId: duplicateOfId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String inventoryId,
                Value<String?> acquiredOn = const Value.absent(),
                Value<String?> supplier = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> amountScale = const Value.absent(),
                Value<int?> subtotalAmount = const Value.absent(),
                Value<int?> taxAmount = const Value.absent(),
                Value<int?> feesAmount = const Value.absent(),
                Value<int?> totalAmount = const Value.absent(),
                required String origin,
                Value<String?> sourceRef = const Value.absent(),
                Value<String> reviewState = const Value.absent(),
                Value<String?> duplicateOfId = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AcquisitionsCompanion.insert(
                id: id,
                inventoryId: inventoryId,
                acquiredOn: acquiredOn,
                supplier: supplier,
                reference: reference,
                currency: currency,
                amountScale: amountScale,
                subtotalAmount: subtotalAmount,
                taxAmount: taxAmount,
                feesAmount: feesAmount,
                totalAmount: totalAmount,
                origin: origin,
                sourceRef: sourceRef,
                reviewState: reviewState,
                duplicateOfId: duplicateOfId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AcquisitionsTable, AcquisitionRow>(table),
                  $$AcquisitionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.inventoryId,
                                referencedTable: $$AcquisitionsTableReferences
                                    ._inventoryIdTable(db),
                                referencedColumn: $$AcquisitionsTableReferences
                                    ._inventoryIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AcquisitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $AcquisitionsTable,
      AcquisitionRow,
      $$AcquisitionsTableFilterComposer,
      $$AcquisitionsTableOrderingComposer,
      $$AcquisitionsTableAnnotationComposer,
      $$AcquisitionsTableCreateCompanionBuilder,
      $$AcquisitionsTableUpdateCompanionBuilder,
      (AcquisitionRow, $$AcquisitionsTableReferences),
      AcquisitionRow,
      PrefetchHooks Function({bool inventoryId})
    >;
typedef $$DocumentLinksTableCreateCompanionBuilder =
    DocumentLinksCompanion Function({
      required String id,
      required String inventoryId,
      required String documentId,
      Value<String?> nodeId,
      Value<String?> acquisitionId,
      Value<int> sortIndex,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$DocumentLinksTableUpdateCompanionBuilder =
    DocumentLinksCompanion Function({
      Value<String> id,
      Value<String> inventoryId,
      Value<String> documentId,
      Value<String?> nodeId,
      Value<String?> acquisitionId,
      Value<int> sortIndex,
      Value<String> createdAt,
      Value<int> rowid,
    });

final class $$DocumentLinksTableReferences
    extends
        BaseReferences<
          _$InventoryDatabase,
          $DocumentLinksTable,
          DocumentLinkRow
        > {
  $$DocumentLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InventoriesTable _inventoryIdTable(_$InventoryDatabase db) => db
      .inventories
      .createAlias('document_links__inventory_id__inventories__id');

  $$InventoriesTableProcessedTableManager get inventoryId {
    final $_column = $_itemColumn<String>('inventory_id')!;

    final manager = $$InventoriesTableTableManager(
      $_db,
      $_db.inventories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DocumentLinksTableFilterComposer
    extends Composer<_$InventoryDatabase, $DocumentLinksTable> {
  $$DocumentLinksTableFilterComposer({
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

  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeId => $composableBuilder(
    column: $table.nodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acquisitionId => $composableBuilder(
    column: $table.acquisitionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoriesTableFilterComposer get inventoryId {
    final $$InventoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableFilterComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentLinksTableOrderingComposer
    extends Composer<_$InventoryDatabase, $DocumentLinksTable> {
  $$DocumentLinksTableOrderingComposer({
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

  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeId => $composableBuilder(
    column: $table.nodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acquisitionId => $composableBuilder(
    column: $table.acquisitionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoriesTableOrderingComposer get inventoryId {
    final $$InventoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableOrderingComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentLinksTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $DocumentLinksTable> {
  $$DocumentLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nodeId =>
      $composableBuilder(column: $table.nodeId, builder: (column) => column);

  GeneratedColumn<String> get acquisitionId => $composableBuilder(
    column: $table.acquisitionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$InventoriesTableAnnotationComposer get inventoryId {
    final $$InventoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentLinksTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $DocumentLinksTable,
          DocumentLinkRow,
          $$DocumentLinksTableFilterComposer,
          $$DocumentLinksTableOrderingComposer,
          $$DocumentLinksTableAnnotationComposer,
          $$DocumentLinksTableCreateCompanionBuilder,
          $$DocumentLinksTableUpdateCompanionBuilder,
          (DocumentLinkRow, $$DocumentLinksTableReferences),
          DocumentLinkRow,
          PrefetchHooks Function({bool inventoryId})
        > {
  $$DocumentLinksTableTableManager(
    _$InventoryDatabase db,
    $DocumentLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> inventoryId = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<String?> nodeId = const Value.absent(),
                Value<String?> acquisitionId = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentLinksCompanion(
                id: id,
                inventoryId: inventoryId,
                documentId: documentId,
                nodeId: nodeId,
                acquisitionId: acquisitionId,
                sortIndex: sortIndex,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String inventoryId,
                required String documentId,
                Value<String?> nodeId = const Value.absent(),
                Value<String?> acquisitionId = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DocumentLinksCompanion.insert(
                id: id,
                inventoryId: inventoryId,
                documentId: documentId,
                nodeId: nodeId,
                acquisitionId: acquisitionId,
                sortIndex: sortIndex,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentLinksTable, DocumentLinkRow>(table),
                  $$DocumentLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.inventoryId,
                                referencedTable: $$DocumentLinksTableReferences
                                    ._inventoryIdTable(db),
                                referencedColumn: $$DocumentLinksTableReferences
                                    ._inventoryIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DocumentLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $DocumentLinksTable,
      DocumentLinkRow,
      $$DocumentLinksTableFilterComposer,
      $$DocumentLinksTableOrderingComposer,
      $$DocumentLinksTableAnnotationComposer,
      $$DocumentLinksTableCreateCompanionBuilder,
      $$DocumentLinksTableUpdateCompanionBuilder,
      (DocumentLinkRow, $$DocumentLinksTableReferences),
      DocumentLinkRow,
      PrefetchHooks Function({bool inventoryId})
    >;
typedef $$AcquisitionLinesTableCreateCompanionBuilder =
    AcquisitionLinesCompanion Function({
      required String id,
      required String inventoryId,
      required String acquisitionId,
      Value<String?> subjectNodeId,
      Value<String?> description,
      Value<String?> reference,
      Value<int?> quantityValue,
      Value<int?> quantityScale,
      Value<String?> quantityUnit,
      Value<int?> unitAmount,
      Value<int?> lineAmount,
      Value<int?> lineTax,
      Value<int> sortIndex,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$AcquisitionLinesTableUpdateCompanionBuilder =
    AcquisitionLinesCompanion Function({
      Value<String> id,
      Value<String> inventoryId,
      Value<String> acquisitionId,
      Value<String?> subjectNodeId,
      Value<String?> description,
      Value<String?> reference,
      Value<int?> quantityValue,
      Value<int?> quantityScale,
      Value<String?> quantityUnit,
      Value<int?> unitAmount,
      Value<int?> lineAmount,
      Value<int?> lineTax,
      Value<int> sortIndex,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$AcquisitionLinesTableReferences
    extends
        BaseReferences<
          _$InventoryDatabase,
          $AcquisitionLinesTable,
          AcquisitionLineRow
        > {
  $$AcquisitionLinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InventoriesTable _inventoryIdTable(_$InventoryDatabase db) => db
      .inventories
      .createAlias('acquisition_lines__inventory_id__inventories__id');

  $$InventoriesTableProcessedTableManager get inventoryId {
    final $_column = $_itemColumn<String>('inventory_id')!;

    final manager = $$InventoriesTableTableManager(
      $_db,
      $_db.inventories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AcquisitionLinesTableFilterComposer
    extends Composer<_$InventoryDatabase, $AcquisitionLinesTable> {
  $$AcquisitionLinesTableFilterComposer({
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

  ColumnFilters<String> get acquisitionId => $composableBuilder(
    column: $table.acquisitionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectNodeId => $composableBuilder(
    column: $table.subjectNodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityValue => $composableBuilder(
    column: $table.quantityValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityScale => $composableBuilder(
    column: $table.quantityScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitAmount => $composableBuilder(
    column: $table.unitAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineAmount => $composableBuilder(
    column: $table.lineAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineTax => $composableBuilder(
    column: $table.lineTax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoriesTableFilterComposer get inventoryId {
    final $$InventoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableFilterComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcquisitionLinesTableOrderingComposer
    extends Composer<_$InventoryDatabase, $AcquisitionLinesTable> {
  $$AcquisitionLinesTableOrderingComposer({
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

  ColumnOrderings<String> get acquisitionId => $composableBuilder(
    column: $table.acquisitionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectNodeId => $composableBuilder(
    column: $table.subjectNodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityValue => $composableBuilder(
    column: $table.quantityValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityScale => $composableBuilder(
    column: $table.quantityScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitAmount => $composableBuilder(
    column: $table.unitAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineAmount => $composableBuilder(
    column: $table.lineAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineTax => $composableBuilder(
    column: $table.lineTax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoriesTableOrderingComposer get inventoryId {
    final $$InventoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableOrderingComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcquisitionLinesTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $AcquisitionLinesTable> {
  $$AcquisitionLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get acquisitionId => $composableBuilder(
    column: $table.acquisitionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subjectNodeId => $composableBuilder(
    column: $table.subjectNodeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<int> get quantityValue => $composableBuilder(
    column: $table.quantityValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantityScale => $composableBuilder(
    column: $table.quantityScale,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitAmount => $composableBuilder(
    column: $table.unitAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lineAmount => $composableBuilder(
    column: $table.lineAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lineTax =>
      $composableBuilder(column: $table.lineTax, builder: (column) => column);

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InventoriesTableAnnotationComposer get inventoryId {
    final $$InventoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcquisitionLinesTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $AcquisitionLinesTable,
          AcquisitionLineRow,
          $$AcquisitionLinesTableFilterComposer,
          $$AcquisitionLinesTableOrderingComposer,
          $$AcquisitionLinesTableAnnotationComposer,
          $$AcquisitionLinesTableCreateCompanionBuilder,
          $$AcquisitionLinesTableUpdateCompanionBuilder,
          (AcquisitionLineRow, $$AcquisitionLinesTableReferences),
          AcquisitionLineRow,
          PrefetchHooks Function({bool inventoryId})
        > {
  $$AcquisitionLinesTableTableManager(
    _$InventoryDatabase db,
    $AcquisitionLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AcquisitionLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AcquisitionLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AcquisitionLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> inventoryId = const Value.absent(),
                Value<String> acquisitionId = const Value.absent(),
                Value<String?> subjectNodeId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<int?> quantityValue = const Value.absent(),
                Value<int?> quantityScale = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                Value<int?> unitAmount = const Value.absent(),
                Value<int?> lineAmount = const Value.absent(),
                Value<int?> lineTax = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AcquisitionLinesCompanion(
                id: id,
                inventoryId: inventoryId,
                acquisitionId: acquisitionId,
                subjectNodeId: subjectNodeId,
                description: description,
                reference: reference,
                quantityValue: quantityValue,
                quantityScale: quantityScale,
                quantityUnit: quantityUnit,
                unitAmount: unitAmount,
                lineAmount: lineAmount,
                lineTax: lineTax,
                sortIndex: sortIndex,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String inventoryId,
                required String acquisitionId,
                Value<String?> subjectNodeId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<int?> quantityValue = const Value.absent(),
                Value<int?> quantityScale = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                Value<int?> unitAmount = const Value.absent(),
                Value<int?> lineAmount = const Value.absent(),
                Value<int?> lineTax = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AcquisitionLinesCompanion.insert(
                id: id,
                inventoryId: inventoryId,
                acquisitionId: acquisitionId,
                subjectNodeId: subjectNodeId,
                description: description,
                reference: reference,
                quantityValue: quantityValue,
                quantityScale: quantityScale,
                quantityUnit: quantityUnit,
                unitAmount: unitAmount,
                lineAmount: lineAmount,
                lineTax: lineTax,
                sortIndex: sortIndex,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AcquisitionLinesTable, AcquisitionLineRow>(
                    table,
                  ),
                  $$AcquisitionLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.inventoryId,
                                referencedTable:
                                    $$AcquisitionLinesTableReferences
                                        ._inventoryIdTable(db),
                                referencedColumn:
                                    $$AcquisitionLinesTableReferences
                                        ._inventoryIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AcquisitionLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $AcquisitionLinesTable,
      AcquisitionLineRow,
      $$AcquisitionLinesTableFilterComposer,
      $$AcquisitionLinesTableOrderingComposer,
      $$AcquisitionLinesTableAnnotationComposer,
      $$AcquisitionLinesTableCreateCompanionBuilder,
      $$AcquisitionLinesTableUpdateCompanionBuilder,
      (AcquisitionLineRow, $$AcquisitionLinesTableReferences),
      AcquisitionLineRow,
      PrefetchHooks Function({bool inventoryId})
    >;
typedef $$AcquisitionFieldStatesTableCreateCompanionBuilder =
    AcquisitionFieldStatesCompanion Function({
      required String id,
      required String inventoryId,
      required String acquisitionId,
      Value<String?> lineId,
      required String field,
      required String state,
      required String provenance,
      Value<String?> detail,
      Value<int> rowid,
    });
typedef $$AcquisitionFieldStatesTableUpdateCompanionBuilder =
    AcquisitionFieldStatesCompanion Function({
      Value<String> id,
      Value<String> inventoryId,
      Value<String> acquisitionId,
      Value<String?> lineId,
      Value<String> field,
      Value<String> state,
      Value<String> provenance,
      Value<String?> detail,
      Value<int> rowid,
    });

final class $$AcquisitionFieldStatesTableReferences
    extends
        BaseReferences<
          _$InventoryDatabase,
          $AcquisitionFieldStatesTable,
          AcquisitionFieldStateRow
        > {
  $$AcquisitionFieldStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InventoriesTable _inventoryIdTable(_$InventoryDatabase db) => db
      .inventories
      .createAlias('acquisition_field_states__inventory_id__inventories__id');

  $$InventoriesTableProcessedTableManager get inventoryId {
    final $_column = $_itemColumn<String>('inventory_id')!;

    final manager = $$InventoriesTableTableManager(
      $_db,
      $_db.inventories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AcquisitionFieldStatesTableFilterComposer
    extends Composer<_$InventoryDatabase, $AcquisitionFieldStatesTable> {
  $$AcquisitionFieldStatesTableFilterComposer({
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

  ColumnFilters<String> get acquisitionId => $composableBuilder(
    column: $table.acquisitionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lineId => $composableBuilder(
    column: $table.lineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoriesTableFilterComposer get inventoryId {
    final $$InventoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableFilterComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcquisitionFieldStatesTableOrderingComposer
    extends Composer<_$InventoryDatabase, $AcquisitionFieldStatesTable> {
  $$AcquisitionFieldStatesTableOrderingComposer({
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

  ColumnOrderings<String> get acquisitionId => $composableBuilder(
    column: $table.acquisitionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lineId => $composableBuilder(
    column: $table.lineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoriesTableOrderingComposer get inventoryId {
    final $$InventoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableOrderingComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcquisitionFieldStatesTableAnnotationComposer
    extends Composer<_$InventoryDatabase, $AcquisitionFieldStatesTable> {
  $$AcquisitionFieldStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get acquisitionId => $composableBuilder(
    column: $table.acquisitionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lineId =>
      $composableBuilder(column: $table.lineId, builder: (column) => column);

  GeneratedColumn<String> get field =>
      $composableBuilder(column: $table.field, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  $$InventoriesTableAnnotationComposer get inventoryId {
    final $$InventoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryId,
      referencedTable: $db.inventories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.inventories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcquisitionFieldStatesTableTableManager
    extends
        RootTableManager<
          _$InventoryDatabase,
          $AcquisitionFieldStatesTable,
          AcquisitionFieldStateRow,
          $$AcquisitionFieldStatesTableFilterComposer,
          $$AcquisitionFieldStatesTableOrderingComposer,
          $$AcquisitionFieldStatesTableAnnotationComposer,
          $$AcquisitionFieldStatesTableCreateCompanionBuilder,
          $$AcquisitionFieldStatesTableUpdateCompanionBuilder,
          (AcquisitionFieldStateRow, $$AcquisitionFieldStatesTableReferences),
          AcquisitionFieldStateRow,
          PrefetchHooks Function({bool inventoryId})
        > {
  $$AcquisitionFieldStatesTableTableManager(
    _$InventoryDatabase db,
    $AcquisitionFieldStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AcquisitionFieldStatesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AcquisitionFieldStatesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AcquisitionFieldStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> inventoryId = const Value.absent(),
                Value<String> acquisitionId = const Value.absent(),
                Value<String?> lineId = const Value.absent(),
                Value<String> field = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> provenance = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AcquisitionFieldStatesCompanion(
                id: id,
                inventoryId: inventoryId,
                acquisitionId: acquisitionId,
                lineId: lineId,
                field: field,
                state: state,
                provenance: provenance,
                detail: detail,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String inventoryId,
                required String acquisitionId,
                Value<String?> lineId = const Value.absent(),
                required String field,
                required String state,
                required String provenance,
                Value<String?> detail = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AcquisitionFieldStatesCompanion.insert(
                id: id,
                inventoryId: inventoryId,
                acquisitionId: acquisitionId,
                lineId: lineId,
                field: field,
                state: state,
                provenance: provenance,
                detail: detail,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AcquisitionFieldStatesTable,
                    AcquisitionFieldStateRow
                  >(table),
                  $$AcquisitionFieldStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.inventoryId,
                                referencedTable:
                                    $$AcquisitionFieldStatesTableReferences
                                        ._inventoryIdTable(db),
                                referencedColumn:
                                    $$AcquisitionFieldStatesTableReferences
                                        ._inventoryIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AcquisitionFieldStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$InventoryDatabase,
      $AcquisitionFieldStatesTable,
      AcquisitionFieldStateRow,
      $$AcquisitionFieldStatesTableFilterComposer,
      $$AcquisitionFieldStatesTableOrderingComposer,
      $$AcquisitionFieldStatesTableAnnotationComposer,
      $$AcquisitionFieldStatesTableCreateCompanionBuilder,
      $$AcquisitionFieldStatesTableUpdateCompanionBuilder,
      (AcquisitionFieldStateRow, $$AcquisitionFieldStatesTableReferences),
      AcquisitionFieldStateRow,
      PrefetchHooks Function({bool inventoryId})
    >;

class $InventoryDatabaseManager {
  final _$InventoryDatabase _db;
  $InventoryDatabaseManager(this._db);
  $$InventoriesTableTableManager get inventories =>
      $$InventoriesTableTableManager(_db, _db.inventories);
  $$NodesTableTableManager get nodes =>
      $$NodesTableTableManager(_db, _db.nodes);
  $$InventoryActionsTableTableManager get inventoryActions =>
      $$InventoryActionsTableTableManager(_db, _db.inventoryActions);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$LocalVerificationEntriesTableTableManager get localVerificationEntries =>
      $$LocalVerificationEntriesTableTableManager(
        _db,
        _db.localVerificationEntries,
      );
  $$RestorationJournalEntriesTableTableManager get restorationJournalEntries =>
      $$RestorationJournalEntriesTableTableManager(
        _db,
        _db.restorationJournalEntries,
      );
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$PurchaseEventsTableTableManager get purchaseEvents =>
      $$PurchaseEventsTableTableManager(_db, _db.purchaseEvents);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
  $$DocumentsTableTableManager get documents =>
      $$DocumentsTableTableManager(_db, _db.documents);
  $$AcquisitionsTableTableManager get acquisitions =>
      $$AcquisitionsTableTableManager(_db, _db.acquisitions);
  $$DocumentLinksTableTableManager get documentLinks =>
      $$DocumentLinksTableTableManager(_db, _db.documentLinks);
  $$AcquisitionLinesTableTableManager get acquisitionLines =>
      $$AcquisitionLinesTableTableManager(_db, _db.acquisitionLines);
  $$AcquisitionFieldStatesTableTableManager get acquisitionFieldStates =>
      $$AcquisitionFieldStatesTableTableManager(
        _db,
        _db.acquisitionFieldStates,
      );
}
