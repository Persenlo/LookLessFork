import { NodeCtrl } from "../../../Class/NodeCtrl"
import { NavDes } from "../../component/base/NavAnimateBaseV2"
import { CPUUsageParam } from "../../component/common/performance/CPU"
import { TextTimeParam } from "../../component/common/time"
import { ComponentOption, ComponentPreview } from "./ComponentPreview"


@Builder
export function Component_TimeBuilder(){
  ComponentPreview({
    nodes:[
    {
      title:"样式一",
      node:new NodeCtrl(new TextTimeParam("Vertical_text2bottom:2")),
      description:''
    },{
    title:"样式二",
    node:new NodeCtrl(new TextTimeParam("Vertical_text2middle:2")),
    description:''
  },{
    title:"样式三",
    node:new NodeCtrl(new TextTimeParam("Horizon_normal:2")),
    description:''
  },{
    title:"样式四",
    node:new NodeCtrl(new TextTimeParam("Horizon_mutiple:2")),
    description:''
  },{
    title:"样式五",
    node:new NodeCtrl(new TextTimeParam("Horizon_timeAndDate:2")),
    description:''
  },{
    title:"样式六",
    node:new NodeCtrl(new TextTimeParam("Horizon_date2left:2")),
    description:''
  },{
    title:"样式七",
    node:new NodeCtrl(new TextTimeParam("Horizon_dateInTime:2")),
    description:''
  },{
    title:"样式八",
    node:new NodeCtrl(new TextTimeParam("Horizon_mess:2")),
    description:''
  },
  ],
    onAdd:(node)=>{
      (node.param as TextTimeParam).effect.radius = 40
    }
  })
}

@Builder
export function Component_PerformanceBuilder(){
  ComponentPreview({
    nodes:[
      {
        title:"CPU",
        node:new NodeCtrl(new CPUUsageParam()),
        description:''
      }
    ],
    onAdd:(node)=>{
    }
  })
}


