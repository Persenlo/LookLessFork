// import { getPath, openSync, CSVReaderBuilder, CSVParser, CSVWriter } from '@ohos/opencsv';
// import { XContext } from '../base/XContext';
// import { NamedPerson, __NamedForm__ } from './NamedForm';
// import File from '@system.file';
//
// export class NamedFormCsvIO {
//   static async readCsvFirstColumn(filePath: string, fileName: string) {
//     // 读取 CSV 文件内容
//     let rd = openSync(filePath, fileName/* csv文件名 */, 0o2);
//     let readerBuilder: CSVReaderBuilder = new CSVReaderBuilder(rd);
//     let readerbuildcsv = readerBuilder
//       .withCSVParser(new CSVParser())
//       .buildCSVReader();
//     let lines: Array<Array<string>> = [];
//     lines = readerbuildcsv.readAll(); // 读取csv文件中所有数据
//     //console.log(lines.toString());
//     XContext.toast(lines.toString())
//     /* [
//      *  [1,'张三',18]
//      *  [2,'李四',19]
//      *  [3,'王五',20]
//      *  [4,'赵六',21]
//      *               ]
//      */
//     readerbuildcsv.close(); //读取关闭
//     lines.forEach((item) => {
//       if (item.length === 1) {
//         __NamedForm__.add(new NamedPerson(item[0]));
//       } else if (item.length > 1) {
//         __NamedForm__.add(new NamedPerson(item[0], item[1].toLowerCase() === 'true'));
//       }
//     })
//   }
//
//   static write(filePath: string, fileName: string) {
//     let fd = openSync(filePath, fileName, 0o2 | 0o100, 0o666);
//     let writer = new CSVWriter(fd);
//     __NamedForm__.persons.forEach((person) => {
//       writer.writeNext([person.name, `${person.arrive}`], true);
//     });
//     writer.close(); // 写入关闭
//   }
// }