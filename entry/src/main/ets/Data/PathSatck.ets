

@ObservedV2
export default class PathSack{
  @Trace static OOBE:NavPathStack = new NavPathStack()

  @Trace static Main:NavPathStack = new NavPathStack()

  //@Trace static In:NavPathStack = new NavPathStack()
  // @Trace static MainStack_out:NavPathStack = new NavPathStack()
  //
  // @Trace static Setting:NavPathStack = new NavPathStack()
  //
  // @Trace static API:NavPathStack = new NavPathStack()
  // @Trace static AgentEdit:NavPathStack = new NavPathStack()
  // @Trace static ChatSet:NavPathStack = new NavPathStack()
  // @Trace static AgentManager:NavPathStack = new NavPathStack()

  // /**
  //  * AgentEdit在非主页时导航使用的页面栈
  //  * 从其他页面导向AgentEdit页面时需将对应页面栈赋值给AgentEditPathStack
  //  * -这样才会在AgentEdit页面中正常跳转到其他页面
  //  */
  // static AgentEditPathStack:NavPathStack = new NavPathStack()
}