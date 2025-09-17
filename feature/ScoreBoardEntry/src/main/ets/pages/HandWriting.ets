import { HandwriteComponent, HandwriteController } from '@kit.Penkit';
import { XContext } from '../base/XContext';
import { fileIo as fs, WriteOptions } from '@kit.CoreFileKit';
import { XBreakPoint } from '../base/XBreakPoint';

@ComponentV2
export struct HandWritingComponent {
  controller: HandwriteController = new HandwriteController();
  // Obtain the path for storing handwritten files based on the application storage rules. The following is for reference only.
  initPath: string = this.getUIContext().getHostContext()?.filesDir + '/aa';
  pen: number = 1;
  penWidth: number = 5;
  ballpointPen: number = 2;
  ballpointPenWidth: number = 6;
  pencil: number = 3;
  pencilWidth: number = 6;
  marker: number = 4;
  markerWidth: number = 40;
  highlighterBrush: number = 5;
  highlighterBrushWidth: number = 40;
  mosaic: number = 7;
  mosaicWidth: number = 40;
  rubber: number = 8;
  rubberWidth: number = 40;
  lasso: number = 9;
  laser: number = 10;
  laserWidth: number = 18;

  aboutToAppear() {
    // Set the callback after the save operation is complete during loading.
    this.controller.onLoad(this.callback);
    if (fs.accessSync(XContext.getFilesDir() + '/handWriting')) {
      this.controller.load(XContext.getFilesDir() + '/handWriting');
    }
  }

  // Callback after the handwritten file content is loaded and rendered on the screen. It notifies the access user. You can customize the behavior here.
  callback = () => {
    // User-defined behavior, for example, displaying a user operation guide after a file is loaded
    // XContext.toast('success')
  }

  aboutToDisappear() {
  }

  build() {
    Row() {
      Stack({ alignContent: Alignment.TopStart }) {
        // HandwriteComponent({
        //   handwriteController: this.controller,
        //   defaultPenType: this.lasso,
        //   defaultPenInfo: [{ penType: this.pen, penWidth: this.penWidth },
        //     { penType: this.ballpointPen, penWidth: this.ballpointPenWidth },
        //     { penType: this.pencil, penWidth: this.pencilWidth }, { penType: this.marker, penWidth: this.markerWidth },
        //     { penType: this.highlighterBrush, penWidth: this.highlighterBrushWidth },
        //     { penType: this.mosaic, penWidth: this.mosaicWidth },
        //     { penType: this.rubber, penWidth: this.rubberWidth }, { penType: this.laser, penWidth: this.laserWidth }],
        //   onInit: () => {
        //     // Callback when canvas initialization is complete. In this case, you can call the interface to load and display the note content.
        //     try {
        //       this.controller?.load(this.initPath);
        //     } catch (err) {
        //       console.error(`load failed. Code is ${err.code}, message is ${err.message}`)
        //     }
        //   },
        //   onScale: (scale: number) => {
        //     // Callback method for scaling the canvas. The scaling ratio of the current handwriting control is returned. You can customize the behavior here.
        //   }
        // })
        // Button("save")
        //   .onClick(async () => {
        //     // save.
        //     const path = XContext.getFilesDir() + '/handWriting';
        //     try {
        //       await this.controller?.save(path);
        //     } catch (err) {
        //       console.error(`save failed. Code is ${err.code}, message is ${err.message}`)
        //     }
        //   })
      }
      .width('100%')
    }
    .height('100%')
    .padding({ bottom: XBreakPoint.sm() ? 81 : 0 })
  }
}