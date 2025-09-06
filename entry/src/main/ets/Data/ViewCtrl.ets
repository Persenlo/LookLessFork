import { Desktop } from '../Class/Desktop'

@ObservedV2
export class ViewCtrl{
  @Trace static deskCurrant:Desktop = new Desktop()
}