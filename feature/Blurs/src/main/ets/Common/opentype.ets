import opentype from './opentype'

const Opentype = opentype as _opentype
export default Opentype

interface _opentype{
  parse:(buffer:ArrayBufferLike)=>Font_O
}

export interface Font_O{
  getPath:(str:string,x:number,y:number,fontSize:number)=>Path_O
}
export interface Path_O{
  toPathData:()=>string
}
