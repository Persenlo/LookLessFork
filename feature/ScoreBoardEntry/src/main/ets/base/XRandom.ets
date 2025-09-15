import { util } from "@kit.ArkTS";

export class XRandom {
  static getRandom(): number {
    return Math.random();
  }

  static getRandomInt(min: number, max: number): number {
    return Math.floor(Math.random() * (max - min)) + min;
  }

  static getRandomFloat(min: number, max: number, precision: number): number {
    let p: number = Math.pow(10, precision)
    return Math.round((Math.random() * (max - min) + min) * p) / p;
  }

  static getRandomNum16String(len: number): string {
    let result: string = '';
    for (let i: number = 0; i < len; i++) {
      let random_num: string = XRandom.getRandomInt(0, 15).toString();
      switch (random_num) {
        case '10':
          random_num = 'a';
          break;
        case '11':
          random_num = 'b';
          break;
        case '12':
          random_num = 'c';
          break;
        case '13':
          random_num = 'd';
          break;
        case '14':
          random_num = 'e';
          break;
        case '15':
          random_num = 'f';
          break;
        default:
          break;
      }
      result += random_num;
    }
    return result;
  }

  static getRandomUuidNString(len: number): string {
    let result: string = '';
    for (let i: number = 0; i < len; i++) {
      let random_num: string = XRandom.getRandomInt(8, 11).toString();
      switch (random_num) {
        case '10':
          random_num = 'a';
          break;
        case '11':
          random_num = 'b';
          break;
        default:
          break;
      }
      result += random_num;
    }
    return result;
  }

  static uuid_maker4(): string {
    let uuid: string = util.generateRandomUUID(true);
    return uuid;
  }
}