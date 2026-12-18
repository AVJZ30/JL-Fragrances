import { getStore } from '@netlify/blobs';
import sharp from 'sharp';
import { makeHandler } from '../lib/shop.mjs';
export default async (request,context)=>{
  const data=getStore({name:'jl-catalog',consistency:'strong'});
  const media=getStore({name:'jl-images',consistency:'strong'});
  const limiter=getStore({name:'jl-login',consistency:'strong'});
  const convert=bytes=>sharp(bytes,{limitInputPixels:40000000,failOn:'error'}).rotate().resize({width:1400,height:1400,fit:'inside',withoutEnlargement:true}).webp({quality:82}).toBuffer();
  return makeHandler({data,media,limiter,convert,password:process.env.ADMIN_PASSWORD})(request,context);
};
