import { XAbility } from '../base/XAbility';
import { XAnimation } from '../base/XAnimation';
import { XBreakPoint } from '../base/XBreakPoint';
import { XContext } from '../base/XContext';
import XPreferencesUtil from '../base/XPreferencesUtil';
import { XRandom } from '../base/XRandom';
import { XVibration } from '../base/XVibration';
import { ScoreSandbox } from './ScoreSandbox';
import { __Ability__ } from './__Global__';

export interface ScoreInitData {
  uuid: string;
  title: ResourceStr;
  deductionSystem: boolean; // 是否使用扣分制(true=扣分制, false=加分制)
  allowDeducted: boolean; // 是否允许扣分(在加分制下可能不允许扣分)
  initialScore?: number; // 初始分数(默认0)
  lowestScore?: number; // 最低分数限制(可选)
  highestScore?: number; // 最高分数限制(可选)
  scorePrecision?: number; // 分数精度(小数点后几位，默认0)
  groups: ScoreInitGroup[]; // 分组详细信息(可选)
  scoringItems?: ScoringItem[]; // 评分项列表(可选)
}

// 分组信息
interface ScoreInitGroup {
  groupName: ResourceStr; // 分组名称
  members?: GroupMember[]; // 分组成员(可选)
  scores: number[]; // 当前分数
  bgColor: string;
  fgColor: string;
}

// 分组成员
interface GroupMember {
  memberId: number | string; // 成员ID
  memberName: string; // 成员名称
  role?: string; // 角色/职位(可选)
}

// 评分项
interface ScoringItem {
  itemId: number | string; // 评分项ID
  itemName: string; // 评分项名称
  points: number; // 分值(正数加分，负数扣分)
  description?: string; // 描述(可选)
  category?: string; // 分类(可选)
  maxPerRound?: number; // 每轮最多使用次数(可选)
}

interface GroupIndexPair {
  group: ScoreGroupData;
  index: number;
}

@ObservedV2
export class ScoreGroupData {
  @Trace groupName: ResourceStr; // 分组名称
  @Trace members?: GroupMember[]; // 分组成员(可选)
  @Trace scores: number[]; // 当前分数
  @Trace bgColor: string;
  @Trace fgColor: string;

  constructor(scoreInitGroup: ScoreInitGroup) {
    this.groupName = scoreInitGroup.groupName;
    this.members = scoreInitGroup.members;
    this.scores = scoreInitGroup.scores;
    this.bgColor = scoreInitGroup.bgColor;
    this.fgColor = scoreInitGroup.fgColor;
  }

  copy() {
    return new ScoreGroupData({
      groupName: this.groupName,
      members: this.members,
      scores: [...this.scores],
      bgColor: this.bgColor,
      fgColor: this.fgColor
    })
  }
}

@ObservedV2
export class ScoreGroupsData {
  @Trace data: ScoreGroupData[] = []; // 分组详细信息(可选)
  @Trace size: number = 0;
  @Trace scoreSum: number[] = [];
}

@ObservedV2
export class ScoreData {
  uuid: string;
  @Trace title: ResourceStr;
  @Trace deductionSystem: boolean; // 是否使用扣分制(true=扣分制, false=加分制)
  @Trace allowDeducted: boolean; // 是否允许扣分(在加分制下可能不允许扣分)
  @Trace initialScore: number; // 初始分数(默认0)
  @Trace lowestScore: number; // 最低分数限制(可选)
  @Trace highestScore: number; // 最高分数限制(可选)
  @Trace scorePrecision?: number; // 分数精度(小数点后几位，默认0)
  @Trace groups: ScoreGroupsData = new ScoreGroupsData(); // 分组详细信息(可选)
  @Trace scoringItems?: ScoringItem[]; // 评分项列表(可选)
  archive: boolean = false
  @Trace maxGroupIndex: number = 0

