export class XLog {
  private static log: string = ''
  static launchedStartTime = 0
  static launchedFinishTime: number = 0
  static launchedFinishTimeStr: string = ''

  public static add(log: string) {
    XLog.log = XLog.log.concat('\n[' + new Date().toLocaleTimeString() + '] ' + log);
  }

  public static get() {
    return '[' + XLog.launchedFinishTimeStr + '] ' + 'PixelArtisan launched successfully in ' +
    (XLog.launchedFinishTime - XLog.launchedStartTime).toString() + 'ms.' + XLog.log;
  }
}