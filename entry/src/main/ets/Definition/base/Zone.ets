import { cLog } from "../../Util/cLog"
import { Dot } from "./Point"

const TAG = "Zone"

export namespace Zone{
  /**
   * 描述一个有位置信息的矩形
   * @param TL 左上角顶点坐标
   * @param BL 左下角顶点坐标
   * @param BR 右下角顶点坐标
   * @param TR 右上角顶点坐标
   **/
  export interface rectangle{
    TL:Dot.Point,
    BR:Dot.Point
  }

  export function createRectangle():rectangle{
    return {
      TL: Dot.emptyDot(),
      BR: Dot.emptyDot()
    }
  }

  export function clone(r:rectangle):rectangle{
    return {
      TL: Dot.clone(r.TL),
      BR: Dot.clone(r.BR)
    }
  }

  export function equal(r1:rectangle,r2:rectangle){
    if (r1.TL != r2.TL) { return false }
    if (r1.BR != r2.BR) { return false }
    return true
  }

  /**
   * 取两矩形交集
   * @param r1 矩形1
   * @param r2 矩形2
   * @returns 交集
   **/
  export function intersect(r1:rectangle, r2:rectangle): rectangle | undefined {
    // 提取矩形1的边界
    const left1 = r1.TL.x;
    const right1 = r1.BR.x;
    const top1 = r1.TL.y;
    const bottom1 = r1.BR.y;

    // 提取矩形2的边界
    const left2 = r2.TL.x;
    const right2 = r2.BR.x;
    const top2 = r2.TL.y;
    const bottom2 = r2.BR.y;

    // 计算交集边界
    const intersectLeft = Math.max(left1, left2);
    const intersectRight = Math.min(right1, right2);
    const intersectTop = Math.max(top1, top2);
    const intersectBottom = Math.min(bottom1, bottom2);

    // 判断是否存在有效交集
    if (intersectLeft >= intersectRight || intersectTop >= intersectBottom) {
      return undefined;
    }

    // 构造交集矩形
    return {
      TL: {x: intersectLeft, y: intersectTop},
      BR: {x: intersectRight, y: intersectBottom}
    };
  }

  /**
   * 将两矩形相交的部分从矩形2中删去，将矩形2剩下的部分以矩形数组的形式返回
   * @param r1 矩形1
   * @param r2 矩形2
   * @returns 多个矩形
   **/
  export function disjoint(r1: rectangle, r2: rectangle): rectangle[] | undefined {
    const intersection = intersect(r1, r2);
    if (!intersection) {
      return [Zone.clone(r2)];
    }

    const r2Left = r2.TL.x;
    const r2Right = r2.BR.x;
    const r2Top = r2.TL.y;
    const r2Bottom = r2.BR.y;

    const interLeft = intersection.TL.x;
    const interRight = intersection.BR.x;
    const interTop = intersection.TL.y;
    const interBottom = intersection.BR.y;

    const result: rectangle[] = [];

    // 左侧剩余区域
    if (r2Left < interLeft) {
      result.push({
        TL: {x: r2Left, y: r2Top},
        BR: {x: interLeft, y: r2Bottom}
      });
    }

    // 右侧剩余区域
    if (interRight < r2Right) {
      result.push({
        TL: {x: interRight, y: r2Top},
        BR: {x: r2Right, y: r2Bottom},
      });
    }

    // 上方剩余区域
    if (r2Top < interTop) {
      result.push({
        TL: {x: r2Left, y: r2Top},
        BR: {x: r2Right, y: interTop},
      });
    }

    // 下方剩余区域
    if (interBottom < r2Bottom) {
      result.push({
        TL: {x: r2Left, y: interBottom},
        BR: {x: r2Right, y: r2Bottom}
      });
    }

    return result.length > 0 ? result : undefined;
  }

  /**
   * 判断一点是否处于矩形内
   * @param r 矩形
   * @param p 点
   * @param axis 坐标轴方向
   * @returns boolean
   **/
  export function into(r:rectangle,p:Dot.Point,axis?:Dot.Axis){
    let fQ:Dot.Quadrant = 4
    let sQ:Dot.Quadrant = 2
    if(axis != undefined) {
      if (axis.x && axis.y) {
        fQ = 4
        sQ = 2
      }
      if (!axis.x && axis.y) {
        fQ = 3
        sQ = 1
      }
      if (!axis.x && !axis.y) {
        fQ = 2
        sQ = 4
      }
      if (axis.x && !axis.y) {
        fQ = 1
        sQ = 3
      }
    }
    const f = Dot.judge(p,r.TL,fQ)
    const s = Dot.judge(p,r.BR,sQ)
    // cLog.info(TAG,`r f:${Dot.judge(p,r.TL)},s:${Dot.judge(p,r.BR)}`)
    // cLog.info(TAG,`f:${f},s:${s}`)
    return f&&s
  }

  export function contain(that:rectangle,goal:rectangle,axis?:Dot.Axis){
    const Tl = into(goal,that.TL,axis)
    const BR = into(goal,that.BR,axis)

    return Tl&&BR
  }
}