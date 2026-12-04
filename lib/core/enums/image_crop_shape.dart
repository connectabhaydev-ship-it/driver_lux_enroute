/// Shape of the image crop frame.
enum ImageCropShape {
  rectangle,
  circle;

  bool get isCircle => this == circle;
}
