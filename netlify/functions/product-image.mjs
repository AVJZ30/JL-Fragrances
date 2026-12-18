import { createClient } from '@supabase/supabase-js';
import { randomUUID } from 'node:crypto';
import sharp from 'sharp';
import { SUPABASE_URL,SUPABASE_PUBLISHABLE_KEY,ADMIN_TABLE,IMAGE_BUCKET } from '../../shared/supabase.mjs';
const json=(data,status=200)=>Response.json(data,{status,headers:{'Cache-Control':'no-store'}});
export const convertWebp=bytes=>sharp(bytes,{limitInputPixels:40000000,failOn:'error'}).rotate().resize({width:1400,height:1400,fit:'inside',withoutEnlargement:true}).webp({quality:82}).toBuffer();
export default async request=>{
  if(request.method!=='POST')return json({error:'Método no permitido.'},405);
  const token=request.headers.get('authorization')?.match(/^Bearer (.+)$/i)?.[1];
  if(!token)return json({error:'Inicia sesión.'},401);
  const client=createClient(SUPABASE_URL,SUPABASE_PUBLISHABLE_KEY,{auth:{persistSession:false,autoRefreshToken:false},global:{headers:{Authorization:'Bearer '+token}}});
  try{
    const {data:{user},error}=await client.auth.getUser(token);
    if(error||!user)return json({error:'Sesión no válida.'},401);
    const {data:admin,error:roleError}=await client.from(ADMIN_TABLE).select('user_id').eq('user_id',user.id).maybeSingle();
    if(roleError||!admin)return json({error:'Acceso restringido.'},403);
    const form=await request.formData(),photo=form.get('photo');
    if(!photo||typeof photo.arrayBuffer!=='function'||photo.size<1||photo.size>3*1024*1024)return json({error:'Selecciona una imagen de hasta 3 MB.'},400);
    let bytes;try{bytes=await convertWebp(Buffer.from(await photo.arrayBuffer()))}catch{return json({error:'No pudimos decodificar este formato. Prueba JPG, PNG o WebP.'},400)}
    if(bytes.length>3*1024*1024)return json({error:'La imagen convertida supera el límite.'},400);
    const path='products/'+randomUUID()+'.webp';
    const {error:uploadError}=await client.storage.from(IMAGE_BUCKET).upload(path,bytes,{contentType:'image/webp',cacheControl:'31536000',upsert:false});
    if(uploadError){console.error('Image upload:',uploadError.message);return json({error:'No se pudo guardar la imagen en Supabase.'},502)}
    return json({path});
  }catch(err){console.error('Image processing:',err?.message);return json({error:'No se pudo procesar la imagen.'},500)}
};
