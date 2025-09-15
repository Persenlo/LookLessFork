import { XContext } from "../base/XContext";
import { fileIo as fs, WriteOptions } from '@kit.CoreFileKit';
import { ScoreData, ScoreInitData, __ScoreData__ } from "./ScoreData";
import { XFormat } from "../base/XFormat";

export class ScoreSandbox {
  static saveToSandbox(archive: boolean = false) {
    const targetDir = XContext.getFilesDir() + '/Scores/' + __ScoreData__.data.uuid;
    if (!fs.accessSync(targetDir)) {
      try {
        fs.mkdirSync(targetDir, true);
      } catch (err) {
        return;
      }
    }
    let filePath = XContext.getFilesDir() + '/Scores/' + __ScoreData__.data.uuid + '/scoreInfo.json';
    let randomAccessFile =
      fs.createRandomAccessFileSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE | fs.OpenMode.TRUNC);
    let writeOption: WriteOptions = {
      encoding: 'utf-8'
    };
    randomAccessFile.writeSync(JSON.stringify(__ScoreData__.data.getInitData()), writeOption);
    randomAccessFile.close();
    if (archive) {
      let filePath = XContext.getFilesDir() + '/Scores/' + __ScoreData__.data.uuid + '/' + 'ARCHIVE';
      let randomAccessFile = fs.createRandomAccessFileSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE);
      let writeOption: WriteOptions = {
        encoding: 'utf-8'
      };
      let bytesWritten = randomAccessFile.writeSync('archive', writeOption);
      randomAccessFile.close();
    }
  }

  static saveToSandboxByScoreData(scoreData: ScoreData, archive: boolean = false) {
    const targetDir = XContext.getFilesDir() + '/Scores/' + scoreData.uuid;
    if (!fs.accessSync(targetDir)) {
      try {
        fs.mkdirSync(targetDir, true);
      } catch (err) {
        return;
      }
    }
    let filePath = XContext.getFilesDir() + '/Scores/' + scoreData.uuid + '/scoreInfo.json';
    let randomAccessFile =
      fs.createRandomAccessFileSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE | fs.OpenMode.TRUNC);
    let writeOption: WriteOptions = {
      encoding: 'utf-8'
    };
    randomAccessFile.writeSync(JSON.stringify(scoreData.getInitData()), writeOption);
    randomAccessFile.close();
    if (archive) {
      let filePath = XContext.getFilesDir() + '/Scores/' + scoreData.uuid + '/' + 'ARCHIVE';
      let randomAccessFile = fs.createRandomAccessFileSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE);
      let writeOption: WriteOptions = {
        encoding: 'utf-8'
      };
      let bytesWritten = randomAccessFile.writeSync('archive', writeOption);
      randomAccessFile.close();
    }
  }

  static readSandbox(): ScoreInitData[] {
    let scoreDataList: ScoreInitData[] = [];
    try {
      if (!fs.accessSync(XContext.getFilesDir() + '/Scores')) {
        return [];
      }
      const fileList =
        fs.listFileSync(XContext.getFilesDir() + '/Scores', { recursion: true, filter: { suffix: ['.json'] } });
      fileList.sort((a: string, b: string) => {
        return fs.statSync(XContext.getFilesDir() + '/Scores' + b).mtime -
        fs.statSync(XContext.getFilesDir() + '/Scores' + a).mtime;
      })
      fileList.forEach((item) => {
        scoreDataList.push(JSON.parse(fs.readTextSync(XContext.getFilesDir() + '/Scores/' + item)));
      });
    } catch (e) {
      XContext.getPromptAction().showToast({ message: e });
    } finally {
      return scoreDataList;
    }
  }

  static getSaveTime(uuid: string) {
    if (!fs.accessSync(XContext.getFilesDir() + '/Scores/' + uuid)) {
      return 'ERROR';
    }
    return XFormat.formatMtime(fs.statSync(XContext.getFilesDir() + '/Scores/' + uuid + '/scoreInfo.json').mtime);
  }
}