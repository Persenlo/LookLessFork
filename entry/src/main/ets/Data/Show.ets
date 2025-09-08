import { promptAction } from "@kit.ArkUI";
const TAG = 'Show'

/**
 * 开关统一管理实例
 */
@ObservedV2
export default class Show{
  /**
   * 非常亮组件是否显示
   * */
  @Trace static preview: boolean = false;

  /**
   * 侧边栏开关
   */
  @Trace static SideBar: boolean = false; //侧边栏开关

  /**
   * 侧边栏功能区背景开关
   */
  @Trace static SideBarBack: boolean = false;

  /**
   * 侧边栏所属模态页面统一开关
   */
  @Trace static SideSheet: boolean = false;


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
    Show.SideBar = false;
    Show.SideSheet = false;
  }
}

