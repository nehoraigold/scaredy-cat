class DCLogic{constructor(){this.props={};this.state=JSON.parse(decodeURIComponent(location.hash.slice(1)||'%7B%7D'))}setState(){}}
addEventListener('DOMContentLoaded',()=>{
 const x=document.querySelector('x-dc'),h=x.querySelector('helmet');[...h.children].forEach(e=>document.head.append(e));h.remove();
 const C=new Function('DCLogic',document.querySelector('[data-dc-script]').textContent+';return Component')(DCLogic);
 const get=(p,v)=>p==='true'?true:p==='false'?false:p.split('.').reduce((o,k)=>o?.[k],v);
 const sub=(s,v)=>s.replace(/\{\{\s*([^}]+?)\s*\}\}/g,(_,p)=>{const r=get(p,v);return typeof r==='function'?'':r??''});
 const key=a=>a.value.replace(/[{}\s]/g,'');
 const walk=(n,v)=>{
  if(n.nodeType===3)return document.createTextNode(sub(n.data,v));
  if(n.nodeType!==1)return n.cloneNode();
  const kids=(vv)=>[...n.childNodes].map(c=>walk(c,vv));const f=document.createDocumentFragment();
  if(n.localName==='sc-if'){if(get(key(n.attributes.value),v))f.append(...kids(v));return f}
  if(n.localName==='sc-for'){for(const i of get(key(n.attributes.list),v))f.append(...kids({...v,[n.getAttribute('as')]:i}));return f}
  const e=n.cloneNode(false);for(const a of[...e.attributes])/^(on|autofocus)/.test(a.name)?e.removeAttribute(a.name):e.setAttribute(a.name,sub(a.value,v));
  e.append(...kids(v));return e};
 const out=[...x.childNodes].map(c=>walk(c,new C().renderVals()));x.replaceChildren(...out);
 x.style.display='block';const r=x.querySelector('div');r.style.margin='0 auto';document.body.style.overflow='hidden'});
