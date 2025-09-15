export class XRelativeAlignRules {
  public static topStart(): AlignRuleOption {
    return {
      top: { anchor: '__container__', align: VerticalAlign.Top },
      left: { anchor: '__container__', align: HorizontalAlign.Start }
    }
  }

  public static topCenter(): AlignRuleOption {
    return {
      top: { anchor: '__container__', align: VerticalAlign.Top },
      middle: { anchor: '__container__', align: HorizontalAlign.Center }
    }
  }

  public static topEnd(): AlignRuleOption {
    return {
      top: { anchor: '__container__', align: VerticalAlign.Top },
      right: { anchor: '__container__', align: HorizontalAlign.End }
    }
  }

  public static centerStart(): AlignRuleOption {
    return {
      center: { anchor: '__container__', align: VerticalAlign.Center },
      left: { anchor: '__container__', align: HorizontalAlign.Start }
    }
  }

  public static center(): AlignRuleOption {
    return {
      center: { anchor: '__container__', align: VerticalAlign.Center },
      middle: { anchor: '__container__', align: HorizontalAlign.Center }
    }
  }

  public static centerEnd(): AlignRuleOption {
    return {
      center: { anchor: '__container__', align: VerticalAlign.Center },
      right: { anchor: '__container__', align: HorizontalAlign.End }
    }
  }

  public static bottomStart(): AlignRuleOption {
    return {
      bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
      left: { anchor: '__container__', align: HorizontalAlign.Start }
    }
  }

  public static bottom(): AlignRuleOption {
    return {
      bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
      middle: { anchor: '__container__', align: HorizontalAlign.Center }
    }
  }

  public static bottomEnd(): AlignRuleOption {
    return {
      bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
      right: { anchor: '__container__', align: HorizontalAlign.End }
    }
  }
}