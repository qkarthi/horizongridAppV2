enum ScreenTypeEnum { sm, md, lg }

enum TemplateEnum { HGWWSV1_0, HGWC3P1MV1_0, generic, CODE_01, HGWC3P2MV1_0 }

extension TemplateEnumExtension on TemplateEnum {
  String get value {
    switch (this) {
      case TemplateEnum.HGWWSV1_0:
        return 'HGWWSV1.0';
      case TemplateEnum.HGWC3P1MV1_0:
        return 'HGWC3P1MV1.0';
      case TemplateEnum.generic:
        return 'generic';
      case TemplateEnum.CODE_01:
        return 'CODE-01';
      case TemplateEnum.HGWC3P2MV1_0:
        return 'HGWC3P2MV1.0';
    }
  }
}
