import 'dart:convert';

class PinnedEvidenceItem {
  final String id;
  final String title;
  double xPos;
  double yPos;
  final String type;
  bool isPinned;
  bool isDeductionSolved;

  PinnedEvidenceItem({
    required this.id,
    required this.title,
    required this.xPos,
    required this.yPos,
    required this.type,
    this.isPinned = false,
    this.isDeductionSolved = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'xPos': xPos,
      'yPos': yPos,
      'type': type,
      'isPinned': isPinned,
      'isDeductionSolved': isDeductionSolved,
    };
  }

  factory PinnedEvidenceItem.fromJson(Map<String, dynamic> json) {
    return PinnedEvidenceItem(
      id: json['id'] as String,
      title: json['title'] as String,
      xPos: (json['xPos'] as num).toDouble(),
      yPos: (json['yPos'] as num).toDouble(),
      type: json['type'] as String,
      isPinned: json['isPinned'] as bool? ?? false,
      isDeductionSolved: json['isDeductionSolved'] as bool? ?? false,
    );
  }
}

class EvidenceStringLink {
  final String fromId;
  final String toId;
  final String colorHex;
  bool isVerifiedLink;

  EvidenceStringLink({
    required this.fromId,
    required this.toId,
    required this.colorHex,
    this.isVerifiedLink = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'fromId': fromId,
      'toId': toId,
      'colorHex': colorHex,
      'isVerifiedLink': isVerifiedLink,
    };
  }

  factory EvidenceStringLink.fromJson(Map<String, dynamic> json) {
    return EvidenceStringLink(
      fromId: json['fromId'] as String,
      toId: json['toId'] as String,
      colorHex: json['colorHex'] as String,
      isVerifiedLink: json['isVerifiedLink'] as bool? ?? false,
    );
  }
}

class PinboardBoardState {
  final Map<String, PinnedEvidenceItem> _pins = {};
  final List<EvidenceStringLink> _links = [];

  List<PinnedEvidenceItem> get pins => _pins.values.toList();
  List<EvidenceStringLink> get links => List.unmodifiable(_links);

  void addPin(PinnedEvidenceItem pin) {
    _pins[pin.id] = pin;
  }

  void movePin(String id, double x, double y) {
    final pin = _pins[id];
    if (pin != null) {
      // Clamping limits (assuming standard board size or logic based on requirements)
      pin.xPos = x.clamp(0.0, 1000.0); // Arbitrary upper bounds for now, typically 0 to boardWidth
      pin.yPos = y.clamp(0.0, 1000.0);
    }
  }

  void connectPins(String fromId, String toId, {String colorHex = '#FF0000'}) {
    if (_pins.containsKey(fromId) && _pins.containsKey(toId)) {
      _links.add(EvidenceStringLink(fromId: fromId, toId: toId, colorHex: colorHex));
    }
  }

  bool verifyDeduction(List<String> expectedConnectedIds) {
    // Basic verification: Check if all expected ids are somehow connected in the graph
    // For simplicity, we just check if links exist between these items.
    
    // Create an adjacency list
    final adj = <String, Set<String>>{};
    for (final link in _links) {
      adj.putIfAbsent(link.fromId, () => {}).add(link.toId);
      adj.putIfAbsent(link.toId, () => {}).add(link.fromId); // Undirected
    }

    // Check if the expected ids form a connected component
    if (expectedConnectedIds.isEmpty) return true;
    
    final startId = expectedConnectedIds.first;
    if (!adj.containsKey(startId)) return false;

    final visited = <String>{};
    final queue = [startId];
    visited.add(startId);

    while (queue.isNotEmpty) {
      final curr = queue.removeAt(0);
      for (final neighbor in adj[curr] ?? <String>{}) {
        if (!visited.contains(neighbor) && expectedConnectedIds.contains(neighbor)) {
          visited.add(neighbor);
          queue.add(neighbor);
        }
      }
    }

    final isSolved = expectedConnectedIds.every((id) => visited.contains(id));
    
    if (isSolved) {
        for (var id in expectedConnectedIds) {
            _pins[id]?.isDeductionSolved = true;
        }
        for (var link in _links) {
            if (expectedConnectedIds.contains(link.fromId) && expectedConnectedIds.contains(link.toId)) {
                link.isVerifiedLink = true;
            }
        }
    }
    return isSolved;
  }

  String serializeToJson() {
    final map = {
      'pins': _pins.values.map((p) => p.toJson()).toList(),
      'links': _links.map((l) => l.toJson()).toList(),
    };
    return jsonEncode(map);
  }

  static PinboardBoardState deserializeFromJson(String jsonString) {
    final map = jsonDecode(jsonString) as Map<String, dynamic>;
    final board = PinboardBoardState();
    
    final pinsList = map['pins'] as List<dynamic>? ?? [];
    for (final pinData in pinsList) {
      board.addPin(PinnedEvidenceItem.fromJson(pinData as Map<String, dynamic>));
    }
    
    final linksList = map['links'] as List<dynamic>? ?? [];
    for (final linkData in linksList) {
      board._links.add(EvidenceStringLink.fromJson(linkData as Map<String, dynamic>));
    }
    
    return board;
  }
}