  constructor(scoreData?: ScoreInitData) {
    if (scoreData) {
      this.uuid = scoreData.uuid;
      this.title = scoreData.title;
      this.deductionSystem = scoreData.deductionSystem;
      this.allowDeducted = scoreData.allowDeducted;
      this.initialScore = scoreData.initialScore as number;
      this.lowestScore = scoreData.lowestScore as number;
      this.highestScore = scoreData.highestScore as number;
      this.scorePrecision = scoreData.scorePrecision;
      scoreData.groups.forEach((item) => {
        this.groups.data.push(new ScoreGroupData(item));
      })
      this.groups.size = scoreData.groups.length;
      this.scoringItems = scoreData.scoringItems;
    } else {
      this.title = 'PK';
      this.uuid = XRandom.uuid_maker4();
      this.deductionSystem = false;
      this.allowDeducted = true;
      this.lowestScore = 0;
      this.highestScore = 100;
      this.initialScore = 0;
      const initGroups = [
        new ScoreGroupData({
          groupName: $r('app.string.red_group'),
          scores: [0],
          bgColor: 'rgba(255, 88, 88, 1.00)',
          fgColor: 'rgba(252, 121, 121, 1.00)',
        }),
        new ScoreGroupData({
          groupName: $r('app.string.blue_group'),
          scores: [0],
          bgColor: 'rgba(88, 197, 255, 1.00)',
          fgColor: 'rgba(128, 210, 255, 1.00)',
        }),
        new ScoreGroupData({
          groupName: $r('app.string.green_group'),
          scores: [0],
          bgColor: 'rgba(50, 210, 43, 1.00)',
          fgColor: 'rgba(117, 215, 113, 1.00)',
        }),
        new ScoreGroupData({
          groupName: $r('app.string.yellow_group'),
          scores: [0],
          bgColor: 'rgba(229, 205, 43, 1.00)',
          fgColor: 'rgba(229, 216, 122, 1.00)',
        }),
        new ScoreGroupData({
          groupName: $r('app.string.pink_group'),
          scores: [0],
          bgColor: 'rgba(233, 52, 159, 1.00)',
          fgColor: 'rgba(233, 91, 175, 1.00)',
        }),
        new ScoreGroupData({
          groupName: $r('app.string.purple_group'),
          scores: [0],
          bgColor: 'rgba(186, 40, 212, 1.00)',
          fgColor: 'rgba(190, 74, 210, 1.00)',
        }),
        new ScoreGroupData({
          groupName: $r('app.string.cyan_group'),
          scores: [0],
          bgColor: 'rgba(28, 155, 145, 1.00)',
          fgColor: 'rgba(71, 181, 171, 1.00)',
        }),
        new ScoreGroupData({
          groupName: $r('app.string.orange_group'),
          scores: [0],
          bgColor: 'rgba(245, 139, 25, 1.00)',
          fgColor: 'rgba(243, 171, 108, 1.00)',
        }),
        new ScoreGroupData({
          groupName: $r('app.string.gary_group'),
          scores: [0],
          bgColor: 'rgba(84, 84, 84, 1.00)',
          fgColor: 'rgba(134, 134, 134, 1.00)',
        })
      ]
      if (XPreferencesUtil.prefMap.size > 0) {
        let groupCount: number = XPreferencesUtil.getPreferencesValueSync('ScoreBoard', 'teamCount', 2) as number;
        this.groups.size = groupCount;
        // setTimeout(() => {
        //   XContext.getPromptAction().showToast({ message: groupCount.toString() })
        // }, 1000)
        if (groupCount < 10) {
          this.groups.data = initGroups.slice(0, groupCount);
        } else {
          for (let i = 0; i < groupCount; i++) {
            this.groups.data.push(initGroups[i%9].copy());
            this.groups.data[i].groupName = 'T ' + (i + 1);
          }
        }
      } else {
        this.groups.data = initGroups.slice(0, 2);
        this.groups.size = 2;
      }
    }
    if (this.groups.data.length > 3) {
      __Ability__.lazyGroupData.setData(this.groups.data);
    }
    this.groups.data.forEach((item, index) => {
      this.groups.scoreSum.push(this.getRoundScoreSum(index));
    });
  }

  reCalSum(index: number = this.groups.data[0].scores.length - 1) {
    this.groups.scoreSum[index] = this.getRoundScoreSum(index);
  }

  getMaxScoreGroupIndices(targetIndex: number = this.groups.data[0].scores.length - 1): number[] {
    if (this.groups.data.length === 0) {
      return [];
    }
    // 先找到最大分数
    const maxScore = Math.max(...this.groups.data.map(group => group.scores[targetIndex]));
    // 收集所有分数等于最大分数的组的索引
    return this.groups.data
      .map((group: ScoreGroupData, index: number): GroupIndexPair => ({ group, index })) // 显式定义类型
      .filter((item: GroupIndexPair) => item.group.scores[targetIndex] === maxScore) // 不再使用解构参数
      .map((item: GroupIndexPair) => item.index); // 不再使用解构参数
  }

  getMinScoreGroupIndices(targetIndex: number = this.groups.data[0].scores.length - 1): number[] {
    if (this.groups.data.length === 0) {
      return [];
    }
    // 先找到最小分数
    const minScore = Math.min(...this.groups.data.map(group => group.scores[targetIndex]));
    // 收集所有分数等于最小分数的组的索引
    return this.groups.data
      .map((group: ScoreGroupData, index: number): GroupIndexPair => ({ group, index })) // 显式定义类型
      .filter((item: GroupIndexPair) => item.group.scores[targetIndex] === minScore) // 不再使用解构参数
      .map((item: GroupIndexPair) => item.index); // 不再使用解构参数
  }

  nextTurn() {
    XContext.getPromptAction()
      .showDialog({
        title: $r('app.string.next_turn'), message: $r('app.string.next_turn_des'), buttons: [
          {
            text: $r('app.string.cancel'),
            color: $r('app.color.font_3rd')
          },
          {
            text: $r('app.string.confirm'),
            color: $r('app.color.light')
          }
        ]
      })
      .then((value) => {
        if (value.index === 1) {
          for (let index = 0; index < this.groups.data.length; index++) {
            this.groups.data[index].scores.push(this.deductionSystem ? this.highestScore : this.lowestScore);
          }
        }
      })
  }

