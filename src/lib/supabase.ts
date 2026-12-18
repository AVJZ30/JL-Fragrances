import { createClient } from '@supabase/supabase-js'
import { SUPABASE_URL,SUPABASE_PUBLISHABLE_KEY,PRODUCT_TABLE,ADMIN_TABLE,IMAGE_BUCKET } from '../../shared/supabase.mjs'
export {PRODUCT_TABLE,ADMIN_TABLE,IMAGE_BUCKET}
export const supabase=createClient(SUPABASE_URL,SUPABASE_PUBLISHABLE_KEY);
export const imageUrl=(path:string)=>supabase.storage.from(IMAGE_BUCKET).getPublicUrl(path).data.publicUrl;
export async function fetchCatalog(){const {data,error}=await supabase.from(PRODUCT_TABLE).select('id,name,brand,category,line,family,description,top,heart,base,volume,priceCents,offerCents,imageId,createdAt').order('createdAt',{ascending:false});if(error)throw error;return data||[]}
