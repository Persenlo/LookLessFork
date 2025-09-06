import { socket } from '@kit.NetworkKit'
import map from '@hms.core.map.map'
import { JSON, util } from '@kit.ArkTS'
import json from '@ohos.util.json'


type  OperCatchBack = (data:string)=>string
type  OperCallBack =(data:string)=>void

const defaultCatchBack = ()=>{ return "undefined" }
const defaultCallBack = ()=>{}


export class SweetMusicSever{
  private static instance?:SweetMusicSever

  sever:socket.TCPSocketServer
  clients:Map<string,AppClint> = new Map()
  private TextDecoder:util.TextDecoder

  public onPlay:OperCatchBack = defaultCatchBack
  public onPause:OperCatchBack = defaultCatchBack
  public onPlay_pause:OperCatchBack = defaultCatchBack
  public onLink:OperCatchBack = defaultCatchBack

  public getPlayList:OperCatchBack = defaultCatchBack
  public getCover:OperCatchBack = defaultCatchBack
  public getLyric:OperCatchBack = defaultCatchBack
  public getState:OperCatchBack = defaultCatchBack
  public getSongName:OperCatchBack = defaultCatchBack

  private constructor() {
    this.TextDecoder = new util.TextDecoder()
    this.sever = socket.constructTCPSocketServerInstance()
    this.sever.listen({address:"localhost",port:10101},(err)=>{
      if (err) {
        console.error(`创建Sever失败！！${JSON.stringify(err)}`)
        throw Error(JSON.stringify(err))
      }
    })
    this.sever.on("connect",(connection)=>{
      let sendOK = false
      let isInitApp = false
      connection.on("message",(info)=>{
        console.log(`sever onMessage:${this.decode(info.message)}`)
        if (!sendOK) {
          console.error(`${connection.clientId}在未准备成功的情况下发送了信息：${this.TextDecoder.decodeToString(new Uint8Array(info.message))}`)
          connection.send({data:"溏心未准备成功，请稍后"})
          return
        }
        if (!isInitApp) {
          isInitApp = this.initApp(info,connection)
          return
        }
        try {
          const oper = JSON.parse(this.decode(info.message)) as OperInfo
          switch (oper.Operation){
            case "command" :
              this.command(oper,connection)
              return
            case "get" :
              this.get(oper,connection)
              return
            default :
              connection.send({data:`不存在的操作:${oper.Operation}`})
              return
          }
        }catch (err) {
          connection.send({data:`参数解析失败：${JSON.stringify(err)}`})
        }
      })
      /* 准备工作完成后发送OK
       * 在发送OK前应完成对接受信息的准备，即应准备好on("message)
       */
      connection.send({data:"OK"},()=>{
        sendOK = true
      })
    })

  }

  static init(operations:Operations){
    SweetMusicSever.instance = new SweetMusicSever()
    const i = SweetMusicSever.instance
    i.onPlay = operations.onPlay??defaultCatchBack
    i.onPause = operations.onPause??defaultCatchBack
    i.onPlay_pause = operations.onPlay_pause??defaultCatchBack
    i.onLink = operations.onLink??defaultCatchBack

    i.getPlayList = operations.getPlayList??defaultCatchBack
    i.getCover = operations.getCover??defaultCatchBack
    i.getLyric = operations.getLyric??defaultCatchBack
    i.getState = operations.getState??defaultCatchBack
    i.getSongName = operations.getSongName??defaultCatchBack

    return SweetMusicSever.instance
  }

  static get(){
    return SweetMusicSever.instance??undefined
  }

  private initApp(info:socket.SocketMessageInfo,connection:socket.TCPSocketConnection){
    const Info = JSON.parse(this.decode(info.message)) as OperInfo
    if (Info.Param != command.init) {
      connection.send({data:"应用未初始化，请发送init指令并携带您的应用名和包名进行初始化"})
      return false
    }
    const appInfo = JSON.parse(Info.Extra) as object
    try {
      const appClintInfo:AppClint = {
        id:connection.clientId,
        name:appInfo["name"],
        icon:appInfo["icon"],
        package:appInfo["package"],
        extra:appInfo["extra"]??"",
        connection:connection
      }
      this.clients.set(appClintInfo.name,appClintInfo)
      return true
    }catch (err) {
      connection.send({data:`参数解析失败：${JSON.stringify(err)}`})
      return false
    }
  }

  private decode(buffer:ArrayBuffer){
    return this.TextDecoder.decodeToString(new Uint8Array(buffer))
  }


  private command(oper:OperInfo,connection:socket.TCPSocketConnection){
    switch (oper.Param){
      case command.play :
        connection.send({data:this.toData(oper.ID,this.onPlay(oper.Extra))})
        return
      case command.pause :
        connection.send({data:this.toData(oper.ID,this.onPause(oper.Extra))})
        return
      case command.play_pause :
        connection.send({data:this.toData(oper.ID,this.onPlay_pause(oper.Extra))})
        return
      case command.link :
        connection.send({data:this.toData(oper.ID,this.onLink(oper.Extra))})
        return
      default :
        connection.send({data: this.toErr(oper.ID,`未知的指令：${oper.Param}`)})
        return
    }
  }

