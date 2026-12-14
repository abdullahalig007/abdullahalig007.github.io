/* Shared navigation and persistent theme preference. */
(function(){
 const root=document.documentElement;
 const header=document.getElementById('site-header');
 const nav=document.getElementById('site-nav');
 const menu=document.getElementById('site-menu-toggle');
 const theme=document.getElementById('site-theme-toggle');
 if(!header||!nav||!menu||!theme)return;
 let dark=false;
 try{dark=localStorage.getItem('theme')==='dark'}catch(e){}
 function applyTheme(){root.classList.toggle('dark',dark);theme.textContent=dark?'Light mode':'Dark mode';theme.setAttribute('aria-pressed',String(dark))}
 applyTheme();
 theme.addEventListener('click',function(){dark=!dark;applyTheme();try{localStorage.setItem('theme',dark?'dark':'light')}catch(e){}});
 function closeMenu(restoreFocus){nav.classList.remove('is-open');menu.setAttribute('aria-expanded','false');if(restoreFocus)menu.focus()}
 menu.addEventListener('click',function(){const open=nav.classList.toggle('is-open');menu.setAttribute('aria-expanded',String(open));});
 nav.querySelectorAll('a').forEach(a=>a.addEventListener('click',()=>closeMenu(false)));
 document.addEventListener('keydown',e=>{if(e.key==='Escape'&&nav.classList.contains('is-open'))closeMenu(true)});
 document.addEventListener('click',e=>{if(!header.contains(e.target)&&nav.classList.contains('is-open'))closeMenu(false)});
 const mq=matchMedia('(max-width:1100px)');if(mq.addEventListener)mq.addEventListener('change',()=>closeMenu(false));
 function current(){const path=decodeURIComponent(location.pathname).replace(/index\.html$/,'');const hash=location.hash;
 nav.querySelectorAll('a').forEach(a=>{a.removeAttribute('aria-current');const u=new URL(a.href,location.href);if(decodeURIComponent(u.pathname)===path){if(path==='/'){if(u.hash==='#policy'&&hash==='#policy')a.setAttribute('aria-current','location');else if(u.hash==='#home'&&hash!=='#policy')a.setAttribute('aria-current','page')}else a.setAttribute('aria-current','page')}})}
 current();window.addEventListener('hashchange',current);
})();
