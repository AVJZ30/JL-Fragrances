import { createClient } from '@supabase/supabase-js'
import { SUPABASE_URL,SUPABASE_PUBLISHABLE_KEY,PRODUCT_TABLE,ADMIN_TABLE,IMAGE_BUCKET,CATEGORY_TABLE } from '../../shared/supabase.mjs'
export {PRODUCT_TABLE,ADMIN_TABLE,IMAGE_BUCKET,CATEGORY_TABLE}
export const supabase=createClient(SUPABASE_URL,SUPABASE_PUBLISHABLE_KEY);
export const imageUrl=(path:string)=>supabase.storage.from(IMAGE_BUCKET).getPublicUrl(path).data.publicUrl;
export type CatalogCategory={id:string;name:string};
const columns='id,name,brand,category,line,family,description,top,heart,base,volume,priceCents,offerCents,imageId,createdAt';
export async function fetchCatalog(){const {data,error}=await supabase.from(PRODUCT_TABLE).select('id,name,brand,category,line,family,description,top,heart,base,volume,priceCents,offerCents,imageId,createdAt,category_id').order('createdAt',{ascending:false});if(!error)return data||[];if(error.code==='42703'||error.code==='PGRST204'){const result=await supabase.from(PRODUCT_TABLE).select(columns).order('createdAt',{ascending:false});if(result.error)throw result.error;return (result.data||[]).map(p=>({...p,category_id:null}));}throw error}
export async function fetchCategories(strict=false):Promise<CatalogCategory[]>{const {data,error}=await supabase.from(CATEGORY_TABLE).select('id,name').order('name');if(error){if(!strict&&(error.code==='PGRST205'||error.code==='42P01'))return [];throw error}return data||[]}
