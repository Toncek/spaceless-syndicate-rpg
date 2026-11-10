import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/clue_graph_model.dart';

void main() {
  group('ClueGraph', () {
    late ClueGraph graph;
    late ClueNode node1;
    late ClueNode node2;
    late ClueNode node3;

    setUp(() {
      graph = ClueGraph();
      node1 = ClueNode(
        id: 'node1',
        titleEn: 'Title 1',
        titleSk: 'Titul 1',
        descriptionEn: 'Desc 1',
        descriptionSk: 'Popis 1',
        category: 'physical',
      );
      node2 = ClueNode(
        id: 'node2',
        titleEn: 'Title 2',
        titleSk: 'Titul 2',
        descriptionEn: 'Desc 2',
        descriptionSk: 'Popis 2',
        category: 'linguistic',
        isDiscovered: true,
      );
      node3 = ClueNode(
        id: 'node3',
        titleEn: 'Title 3',
        titleSk: 'Titul 3',
        descriptionEn: 'Desc 3',
        descriptionSk: 'Popis 3',
        category: 'testimony',
      );
    });

    test('addNode adds a node to the graph', () {
      graph.addNode(node1);
      expect(graph.nodes.length, 1);
      expect(graph.nodes.first.id, 'node1');
    });

    test('addEdge adds an edge to the graph', () {
      graph.addNode(node1);
      graph.addNode(node2);
      
      final edge = ClueEdge(
        sourceId: 'node1',
        targetId: 'node2',
        relationType: 'supports',
        confidenceScore: 0.8,
      );
      
      graph.addEdge(edge);
      expect(graph.edges.length, 1);
      expect(graph.edges.first.sourceId, 'node1');
      expect(graph.edges.first.targetId, 'node2');
    });

    test('getConnectedClues returns correctly connected nodes', () {
      graph.addNode(node1);
      graph.addNode(node2);
      graph.addNode(node3);
      
      graph.addEdge(ClueEdge(sourceId: 'node1', targetId: 'node2', relationType: 'supports', confidenceScore: 0.9));
      graph.addEdge(ClueEdge(sourceId: 'node3', targetId: 'node1', relationType: 'contradiction', confidenceScore: 0.7));
      
      final connectedTo1 = graph.getConnectedClues('node1');
      expect(connectedTo1.length, 2);
      expect(connectedTo1.any((n) => n.id == 'node2'), isTrue);
      expect(connectedTo1.any((n) => n.id == 'node3'), isTrue);
      
      final connectedTo2 = graph.getConnectedClues('node2');
      expect(connectedTo2.length, 1);
      expect(connectedTo2.first.id, 'node1');
    });

    test('findContradictions returns edges with relationType contradiction', () {
      graph.addEdge(ClueEdge(sourceId: 'node1', targetId: 'node2', relationType: 'supports', confidenceScore: 0.9));
      graph.addEdge(ClueEdge(sourceId: 'node3', targetId: 'node1', relationType: 'contradiction', confidenceScore: 0.7));
      
      final contradictions = graph.findContradictions();
      expect(contradictions.length, 1);
      expect(contradictions.first.sourceId, 'node3');
      expect(contradictions.first.targetId, 'node1');
    });

    test('serializeToJson and deserializeFromJson work correctly', () {
      graph.addNode(node1);
      graph.addNode(node2);
      graph.addEdge(ClueEdge(sourceId: 'node1', targetId: 'node2', relationType: 'supports', confidenceScore: 0.8));
      
      final jsonString = graph.serializeToJson();
      final newGraph = ClueGraph.deserializeFromJson(jsonString);
      
      expect(newGraph.nodes.length, 2);
      expect(newGraph.nodes.any((n) => n.id == 'node1' && n.titleEn == 'Title 1'), isTrue);
      expect(newGraph.nodes.any((n) => n.id == 'node2' && n.isDiscovered == true), isTrue);
      
      expect(newGraph.edges.length, 1);
      expect(newGraph.edges.first.sourceId, 'node1');
      expect(newGraph.edges.first.targetId, 'node2');
      expect(newGraph.edges.first.relationType, 'supports');
      expect(newGraph.edges.first.confidenceScore, 0.8);
    });
  });
}
