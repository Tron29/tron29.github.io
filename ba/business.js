const nav=document.querySelector('#nav'), menu=document.querySelector('#menu');
function setMenu(open){
  menu.setAttribute('aria-expanded',String(open));
  nav.classList.toggle('open',open);
}
menu.onclick=()=>setMenu(!nav.classList.contains('open'));
document.addEventListener('click',e=>{if(!menu.contains(e.target))setMenu(false)});
document.addEventListener('keydown',e=>{
  if(e.key==='Escape'&&nav.classList.contains('open')){setMenu(false);menu.focus()}
});
// Each contour follows its own cubic path, with closer rows at the horizon.
function landscape(target,mini){
 const id=mini?'small':'big';
 let body='';
 function hill(d,base,color,num,dx,dy,w){
   body+='<g><path fill="'+base+'" d="'+d+' L1000 750H-100Z"/>';
   for(let i=0;i<num;i++){
     let step=i+i*i/num*.72;
     body+='<path d="'+d+'" fill="none" stroke="'+color+'" stroke-width="'+w+'" transform="translate('+Math.round(dx*step*10)/10+' '+Math.round(dy*step*10)/10+')"/>';
   }
   body+='</g>';
 }
 hill('M-100 450C180 335 180 225 373 275S645 110 1000 207','#0c5348','#337e68',33,-1,3,.8);
 hill('M-100 416C169 328 228 385 431 300S719 351 1000 168','#146054','#589b78',42,.6,2.8,.85);
 hill('M-100 337C174 194 354 408 575 371S781 269 1000 345','#0b483c','#59a780',41,-2,4.1,1.1);
 hill('M-100 430C255 568 432 278 685 350S828 441 1000 359','#196b55','#98c997',43,2,4,1.45);
 hill('M-100 546C162 372 271 395 448 467S733 495 1000 275','#0e503f','#98c99a',42,2.1,4.8,1.35);
 hill('M-100 646C261 339 430 728 763 471Q862 389 1000 408','#073d34','#439373',34,4,5,1.25);
 target.innerHTML='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 660" preserveAspectRatio="xMidYMid slice" aria-hidden="true"><defs><linearGradient id="'+id+'sun" x2="0" y2="1"><stop stop-color="#ffdfa0"/><stop offset="1" stop-color="#e5b865"/></linearGradient></defs><circle cx="636" cy="230" r="129" fill="url(#'+id+'sun)"/>'+body+
 '<path d="M143 399C399 355 168 157 546 139" stroke="#fffbd9" stroke-width="1.7" fill="none" stroke-dasharray="6 7"/><g transform="translate(550 139) rotate(83)" fill="#fffce5"><path d="M0-45Q7-44 7-17L79 0V7L7 3 3 47 24 55V60L0 56-24 60V55L-3 47-7 3-79 7V0L-7-17Q-7-44 0-45"/><path d="M-38-16h5V8h-5zm71 0h5V8h-5z"/><path stroke="#fffce5" stroke-width="2.5" d="M-49-16h27m44 0h27M-12 46h24"/></g></svg>';
}
landscape(document.querySelector('.art'),false);
landscape(document.querySelector('.field'),true);

const viewer = document.querySelector('#photo-viewer');
const photos = [...document.querySelectorAll('.orientation-photos a')];
const [previous, next, closeViewer] = viewer.querySelectorAll('button');
const fullPhoto = viewer.querySelector('img');
let currentPhoto = 0;

function showPhoto(index) {
  currentPhoto = (index + photos.length) % photos.length;
  const photo = photos[currentPhoto];
  fullPhoto.src = photo.href;
  fullPhoto.alt = photo.querySelector('img').alt;
  viewer.querySelector('span').textContent = `${currentPhoto + 1} of ${photos.length}`;
}

photos.forEach((photo, index) => {
  photo.setAttribute('aria-haspopup', 'dialog');
  photo.addEventListener('click', event => {
    if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    showPhoto(index);
    viewer.showModal();
  });
});
previous.onclick = () => showPhoto(currentPhoto - 1);
next.onclick = () => showPhoto(currentPhoto + 1);
closeViewer.onclick = () => viewer.close();
viewer.addEventListener('keydown', event => {
  if (event.key === 'ArrowLeft') showPhoto(currentPhoto - 1);
  if (event.key === 'ArrowRight') showPhoto(currentPhoto + 1);
});
viewer.addEventListener('click', event => {
  if (event.target === viewer) viewer.close();
});
