export interface BreakPointData<T> {
  sm: T,
  md: T,
  lg: T,
  xl?: T
}

@ObservedV2
class XBreakPointModel {
  @Trace currentBreakPoint: string = 'md'
  private lastBreakPoint: string = 'md'
  @Trace isXL: boolean = false
  @Trace isXM: boolean = false

  public value<T>(bp: BreakPointData<T>) {
    if (bp.xl && this.isXL) {
      return bp.xl;
    }
    switch (this.currentBreakPoint) {
      case 'md':
        return bp.md;
      case 'lg':
        return bp.lg;
      case 'sm':
      default:
        return bp.sm;
    }
  }

  public sm() {
    return this.currentBreakPoint === 'sm';
  }

  public md() {
    return this.currentBreakPoint === 'md';
  }

  public lg() {
    return this.currentBreakPoint === 'lg';
  }

  public smallerThanLg() {
    return this.currentBreakPoint === 'sm' || this.currentBreakPoint === 'md';
  }

  public biggerThanSm() {
    return this.currentBreakPoint === 'md' || this.currentBreakPoint === 'lg';
  }

  @Monitor('currentBreakPoint')
  onCurrentBreakPointUpdateInCanvasPC() {
    // if (this.lastBreakPoint === 'sm' && this.currentBreakPoint != 'sm') {
    //   // 强制刷新调色盘
    //   const temp = __ColorPicker__.colorSelected;
    //   __ColorPicker__.colorSelected = (temp + 1) % 9;
    //   setTimeout(() => {
    //     __ColorPicker__.colorSelected = temp;
    //   }, 100);
    // }
    // if (XBreakPoint.currentBreakPoint === 'sm' && this.lastBreakPoint != 'sm') {
    //   __Canvas__.mainToolActivateIndex -= 2;
    // } else if (XBreakPoint.currentBreakPoint != 'sm' && this.lastBreakPoint === 'sm') {
    //   __Canvas__.mainToolActivateIndex += 2;
    // }
    this.lastBreakPoint = XBreakPoint.currentBreakPoint;
  }
}

export let XBreakPoint = new XBreakPointModel();
