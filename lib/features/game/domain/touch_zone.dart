enum TouchZone {
  left,
  right;

  bool get isLeft => this == TouchZone.left;
  bool get isRight => this == TouchZone.right;
}

