## 如何添加一个组件

首先我们得了解文件结构`entry/src/main/ets`是我们的主要工作目录，在`/UI`下存放的是所有UI代码
* `apps` 存放内嵌app入口代码（是的，lookless可以内嵌app，甚至有窗口栏，就是不咋好用）
* `components`存放比较复杂或者能复用的UI组件，反正需要单独维护的UI组件丢进去就是了 
* `effects` 存放复杂UI效果/属性，或者什么UI常量也行
* `pages`存放所有页面

在这些中，组件的代码应存放在`components/common`中，一个组件对应一个文件，如果是一类相近的组件则应放在同一个文件夹中进行管理，里面也可存放其复杂逻辑，参考`performance`

## 写出第一个组件
在这里我们以`closeApp`组件为例
```typescript
// 先导入必要依赖
import { NodeParam } from "../../../Class/NodeParam"
  
// 其余依赖
import { cLog } from "../../../Util/cLog"
import { Personal } from "../../../Data/Personal"
import { XRelativeAlignRules } from "../../../Util/XRelativeAlignRules"
import { XContext } from "../../../Util/XContext"

// 打上正确的TAG，方便使用cLog打日志
const TAG = "closeApp"
```
在Lookless的组件框架中，这个 NodeParam 是一个很重要的基类，它定义了组件的基本数据，且组件数据的持久化也依赖于此类
因此，我们定义一个`CloseAppUsageParam`拓展自`NodeParam`
```typescript
@ObservedV2
export class CloseAppUsageParam extends NodeParam {
  override readonly type: string = "CloseAppUsage" // 定义组件的唯一名，这个是必要步骤！！否则从持久化数据中加载组件时会发生严重bug
  @Trace color: ResourceColor = '#103fb6' // 组件需要持久化的数据

  constructor() {
    super()
    this.size = { width: 4, height: 1.5 } // 必要！组件所占格子的大小
  }
}
```
需要再次说明的是，组件的持久化数据一定要放在这个类中，避免将持久化数据放在struct内。并且数据尽量也是易序列化/反序列化的
做完这些必要工作后就可开写组件UI了
```typescript
@ComponentV2
export struct CloseAppUsage {
  @Require @Param param: CloseAppUsageParam //组件持久化数据通过param引用

  build() {
    RelativeContainer() {
      SymbolGlyph($r('sys.symbol.house_fill'))
        .fontSize(80)
        .fontColor([Personal.ThemeColor])
        .alignRules(XRelativeAlignRules.bottomStart())
        .offset({ x: -10, y: 10 })
        .opacity(0.1)
      Row() {
        Text('一键退出')
          .fontSize(18)
          .fontWeight('bold')

        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.house_fill'))
            .fontSize(20)
            .fontColor([Color.White])
        }
        .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.9 })
        .backgroundColor(Personal.ThemeColor)
        .width(40)
        .height(40)
      }
      .alignRules(XRelativeAlignRules.center())
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
    }
    
    .id(this.param.id) // ID和size这两行固定为此（size必要情况可以改，但 ID 一定要有
    .size({ width: this.param.size.width * 50, height: this.param.size.height * 50 })
      
    .padding(10)
    .backgroundEffect(Personal.backEffect)
    .borderRadius(15)
    .borderWidth(2)
    .borderColor("#27ffffff")
    .clip(true)
    .onClick(() => {
      XContext.kill();
    })
  }
}
```
然后导出一个全局构造函数
```typescript
@Builder
export function CloseAppUsageBuilder(param: NodeParam) {
  CloseAppUsage({ param: param as CloseAppUsageParam })
    .hitTestBehavior(HitTestMode.Transparent)
}
```

### 写完这些，一个组件就差不多了，接下来再整些妙妙小动作
首先，打开`Class/NodeCtrl.ets`，看到`ComponentBuilders` 和 `ParamGenerates`
* `ComponentBuilders` 是用于注册组件构造函数，少了它，组件就无法正常构造并挂载在组件树上
* `ParamGenerates` 用于获取一个可被观察的对象，便于反序列化数据（其实可以不需要这个，但是偷懒先暂时用这个方案，对后续升级不会有影响）

将你的组件Builder和Param依葫芦画瓢添加至这两个数组中即可。

接下来打开`UI/pages/component/data.ets`，添加组件入口
```typescript
@Builder
export function Component_CloseAppBuilder(){
  ComponentPreview({
    title:"一键退出", // 组件入口名
    nodes:[
      {
        title:"一键退出", // 组件名
        node:new NodeCtrl(new CloseAppUsageParam()), // 一个通过NodeCtrl构造的组件节点
        description:'点击就会退出App哦~' // 组件描述
      }
    ],
    onAdd:(node)=>{ //添加成功后回调
    }
  })
}
```
打开`src/main/resources/base/profile/route_map.json`在routerMap中添加以下内容,以便能通过入口进入组件添加页
```json
    {
      "name": "Component_CloseApp",
      "pageSourceFile": "src/main/ets/UI/pages/component/data.ets",
      "buildFunction": "Component_CloseAppBuilder",
      "data": {
        "description": ""
      }
    }
```
最后，打开`UI/pages/component/entry.ets`在`Component_Entry`的`select`里面添加
```typescript
ActionBox({
    icon:$r('sys.symbol.house'),
    title:"一键退出",
    action:()=>{
      PathSack.Main.pop()
      PathSack.Main.pushPathByName("Component_CloseApp",'')
    }
})
```
这样你就成功地添加了一个组件，可以在组件页选择并添加至桌面 ヾ(≧▽≦*)o