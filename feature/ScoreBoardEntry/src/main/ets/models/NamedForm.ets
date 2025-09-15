// import { XContext } from "../base/XContext";
// import { NamedFormCsvIO } from "./NamedFormCsvIO";
// import { __Ability__ } from "./__Global__";
// import { fileIo as fs, WriteOptions } from '@kit.CoreFileKit';
//
// @ObservedV2
// export class NamedForm {
//   @Trace title: ResourceStr = $r('app.string.named')
//   persons: NamedPerson[] = []
//   @Trace personCount: number = 0
//
//   add(person?: NamedPerson) {
//     this.persons.push((person ? person : new NamedPerson(`No.${this.persons.length + 1}`)));
//     this.personCount++;
//   }
//
//   constructor(count: number = 0) {
//     for (let i = 0; i < count; i++) {
//       this.persons.push(new NamedPerson(`No.${i + 1}`));
//     }
//   }
//
//   reset() {
//     this.title = XContext.getStringFromResource($r('app.string.empty_named_table'));
//     this.persons = [];
//   }
//
//   delete(indexes: number[]) {
//     indexes.forEach((index) => {
//       __NamedForm__.persons.splice(index, 1);
//     })
//     __Ability__.lazyForEachNamedData.setData(__NamedForm__.persons);
//     this.personCount -= indexes.length;
//     XContext.toast(XContext.mergeResourceStrings($r('app.string.delete_person_first'), indexes.length.toString(),
//       $r('app.string.delete_person_end')));
//   }
//
//   @Monitor('title','personCount')
//   save() {
//     if (!fs.accessSync(XContext.getFilesDir() + '/NamedForm/')) {
//       fs.mkdirSync(XContext.getFilesDir() + '/NamedForm/');
//     }
//     NamedFormCsvIO.write(XContext.getFilesDir() + '/NamedForm/', __NamedForm__.title + '.csv');
//   }
// }
//
// @ObservedV2
// export class NamedPerson {
//   @Trace name: string
//   @Trace arrive: boolean
//   @Trace UIOffset: number = 100
//   @Trace UIOpacity: number = 0.1
//   @Trace UIScale: number = 0.3
//
//   constructor(name: string, arrive: boolean = false) {
//     this.name = name;
//     this.arrive = arrive;
//   }
//
//   setArrive() {
//     this.arrive = !this.arrive;
//   }
//
//   @Monitor('arrive','name')
//   save() {
//     if (!fs.accessSync(XContext.getFilesDir() + '/NamedForm/')) {
//       fs.mkdirSync(XContext.getFilesDir() + '/NamedForm/');
//     }
//     NamedFormCsvIO.write(XContext.getFilesDir() + '/NamedForm/', __NamedForm__.title + '.csv');
//   }
// }
//
// export let __NamedForm__ = new NamedForm();