import { ErrorEvent, MessageEvents, ThreadWorkerGlobalScope, worker } from '@kit.ArkTS';
import { archiveLib } from '@mysoft/archive';

const workerPort: ThreadWorkerGlobalScope = worker.workerPort;

/**
 * Defines the event handler to be called when the worker thread receives a message sent by the host thread.
 * The event handler is executed in the worker thread.
 *
 * @param event message data
 */
workerPort.onmessage = (event: MessageEvents) => {
  compress(event.data[0], event.data[1], event.data[2])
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

async function compress(path: string, aimPath: string, format: archiveLib.CompressFormat){
  let code = await archiveLib.compress(path, `${aimPath}.lks`, format)
  if(code.code == 0 ){
    workerPort.postMessage('finish')
  }else{
    workerPort.postMessage('fail')
  }
  workerPort.close()
}