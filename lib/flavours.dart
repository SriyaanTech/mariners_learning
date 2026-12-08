enum Flavour { DEMO, LIVE }

class F {
  static Flavour? appFlavour;

  static String get title {
    switch (appFlavour) {
        case Flavour.DEMO:
        return "Mariners Learning DEMO";
      case Flavour.LIVE:
        return "Mariners Learning ";
      default:
        return "Mariners Learning  DEMO";
    }
  }
}
