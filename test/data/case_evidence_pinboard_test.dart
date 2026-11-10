import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/data/case_evidence_pinboard_model.dart';

void main() {
  group('CaseEvidencePinboardModel Tests', () {
    test('PinnedEvidenceItem JSON roundtrip', () {
      final pin = PinnedEvidenceItem(
        id: 'evidence1',
        title: 'Mysterious Photo',
        xPos: 100.5,
        yPos: 200.0,
        type: 'photo',
        isPinned: true,
        isDeductionSolved: false,
      );

      final json = pin.toJson();
      final decodedPin = PinnedEvidenceItem.fromJson(json);

      expect(decodedPin.id, 'evidence1');
      expect(decodedPin.title, 'Mysterious Photo');
      expect(decodedPin.xPos, 100.5);
      expect(decodedPin.yPos, 200.0);
      expect(decodedPin.type, 'photo');
      expect(decodedPin.isPinned, true);
      expect(decodedPin.isDeductionSolved, false);
    });

    test('EvidenceStringLink JSON roundtrip', () {
      final link = EvidenceStringLink(
        fromId: 'evidence1',
        toId: 'evidence2',
        colorHex: '#FF0000',
        isVerifiedLink: true,
      );

      final json = link.toJson();
      final decodedLink = EvidenceStringLink.fromJson(json);

      expect(decodedLink.fromId, 'evidence1');
      expect(decodedLink.toId, 'evidence2');
      expect(decodedLink.colorHex, '#FF0000');
      expect(decodedLink.isVerifiedLink, true);
    });

    test('PinboardBoardState addPin and movePin with clamping', () {
      final board = PinboardBoardState();
      
      final pin = PinnedEvidenceItem(
        id: 'pin1',
        title: 'Title',
        xPos: 10.0,
        yPos: 20.0,
        type: 'doc',
      );

      board.addPin(pin);
      expect(board.pins.length, 1);
      expect(board.pins.first.xPos, 10.0);

      // Move within bounds
      board.movePin('pin1', 500.0, 500.0);
      expect(board.pins.first.xPos, 500.0);
      expect(board.pins.first.yPos, 500.0);

      // Move out of bounds (assuming 1000 is upper limit)
      board.movePin('pin1', -50.0, 1200.0);
      expect(board.pins.first.xPos, 0.0);
      expect(board.pins.first.yPos, 1000.0);
    });

    test('PinboardBoardState connectPins with validation', () {
      final board = PinboardBoardState();
      
      final pin1 = PinnedEvidenceItem(id: 'pin1', title: '1', xPos: 0, yPos: 0, type: 'a');
      final pin2 = PinnedEvidenceItem(id: 'pin2', title: '2', xPos: 0, yPos: 0, type: 'b');

      board.addPin(pin1);
      
      // Connecting to a non-existent pin should do nothing
      board.connectPins('pin1', 'pin2');
      expect(board.links.isEmpty, true);

      board.addPin(pin2);
      
      // Should work now
      board.connectPins('pin1', 'pin2', colorHex: '#00FF00');
      expect(board.links.length, 1);
      expect(board.links.first.colorHex, '#00FF00');
    });

    test('PinboardBoardState verifyDeduction', () {
      final board = PinboardBoardState();
      
      final pinA = PinnedEvidenceItem(id: 'A', title: 'A', xPos: 0, yPos: 0, type: 't');
      final pinB = PinnedEvidenceItem(id: 'B', title: 'B', xPos: 0, yPos: 0, type: 't');
      final pinC = PinnedEvidenceItem(id: 'C', title: 'C', xPos: 0, yPos: 0, type: 't');

      board.addPin(pinA);
      board.addPin(pinB);
      board.addPin(pinC);

      board.connectPins('A', 'B');

      // Deduction expected on A and B
      bool isSolved = board.verifyDeduction(['A', 'B']);
      expect(isSolved, true);
      expect(board.pins.firstWhere((p) => p.id == 'A').isDeductionSolved, true);
      expect(board.pins.firstWhere((p) => p.id == 'B').isDeductionSolved, true);
      expect(board.links.first.isVerifiedLink, true);

      // Reset
      for (final p in board.pins) {
        p.isDeductionSolved = false;
      }
      for (final l in board.links) {
        l.isVerifiedLink = false;
      }

      // Deduction expected on A, B, and C
      isSolved = board.verifyDeduction(['A', 'B', 'C']);
      expect(isSolved, false); // C is not connected
      expect(board.pins.firstWhere((p) => p.id == 'C').isDeductionSolved, false);
      
      board.connectPins('B', 'C');
      isSolved = board.verifyDeduction(['A', 'B', 'C']);
      expect(isSolved, true);
    });

    test('PinboardBoardState full serialization roundtrip', () {
      final board = PinboardBoardState();
      
      board.addPin(PinnedEvidenceItem(id: 'A', title: 'A', xPos: 10, yPos: 20, type: 'doc'));
      board.addPin(PinnedEvidenceItem(id: 'B', title: 'B', xPos: 30, yPos: 40, type: 'photo'));
      board.connectPins('A', 'B', colorHex: '#123456');

      final jsonString = board.serializeToJson();
      
      final decodedBoard = PinboardBoardState.deserializeFromJson(jsonString);

      expect(decodedBoard.pins.length, 2);
      expect(decodedBoard.links.length, 1);

      final pinA = decodedBoard.pins.firstWhere((p) => p.id == 'A');
      expect(pinA.type, 'doc');
      
      final link = decodedBoard.links.first;
      expect(link.colorHex, '#123456');
    });
  });
}
