import { test } from 'node:test';
import assert from 'node:assert/strict';
import sharp from 'sharp';
import handler,{convertWebp} from '../netlify/functions/product-image.mjs';
test('authenticated endpoint rejects unauthenticated uploads',async()=>{const response=await handler(new Request('https://example.test/api',{method:'POST'}));assert.equal(response.status,401)});
test('converts PNG and JPEG to genuine WebP while resizing',async()=>{
 for(const format of ['png','jpeg']){
 const input=await sharp({create:{width:1600,height:800,channels:3,background:'tan'}}).toFormat(format).toBuffer();
 const output=await convertWebp(input);
 const info=await sharp(output).metadata();
 assert.equal(info.format,'webp');assert.equal(info.width,1400);assert.equal(info.height,700);
 }
 await assert.rejects(convertWebp(Buffer.from('not an image')));
});
