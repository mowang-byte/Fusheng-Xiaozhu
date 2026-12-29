const {chromium}=require('playwright-core'),http=require('node:http'),fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
(async()=>{
 const root=path.resolve(process.argv[2]||'../Web-v15'),screen=path.resolve(process.argv[4]||'evidence/v15-opening/web');fs.mkdirSync(screen,{recursive:true});
 const requests=[],errors=[];const mime={'.html':'text/html; charset=utf-8','.js':'text/javascript','.bin':'application/octet-stream','.png':'image/png','.txt':'text/plain'};
 const server=http.createServer((req,res)=>{let rel=new URL(req.url,'http://localhost').pathname.replace(/^\/app\/v15\//,'');if(!rel||rel==='index.html')rel='index.html';let f=path.resolve(root,rel);if(!f.startsWith(root+path.sep)||!fs.existsSync(f)||!fs.statSync(f).isFile()){requests.push([rel,404]);res.writeHead(404).end();return}requests.push([rel,200]);res.writeHead(200,{'Content-Type':mime[path.extname(f)]||'application/octet-stream','Content-Length':fs.statSync(f).size});fs.createReadStream(f).pipe(res)});
 await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
 const browser=await chromium.launch({executablePath:path.resolve(process.argv[3]),headless:true,args:['--no-sandbox','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-gpu-sandbox','--autoplay-policy=no-user-gesture-required']});
 try{
 const page=await browser.newPage({viewport:{width:1280,height:720}});page.on('pageerror',e=>errors.push(e.message));page.on('console',msg=>{if(msg.type()==='error')errors.push(msg.text());console.log('BROWSER',msg.type(),msg.text().slice(0,400))});
 await page.goto('http://127.0.0.1:'+server.address().port+'/app/v15/index.html');
 await page.locator('#status').waitFor({state:'detached',timeout:90000});
 await page.waitForTimeout(1600);
 await page.screenshot({path:screen+'/title.png'});
 // Coordinates in Godot's 640x360 logical viewport scaled 2x. Verified against actual screenshots.
 await page.mouse.click(325,306);
 await page.waitForTimeout(700);await page.screenshot({path:screen+'/after-title-click.png'});assert.notDeepEqual(fs.readFileSync(screen+'/title.png'),fs.readFileSync(screen+'/after-title-click.png'));
 await page.mouse.click(410,588);
 await page.waitForTimeout(1200);await page.screenshot({path:screen+'/opening.png'});assert.notDeepEqual(fs.readFileSync(screen+'/after-title-click.png'),fs.readFileSync(screen+'/opening.png'));
 await page.keyboard.down('KeyD');await page.waitForTimeout(920);await page.keyboard.up('KeyD');
 await page.keyboard.press('KeyF');await page.waitForTimeout(450);await page.screenshot({path:screen+'/well.png'});assert.notDeepEqual(fs.readFileSync(screen+'/opening.png'),fs.readFileSync(screen+'/well.png'));
 assert.ok(requests.filter(x=>x[0].startsWith('chunks/')).length>=9);
 assert.equal(requests.filter(x=>x[1]===404).length,0,JSON.stringify(requests));
 assert.deepEqual(errors,[]);
 console.log('Web requests verified:',JSON.stringify(requests));
 }finally{await browser.close();server.close()}
})().catch(e=>{console.error(e);process.exit(1)})
