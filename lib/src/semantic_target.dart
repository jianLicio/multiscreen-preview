import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Describes an element, never a device coordinate or a mutable input value.
class SemanticTarget {
  const SemanticTarget({
    required this.identifier,
    required this.label,
    required this.hint,
    required this.tooltip,
    required this.textField,
  });

  factory SemanticTarget.fromNode(SemanticsNode node) {
    final data = node.getSemanticsData();
    // Flutter can put a control's identifier on its enclosing Semantics
    // node while keeping its tap handler on a child. Match within that scope.
    var identifier = data.identifier;
    var ancestor = node.parent;
    while (identifier.isEmpty && ancestor != null) {
      identifier = ancestor.getSemanticsData().identifier;
      ancestor = ancestor.parent;
    }
    return SemanticTarget(
      identifier: identifier,
      label: data.label,
      hint: data.hint,
      tooltip: data.tooltip,
      textField: data.flagsCollection.isTextField,
    );
  }

  factory SemanticTarget.fromJson(Map<String, dynamic> json) => SemanticTarget(
    identifier: json['identifier'] as String,
    label: json['label'] as String,
    hint: json['hint'] as String,
    tooltip: json['tooltip'] as String,
    textField: json['textField'] as bool,
  );

  final String identifier;
  final String label;
  final String hint;
  final String tooltip;
  final bool textField;

  bool get isNamed =>
      identifier.isNotEmpty ||
      label.isNotEmpty ||
      hint.isNotEmpty ||
      tooltip.isNotEmpty;

  bool matches(SemanticsNode node) {
    final other = SemanticTarget.fromNode(node);
    if (identifier.isNotEmpty) {
      return identifier == other.identifier && textField == other.textField;
    }
    return label == other.label &&
        hint == other.hint &&
        tooltip == other.tooltip &&
        textField == other.textField;
  }

  Map<String, Object> toJson() => {
    'identifier': identifier,
    'label': label,
    'hint': hint,
    'tooltip': tooltip,
    'textField': textField,
  };
}

class SyncElement {
  const SyncElement(this.node, this.bounds);

  final SemanticsNode node;
  final Rect bounds;

  SemanticTarget get target => SemanticTarget.fromNode(node);

  bool supports(SemanticsAction action) =>
      node.getSemanticsData().hasAction(action);

  void perform(SemanticsAction action, [Object? arguments]) =>
      node.owner!.performAction(node.id, action, arguments);
}

/// Uses the current semantics and viewport after every resize/fold, without
/// requesting any device configuration change or scrolling hidden controls in.
class SyncSemantics {
  List<SyncElement> elements() {
    final result = <SyncElement>[];
    for (final view in WidgetsBinding.instance.renderViews) {
      final root = view.owner?.semanticsOwner?.rootSemanticsNode;
      if (root == null) continue;
      final viewport = Offset.zero & view.size;
      void visit(SemanticsNode node) {
        final data = node.getSemanticsData();
        if (data.flagsCollection.isHidden || node.isMergedIntoParent) return;
        final bounds = WidgetsBinding.instance
            .getRectOfSemanticsNodeInViewCoordinates(
              view.flutterView.viewId,
              node.id,
            );
        if (bounds != null && !bounds.isEmpty && viewport.overlaps(bounds)) {
          result.add(SyncElement(node, bounds));
        }
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(root);
    }
    return result;
  }

  SyncElement? at(Offset position, SemanticsAction action) {
    final candidates =
        elements()
            .where(
              (item) => item.bounds.contains(position) && item.supports(action),
            )
            .toList()
          ..sort(
            (a, b) => (a.bounds.width * a.bounds.height).compareTo(
              b.bounds.width * b.bounds.height,
            ),
          );
    return candidates.firstOrNull;
  }

  SyncElement? resolve(SemanticTarget target, SemanticsAction action) {
    // Unnamed scroll regions may be used only when there is exactly one.
    // Unnamed buttons never fall back to ordinal positions or coordinates.
    if (!target.isNamed && !isScrollAction(action)) return null;
    final matches = elements()
        .where((item) => item.supports(action) && target.matches(item.node))
        .toList();
    return matches.length == 1 ? matches.single : null;
  }

  EditableTextState? editableFor(SyncElement element) {
    final matches = <EditableTextState>[];
    void visit(Element current) {
      if (current is StatefulElement && current.state is EditableTextState) {
        final state = current.state as EditableTextState;
        final render = state.renderEditable;
        if (render.attached && render.hasSize) {
          final bounds = MatrixUtils.transformRect(
            render.getTransformTo(null),
            Offset.zero & render.size,
          );
          if (element.bounds.contains(bounds.center)) matches.add(state);
        }
      }
      current.visitChildren(visit);
    }

    final root = WidgetsBinding.instance.rootElement;
    if (root != null) visit(root);
    return matches.length == 1 ? matches.single : null;
  }

  SyncElement? focusedField() {
    final matches = elements().where((element) {
      final flags = element.node.getSemanticsData().flagsCollection;
      return flags.isTextField && flags.isFocused == Tristate.isTrue;
    }).toList();
    return matches.length == 1 ? matches.single : null;
  }

  static bool isScrollAction(SemanticsAction action) => const {
    SemanticsAction.scrollUp,
    SemanticsAction.scrollDown,
    SemanticsAction.scrollLeft,
    SemanticsAction.scrollRight,
  }.contains(action);
}
