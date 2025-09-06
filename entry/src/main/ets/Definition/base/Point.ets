import { cLog } from "../../Util/cLog"

const TAG = "Point"

export namespace Dot{

  export type Quadrant = 0|1|2|3|4

  export interface Point{
    x:number,
    y:number
  }

  export interface Axis{
    x:boolean,
    y:boolean
  }

  export function emptyDot():Point{
    return {
      x:0,
      y:0
    }
  }

  export function clone(d:Point):Point{
    return {
      x:d.x,
      y:d.y
    }
  }

  export function equal(d1:Point ,d2:Point){
    if (d1.x != d2.x) { return false }
    if (d1.y != d2.y) { return false }
    return true
  }

  /**
   * 相减
   * @param p1 减点
   * @param p2 被减点
   * @returns 相减结果
   **/
  export function reduce(p1:Point,p2:Point):Point{
    return{
      x:p1.x - p2.x,
      y:p1.y - p2.y
    }
  }

  /**
   * 相加
   * @param p1 加点
   * @param p2 被加点
   * @returns 相加结果
   **/
  export function plus(p1:Point,p2:Point):Point{
    return{
      x:p1.x + p2.x,
      y:p1.y + p2.y
    }
  }

  /**
   * 判断pos是否处于相对于goal的第几象限内 || 判断pos相对于goal的第几象限内
   * @param pos 被判断点
   * @param goal 相对原点
   * @param quadrant ?判断象限
   * @param axis 描述坐标轴方向，存在此参数时输出的象限会被转换成{x:true,y:true}的绝对象限方向
   * @returns boolean 判断结果 || 1|2|3|4 pos位相对于goal的象限
   **/
  export function judge(pos:Point,goal:Point):Quadrant
  export function judge(pos:Point,goal:Point,quadrant:undefined,axis:Axis):Quadrant
  export function judge(pos:Point,goal:Point,quadrant:Quadrant,axis?:Axis):boolean
  export function judge(pos:Point,goal:Point,quadrant?:Quadrant,axis?:Axis):boolean | Quadrant {

    let raw:Quadrant = 0
    let result:Quadrant = 0
    let dx: number = pos.x - goal.x;
    let dy: number = pos.y - goal.y;

    if (dx > 0 && dy > 0) raw = 1; // 第一象限
    if (dx < 0 && dy > 0) raw = 2; // 第二象限
    if (dx < 0 && dy < 0) raw = 3; // 第三象限
    if (dx > 0 && dy < 0) raw = 4; // 第四象限

    if (axis !== undefined){
      const quadrants:Quadrant[] = [1,2,3,4]
      const ca = (num:number)=>{ return (num<0 ? 4+num : num) as Quadrant }
      let extra = 0
      if ( axis.x && axis.y){ extra = -4 }
      if ( !axis.x && axis.y){ extra = -3 }
      if ( !axis.x && !axis.y){ extra = -2 }
      if ( axis.x && !axis.y){ extra = -1 }
      cLog.error(TAG,`raw: ${raw},extra: ${extra} resu: ${ca(raw + extra - 1)}`)
      result = quadrants[ca(raw + extra - 1)]
    }else {
      result = raw
    }

    if (quadrant !== undefined) {
      return quadrant == result
    }
    return result
  }

}

