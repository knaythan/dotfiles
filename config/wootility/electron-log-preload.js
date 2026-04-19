
      try {
        (function t({contextBridge:n,ipcRenderer:a}){if(!a)return;a.on("__ELECTRON_LOG_IPC__",(u,s)=>{window.postMessage({cmd:"message",...s})}),a.invoke("__ELECTRON_LOG__",{cmd:"getOptions"}).catch(u=>console.error(new Error(`electron-log isn't initialized in the main process. Please call log.initialize() before. ${u.message}`)));const r={sendToMain(u){try{a.send("__ELECTRON_LOG__",u)}catch(s){console.error("electronLog.sendToMain ",s,"data:",u),a.send("__ELECTRON_LOG__",{cmd:"errorHandler",error:{message:s==null?void 0:s.message,stack:s==null?void 0:s.stack},errorName:"sendToMain"})}},log(...u){r.sendToMain({data:u,level:"info"})}};for(const u of["error","warn","info","verbose","debug","silly"])r[u]=(...s)=>r.sendToMain({data:s,level:u});if(n&&process.contextIsolated)try{n.exposeInMainWorld("__electronLog",r)}catch{}typeof window=="object"?window.__electronLog=r:__electronLog=r})(require('electron'));
      } catch(e) {
        console.error(e);
      }
    