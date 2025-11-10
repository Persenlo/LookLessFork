import { ErrorEvent, MessageEvents, ThreadWorkerGlobalScope, worker } from '@kit.ArkTS';
import { fileUri, fileIo as fs } from '@kit.CoreFileKit';

export interface FileItem{
  name: string
  isFile: boolean
  size: number
  type: string | undefined
  date: number
  path: string
}

const workerPort: ThreadWorkerGlobalScope = worker.workerPort;

/**
 * Defines the event handler to be called when the worker thread receives a message sent by the host thread.
 * The event handler is executed in the worker thread.
 *
 * @param event message data
 */
workerPort.onmessage = (event: MessageEvents) => {
  scanFile(event.data.toString())
};

/**
 * Defines the event handler to be called when the worker receives a message that cannot be deserialized.
 * The event handler is executed in the worker thread.
 *
 * @param event message data
 */
workerPort.onmessageerror = (event: MessageEvents) => {
};

/**
 * Defines the event handler to be called when an exception occurs during worker execution.
 * The event handler is executed in the worker thread.
 *
 * @param event error message
 */
workerPort.onerror = (event: ErrorEvent) => {
};

function scanFile(path:string){
  let file_name_list = fs.listFileSync(path)
  let file_list: FileItem[] = []
  file_name_list.forEach((file_name:string)=>{
    let path_full = path + file_name
    let file = fs.openSync(path_full)
    let stat = fs.statSync(file.fd)
    if(stat.isFile()){
      file_list.push({
        name: file_name,
        isFile: true,
        size: stat.size,
        type: file.name.split('.')[file.name.split('.').length - 1]?.toLowerCase(),
        date: stat.ctime * 1000,
        path: path_full
      })
    }else{
      file_list.push({
        name: file_name,
        isFile: false,
        size: stat.size,
        type: undefined,
        date: stat.ctime * 1000,
        path: path_full + '/'
      })
    }
      fs.closeSync(file.fd)
  })
  workerPort.postMessage(file_list)
  workerPort.close()
}