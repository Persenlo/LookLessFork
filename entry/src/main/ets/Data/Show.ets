import { promptAction } from "@kit.ArkUI";
const TAG = 'Show'

/**
 * 开关统一管理实例
 */
@ObservedV2
export default class Show{
  /**
   *
   * */
  @Trace static preview: boolean = false;

  /**
   *
   * */
  @Trace static mutiple: boolean = false;

  @Trace static AniOverlay: boolean = false;

  /**
   * 模态页面统一开关
   */
  @Trace static Sheet: boolean = false;


  /**
   * PC布局顶栏置顶按钮状态
   */
  @Trace static isWindowTopmost:boolean = false
  /**
   * PC布局顶栏缩放按钮状态
   */
  @Trace static isWindowMaximize:boolean = false



  /**
   * 关闭侧边栏与其模态页面
   */
  static closeAll(){
    Show.Sheet = false;
  }
}

