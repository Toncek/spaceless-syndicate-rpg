import 'dart:convert';

class ClueNode {
  final String id;
  final String titleEn;
  final String titleSk;
  final String descriptionEn;
  final String descriptionSk;
  final String category;
  final bool isDiscovered;

  ClueNode({
    required this.id,
    required this.titleEn,
    required this.titleSk,
    required this.descriptionEn,
    required this.descriptionSk,
    required this.category,
    this.isDiscovered = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titleEn': titleEn,
      'titleSk': titleSk,
      'descriptionEn': descriptionEn,
      'descriptionSk': descriptionSk,
      'category': category,
      'isDiscovered': isDiscovered,
    };
  }

  factory ClueNode.fromJson(Map<String, dynamic> json) {
    return ClueNode(
      id: json['id'] as String,
      titleEn: json['titleEn'] as String,
      titleSk: json['titleSk'] as String,
      descriptionEn: json['descriptionEn'] as String,
      descriptionSk: json['descriptionSk'] as String,
      category: json['category'] as String,
      isDiscovered: json['isDiscovered'] as bool? ?? false,
    );
  }
}

class ClueEdge {
  final String sourceId;
  final String targetId;
  final String relationType;
  final double confidenceScore;

  ClueEdge({
    required this.sourceId,
    required this.targetId,
    required this.relationType,
    required this.confidenceScore,
  });

  Map<String, dynamic> toJson() {
    return {
      'sourceId': sourceId,
      'targetId': targetId,
      'relationType': relationType,
      'confidenceScore': confidenceScore,
    };
  }

  factory ClueEdge.fromJson(Map<String, dynamic> json) {
    return ClueEdge(
      sourceId: json['sourceId'] as String,
      targetId: json['targetId'] as String,
      relationType: json['relationType'] as String,
      confidenceScore: (json['confidenceScore'] as num).toDouble(),
    );
  }
}

class ClueGraph {
  final Map<String, ClueNode> _nodes = {};
  final List<ClueEdge> _edges = [];

  List<ClueNode> get nodes => _nodes.values.toList();
  List<ClueEdge> get edges => List.unmodifiable(_edges);

  void addNode(ClueNode node) {
    _nodes[node.id] = node;
  }

  void addEdge(ClueEdge edge) {
    _edges.add(edge);
  }

  List<ClueNode> getConnectedClues(String clueId) {
    final connectedIds = <String>{};
    for (final edge in _edges) {
      if (edge.sourceId == clueId) {
        connectedIds.add(edge.targetId);
      } else if (edge.targetId == clueId) {
        connectedIds.add(edge.sourceId);
      }
    }
    
    final result = <ClueNode>[];
    for (final id in connectedIds) {
      final node = _nodes[id];
      if (node != null) {
        result.add(node);
      }
    }
    return result;
  }

  List<ClueEdge> findContradictions() {
    return _edges.where((edge) => edge.relationType == 'contradiction').toList();
  }

  String serializeToJson() {
    final map = {
      'nodes': _nodes.values.map((n) => n.toJson()).toList(),
      'edges': _edges.map((e) => e.toJson()).toList(),
    };
    return jsonEncode(map);
  }

  static ClueGraph deserializeFromJson(String jsonString) {
    final map = jsonDecode(jsonString) as Map<String, dynamic>;
    final graph = ClueGraph();
    
    final nodesList = map['nodes'] as List<dynamic>? ?? [];
    for (final nodeData in nodesList) {
      graph.addNode(ClueNode.fromJson(nodeData as Map<String, dynamic>));
    }
    
    final edgesList = map['edges'] as List<dynamic>? ?? [];
    for (final edgeData in edgesList) {
      graph.addEdge(ClueEdge.fromJson(edgeData as Map<String, dynamic>));
    }
    
    return graph;
  }
}
