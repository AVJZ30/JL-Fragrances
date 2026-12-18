import type { ButtonHTMLAttributes, HTMLAttributes, ReactNode } from 'react'
import * as DialogPrimitive from '@radix-ui/react-dialog'
import { X } from 'lucide-react'
import { motion, useReducedMotion } from 'framer-motion'
export function Button({className='',variant='solid',...props}:ButtonHTMLAttributes<HTMLButtonElement>&{variant?:'solid'|'outline'|'ghost'}){return <button className={'button button-'+variant+' '+className} {...props}/>}
export function Card({className='',...props}:HTMLAttributes<HTMLDivElement>){return <div className={'surface '+className} {...props}/>}
export function Badge({children,className=''}:{children:ReactNode;className?:string}){return <span className={'badge '+className}>{children}</span>}
export function Reveal({children,className=''}:{children:ReactNode;className?:string}){const reduce=useReducedMotion();return <motion.div className={className} initial={reduce?false:{opacity:0,y:16}} whileInView={{opacity:1,y:0}} viewport={{once:true,amount:.1}} transition={{duration:.45}}>{children}</motion.div>}
export function Dialog({open,onOpenChange,title,children,sheet=false}:{open:boolean;onOpenChange:(v:boolean)=>void;title:string;children:ReactNode;sheet?:boolean}){return <DialogPrimitive.Root open={open} onOpenChange={onOpenChange}><DialogPrimitive.Portal><DialogPrimitive.Overlay className="modal-overlay"/><DialogPrimitive.Content className={sheet?'sheet':'modal'} aria-describedby={undefined}><div className="modal-head"><DialogPrimitive.Title>{title}</DialogPrimitive.Title><DialogPrimitive.Close asChild><button className="icon-button" aria-label="Cerrar"><X size={22}/></button></DialogPrimitive.Close></div>{children}</DialogPrimitive.Content></DialogPrimitive.Portal></DialogPrimitive.Root>}