  private get(oper:OperInfo,connection:socket.TCPSocketConnection){
    switch (oper.Param){
      case get.playList :
        connection.send({data:this.toData(oper.ID,this.getPlayList(oper.Extra))})
        return
      case get.cover :
        connection.send({data:this.toData(oper.ID,this.getCover(oper.Extra))})
        return
      case get.lyric :
        connection.send({data:this.toData(oper.ID,this.getLyric(oper.Extra))})
        return
      case get.state :
        connection.send({data:this.toData(oper.ID,this.getState(oper.Extra))})
        return
      case get.name :
        connection.send({data:this.toData(oper.ID,this.getSongName(oper.Extra))})
        return
      default :
        connection.send({data:this.toErr(oper.ID,`未知的获取：${oper.Param}`)})
        return
    }
  }


  private toData(id:number,data:string){
    return `{ "id": ${id}, "data": "${data}" }`
  }

  private toErr(id:number,info:string){
    return `{ "id": ${id}, "err": "${info}" }`
  }

}

export class SweetMusicClint{
  private static instance?:SweetMusicClint

  socket:socket.TCPSocket
  callBacks:Map<number,OperCallBack> = new Map()
  private TextDecoder:util.TextDecoder

  linked:boolean = false

  private constructor() {
    this.TextDecoder = new util.TextDecoder()
    this.socket = socket.constructTCPSocketInstance()
    this.socket.bind({address:"localhost",port:10101},(err)=>{
      if (err) {
        console.error(`bind失败！！${JSON.stringify(err)}`)
        throw Error(JSON.stringify(err))
      }
      this.socket.connect({address:{address:"localhost",port:10101}},()=>{
        this.socket.on("message",(info)=>{
          console.log(`clint onMessage:${this.decode(info.message)}`)
          if (this.decode(info.message) == "OK") {
            this.linked = true
            const appInfo:AppInfo = {
              name:"应用a",
              icon:"base64 xxxx",
              package:"app.example.com",
            }
            this.operate("command",command.init,()=>{},JSON.stringify(appInfo))
            return
          }
          const dataInfo = JSON.parse(this.decode(info.message)) as object
          if (dataInfo["id"] == undefined) {
            return
          }
          const back = this.callBacks.get(dataInfo["id"])??defaultCallBack
          back(dataInfo[ dataInfo["err"] != undefined? "err" : "data"]??"")
          this.callBacks.delete(dataInfo["id"])
        })
      })
    })
  }

  static init(operations:Operations){
    SweetMusicClint.instance = new SweetMusicClint()
    // const i = SweetMusicClint.instance
    // i.onPlay = operations.onPlay
    // i.onPause = operations.onPause
    // i.onPlay_pause = operations.onPlay_pause
    // i.onLink = operations.onLink
    //
    // i.getPlayList = operations.getPlayList
    // i.getCover = operations.getCover
    // i.getLyric = operations.getLyric
    // i.getState = operations.getState
    // i.getSongName = operations.getSongName

    return SweetMusicClint.instance
  }

  static get(){
    return SweetMusicClint.instance??undefined
  }

  private decode(buffer:ArrayBuffer){
    return this.TextDecoder.decodeToString(new Uint8Array(buffer))
  }


  public operate(oper:"command"|"get",param:command|get,callBack?:OperCallBack,extra?:string):boolean{
    if (!this.linked) { return false }
    const data:OperInfo = {
      Operation:oper,
      Param:param,
      Extra:extra??'',
      ID:Date.now()
    }
    this.callBacks.set(data.ID,callBack??defaultCallBack)
    this.socket.send({data:JSON.stringify(data)})
    return true
  }


}


export enum command{
  init = "init",
  play = "play",
  pause = "pause",
  play_pause = "play_pause",
  link = "link"
}

export enum get{
  playList = "playList",
  cover = "cover",
  lyric = "lyric",
  state = "state",
  name = "name"
}


interface Operations{
  onPlay?:OperCatchBack
  onPause?:OperCatchBack
  onPlay_pause?:OperCatchBack
  onLink?:OperCatchBack

  getPlayList?:OperCatchBack
  getCover?:OperCatchBack
  getLyric?:OperCatchBack
  getState?:OperCatchBack
  getSongName?:OperCatchBack
}

interface AppClint{
  id:number //clint的唯一ID
  name:string //应用名
  icon:string //应用图标-Base64
  package:string //应用包名
  extra:string //额外信息，可用于进行应用识别（防止假冒）和定制化联动操作
  connection:socket.TCPSocketConnection
}

interface AppInfo{
  name:string //应用名
  icon:string //应用图标-Base64
  package:string //应用包名
  extra?:string //额外信息，可用于进行应用识别（防止假冒）和定制化联动操作
}

interface OperInfo{
  Operation:"command"|"get"
  Param:command |get,
  Extra:string,
  ID:number
}



