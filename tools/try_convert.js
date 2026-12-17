// 漢字変換だけを試す。 例: node tools/try_convert.js あしたこうえんにいく
const fs=require('fs'),path=require('path'),W=path.join(__dirname,'..','web');
const html=fs.readFileSync(path.join(W,'index.html'),'utf8');
const src=html.slice(html.indexOf('function makeConv('),html.indexOf('\n{\n',html.indexOf('function makeConv(')));
const meta=/makeConv\(a,b,'([^']+)'\)/.exec(html)[1];
const makeConv=new Function(src+';return makeConv')();
const conv=makeConv(fs.readFileSync(path.join(W,'dict.txt'),'utf8'),fs.readFileSync(path.join(W,'conn.txt'),'utf8'),meta);
for(const t of process.argv.slice(2).length?process.argv.slice(2):['あしたこうえんにいく'])console.log(t,'→',conv.convert(t).slice(0,8).map(x=>x.s).join(' / '));
