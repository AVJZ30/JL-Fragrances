import { imageUrl,type CatalogCategory } from '../lib/supabase'
export const families = ['Floral','Amaderado','Cítrico','Oriental','Fresco'] as const;
export type Family = typeof families[number];
export type Gender = 'Mujer'|'Hombre'|'Unisex';
export type Line = 'generic'|'inspired';
export type Variant = { id:string; volume:string; priceCents:number; offerCents:number|null };
export type Product = {id:string; name:string; brand?:string; category:Gender|null; categoryId?:string|null; categoryName?:string; line?:Line|null; family?:Family; description?:string; top?:string; heart?:string; base?:string; image:string; fallback?:string; variants:Variant[]; rating?:number; badge?:string; demo?:boolean};
export const familyDescriptions:Record<Family,string> = {Floral:'Pétalos, delicadeza y romanticismo.',Amaderado:'Cedro, maderas y calidez.',Cítrico:'Notas chispeantes y luminosas.',Oriental:'Especias, ámbar y profundidad.',Fresco:'Acordes limpios y transparentes.'};
const photo = 'https://images.unsplash.com/photo-1718466044521-d38654f3ba0a?auto=format&fit=crop&w=750&q=80';
const mock: [string,Gender,Family,Line,string,string,string,number,string?][] = [
 ['Rosa de Alba','Mujer','Floral','generic','Bergamota','Rosa y peonía','Almizcle',1150,'Nuevo'],
 ['Ámbar Nocturno','Unisex','Oriental','inspired','Cardamomo','Ámbar y vainilla','Sándalo',2800,'Más vendido'],
 ['Bosque Verde','Hombre','Amaderado','generic','Pimienta verde','Cedro','Vetiver',1250],
 ['Pétalo de Seda','Mujer','Floral','generic','Pera','Jazmín','Almizcle blanco',1200],
 ['Costa Azul','Unisex','Fresco','generic','Limón','Notas marinas','Madera clara',1250,'Nuevo'],
 ['Cuero de Medianoche','Hombre','Amaderado','inspired','Pimienta negra','Cuero','Pachulí',3200],
 ['Luz de Vainilla','Unisex','Oriental','generic','Mandarina','Vainilla','Haba tonka',1400],
 ['Ciruela Obscura','Mujer','Oriental','inspired','Ciruela','Flor de azahar','Benjuí',2900,'Edición limitada'],
 ['Sol de Neroli','Unisex','Cítrico','generic','Naranja','Neroli','Cedro',1050],
 ['Brisa de Menta','Hombre','Fresco','generic','Menta','Lavanda','Almizcle',1150],
 ['Oro de Especias','Unisex','Oriental','inspired','Azafrán','Canela','Ámbar',3100],
 ['Cedro Claro','Hombre','Amaderado','generic','Bergamota','Cedro','Sándalo',1350]
];
export const products:Product[] = mock.map(([name,category,family,line,top,heart,base,priceCents,badge],i)=>({id:'demo-'+i,name,category,family,line,top,heart,base,description:top+' abre paso a '+heart.toLowerCase()+' y una estela de '+base.toLowerCase()+'.',image:'/assets/demo/perfume-'+(i+1)+'.webp',fallback:photo,variants:(line==='generic'?['35 ml','50 ml','100 ml']:['100 ml']).map((volume,v)=>({id:'demo-'+i+'-'+v,volume,priceCents:priceCents+(line==='generic'?v*450:0),offerCents:null})),rating:4.6+(i%4)/10,badge,demo:true}));
type ApiProduct={id:string;name:string;brand?:string;category:Gender|null;categoryId?:string|null;categoryName?:string;line?:Line|null;family?:Family;description?:string;top?:string;heart?:string;base?:string;category_id?:string|null;imageId:string;volume:string;priceCents:number;offerCents:number|null};
export function groupProducts(raw:ApiProduct[],categories:CatalogCategory[]=[]):Product[]{
 const groups=new Map<string,Product>();
 for(const p of raw){const key=[p.name,p.brand,p.category_id,p.line,p.category].map(v=>(v||'').trim().toLowerCase()).join('|');const variant={id:p.id,volume:p.volume||'Única',priceCents:p.priceCents,offerCents:p.offerCents??null};const existing=groups.get(key);
 if(existing){if(!existing.variants.some(v=>v.volume===variant.volume))existing.variants.push(variant);else {const unique={...existing,id:p.id,variants:[variant],image:imageUrl(p.imageId)};groups.set(key+'|'+p.id,unique);}continue;}
 groups.set(key,{id:p.id,name:p.name,brand:p.brand,category:p.category,categoryId:p.category_id,categoryName:categories.find(c=>c.id===p.category_id)?.name,line:p.line,family:p.family,description:p.description,top:p.top,heart:p.heart,base:p.base,image:imageUrl(p.imageId),variants:[variant]});}
 return [...groups.values()].map(p=>({...p,variants:p.variants.sort((a,b)=>(parseInt(a.volume)||0)-(parseInt(b.volume)||0))}));
}
export const price=(v:Variant)=>v.offerCents??v.priceCents;
export const money=(n:number)=>new Intl.NumberFormat('en-US',{style:'currency',currency:'USD'}).format(n/100);
export const lineLabel=(line?:Line|null)=>line==='generic'?'Genérico':line==='inspired'?'Inspiración 1:1':'';