  historyStarTrophyCount(groupIndex: number) {
    let count = 0;
    this.groups.data[groupIndex].scores.forEach((item, index) => {
      // if (index === this.groups.data[groupIndex].scores.length - 1) {
      //   return;
      // }
      if (this.getMaxScoreGroupIndices(index).includes(groupIndex)) {
        count++;
      }
    })
    return count;
  }

  getInitData(): ScoreInitData {
    let initGroups: ScoreInitGroup[] = [];
    this.groups.data.forEach((item) => {
      initGroups.push({
        groupName: item.groupName,
        members: item.members,
        scores: item.scores,
        bgColor: item.bgColor,
        fgColor: item.fgColor
      });
    });
    return {
      uuid: this.uuid,
      title: this.title,
      deductionSystem: this.deductionSystem,
      allowDeducted: this.allowDeducted,
      initialScore: this.initialScore,
      lowestScore: this.lowestScore,
      highestScore: this.highestScore,
      scorePrecision: this.scorePrecision,
      groups: initGroups,
      scoringItems: this.scoringItems
    }
  }

  scoreSum(index: number) {
    let result: number = 0;
    this.groups.data[index].scores.forEach((value) => {
      result += value;
    });
    return result;
  }

  winGroupIndex() {
    let result = [0], maxCount = -1; // 初始值改为 -1
    // 第一阶段：比较胜利局数
    this.groups.data.forEach((item, index) => {
      const trophyCount = this.historyStarTrophyCount(index);
      if (trophyCount > maxCount) {
        result = [index];
        maxCount = trophyCount;
      } else if (trophyCount === maxCount) {
        result.push(index);
      }
    });
    // 第二阶段：总分比较（仅当有多个候选时）
    if (result.length > 1) {
      let maxScore = this.scoreSum(result[0]); // 用第一个候选的总分初始化
      let temp: number[] = [result[0]];
      for (let i = 1; i < result.length; i++) {
        const currentIndex = result[i];
        const currentScore = this.scoreSum(currentIndex);
        if (currentScore > maxScore) {
          temp = [currentIndex];
          maxScore = currentScore;
        } else if (currentScore === maxScore) {
          temp.push(currentIndex);
        }
      }
      result = temp;
    }
    return result;
  }

  getRoundScoreSum(index: number) {
    let result = 0;
    let maxScore = -Infinity;
    let maxGroupIndex = 0;

    this.groups.data.forEach((item, groupIndex) => {
      const currentScore = item.scores[index];
      result += currentScore;

      // 正确比较不同组的当前回合分数
      if (currentScore > maxScore) {
        maxScore = currentScore;
        maxGroupIndex = groupIndex; // 记录组的索引
      }
    });

    this.maxGroupIndex = maxGroupIndex;
    return result;
  }
}

@ObservedV2
export class ScoreDataModel {
  @Trace data: ScoreData = new ScoreData();

  reset(data?: ScoreInitData) {
    this.data = data ? new ScoreData(data) : new ScoreData();
  }

  clear() {
    __Ability__.isResetting = true;
    const uuid = this.data.uuid;
    this.reset();
    this.data.uuid = uuid;
    __Ability__.isResetting = false;
  }

  inc(item: ScoreGroupData, index: number) {
    XAnimation.run(() => {
      __ScoreData__.data.groups.data[index].scores[__ScoreData__.data.groups.data[index].scores.length-
        1] =
        Math.min(__ScoreData__.data.groups.data[index].scores[__ScoreData__.data.groups.data[index].scores.length-
          1] + 1, __ScoreData__.data.highestScore);
    }, __ScoreData__.data.groups.size < 4 ? 0 : 200);
    if (__ScoreData__.data.groups.data[index].scores[__ScoreData__.data.groups.data[index].scores.length-1] + 1 >
    __ScoreData__.data.highestScore) {
      XContext.getPromptAction().showToast({ message: $r('app.string.score_top') });
    }
    XVibration.defaultVibration();
    ScoreSandbox.saveToSandbox();
    __ScoreData__.data.reCalSum();
    __Ability__.needUpdateHistory = true;
    //XContext.getPromptAction().showToast({ message: __ScoreData__.data.maxGroupIndex.toString() })
  }

  dec(item: ScoreGroupData, index: number) {
    XAnimation.run(() => {
      __ScoreData__.data.groups.data[index].scores[__ScoreData__.data.groups.data[index].scores.length-
        1] =
        Math.max(__ScoreData__.data.lowestScore,
          __ScoreData__.data.groups.data[index].scores[item.scores.length-1] - 1);
    }, __ScoreData__.data.groups.size < 4 ? 0 : 200);
    XVibration.defaultVibration();
    ScoreSandbox.saveToSandbox();
    __ScoreData__.data.reCalSum();
    __Ability__.needUpdateHistory = true;
    //XContext.getPromptAction().showToast({ message: __ScoreData__.data.maxGroupIndex.toString() })
  }
}

export let __ScoreData__ = new ScoreDataModel()

export class DistributedScoreData {
  json: string | undefined = undefined

  constructor(json: string | undefined) {
    this.json = json;
  }
}