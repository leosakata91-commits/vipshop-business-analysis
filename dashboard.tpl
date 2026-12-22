<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>唯品会经营分析 · 2024 Q1 — 2026 Q3</title>
<style>
:root{--ink:#162839;--sub:#506578;--paper:#fff;--rule:#d8e0e8;--up:#006c5a;--down:#aa3527;--accent:#a81c55}
*{box-sizing:border-box}body{margin:0;background:#f3f5f8;color:var(--ink);font:15px/1.55 system-ui,"Microsoft YaHei",sans-serif;font-variant-numeric:tabular-nums}
main{max-width:1240px;margin:auto;padding:26px 32px 40px}header,nav,.row,.legend,.buttons{display:flex;align-items:center;gap:12px;flex-wrap:wrap}
header,nav,.row{justify-content:space-between}header{padding-bottom:15px;border-bottom:1px solid #c6d0da}
header b{font-size:17px}header span{font-weight:700;color:var(--accent);letter-spacing:1px}
h1{font-size:clamp(24px,2.6vw,33px);margin:0;line-height:1.32;letter-spacing:-.5px}
nav{margin:23px 0 18px}.hint,small,footer{font-size:13px;color:var(--sub)}.buttons{gap:4px}
button,select{font:inherit;color:inherit;border:1px solid var(--rule);background:white;border-radius:6px;padding:7px 13px;cursor:pointer}
button[aria-pressed="true"]{background:#193446;color:#fff;border-color:#193446}button:hover,select:hover{outline:1px solid #6388a5}
.kpis,.panels{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:14px;margin-bottom:14px}
.panels{grid-template-columns:1.35fr 1fr}
article,section{border:1px solid var(--rule);background:white;border-radius:12px;min-width:0;padding:18px 21px}
article b{display:block;font-size:clamp(24px,2.5vw,34px);font-weight:650;line-height:1.4;letter-spacing:-.7px}
article em{font-style:normal;font-size:13px;margin-left:5px;color:var(--sub)}
.up{color:var(--up)}.down{color:var(--down)}
h2{margin:0;font-size:18px}h3{margin:10px 0 4px;font-size:15px}p{margin:8px 0 0}
.legend{margin:10px 0 6px;gap:16px;font-size:13px}.legend b:before{display:inline-block;content:"";width:9px;height:9px;border-radius:2px;background:currentColor;margin-right:6px}
#chart svg{display:block;width:100%;height:auto}.bar{display:grid;grid-template-columns:100px 1fr 65px;align-items:center;gap:6px;margin:14px 0;font-size:14px}
.bar strong{text-align:right}.track{position:relative;height:15px;background:#f2f5f7;border-radius:3px}.track:after{content:"";position:absolute;left:50%;top:-4px;bottom:-4px;border-left:1px solid #9badbd}.track i{position:absolute;top:0;height:100%;border-radius:2px}
#bars{margin-top:22px}.total{border-top:1px solid var(--rule);padding-top:13px;font-weight:700}
#caption,#focus{font-size:14px;color:#344f60;line-height:1.7}.note{border-left:4px solid var(--accent);background:#fff;padding:15px 20px;margin:0 0 14px;border-radius:4px 9px 9px 4px}
.scroll{overflow-x:auto;margin-top:12px}table{width:100%;border-collapse:collapse;white-space:nowrap;font-size:14px}
td,th{text-align:right;padding:9px 10px;border-bottom:1px solid #e2e7ed}td:first-child,th:first-child{text-align:left}th{font-weight:550;color:var(--sub);background:#f4f7fa}tr.active{background:#fff0f6;font-weight:650}
details{margin:15px 0}summary{cursor:pointer;font-weight:600}a{color:#125677}footer a{display:inline-block;margin-right:14px}
@media(max-width:900px){main{padding:20px 14px}.kpis{grid-template-columns:repeat(2,minmax(0,1fr))}.panels{grid-template-columns:1fr}article,section{padding:14px}.kpis,.panels{gap:9px}}
@media(max-width:490px){button,select{padding:6px 9px;font-size:14px}article{padding:11px}article em{font-size:12px}article small{display:block;font-size:12px}.row{gap:6px}.bar{grid-template-columns:90px 1fr 58px}header{gap:4px}.legend{font-size:12px}}
@media print{body{background:white}section,article,.note{break-inside:avoid}main{padding:0}button[aria-pressed=false]{display:none}}
</style>
</head>
<body><main>
<header><b><span>VIPS</span>　唯品会经营分析</b><small>2024 Q1 — 2026 Q3　 /　基于官方公告的独立研究</small></header>
<nav><h1 id="title"></h1><div class="buttons" aria-label="2026 年分析期间">
<button data-p="9M">前三季度</button><button data-p="Q1">一季度</button><button data-p="Q2">二季度</button><button data-p="Q3">三季度</button></div></nav>
<div id="kpis" class="kpis" aria-live="polite"></div>
<div class="panels">
<section><div class="row"><h2>同季度对比</h2><select id="metric" aria-label="季度趋势指标"></select></div>
<div class="legend"><b style="color:#64788a">2024</b><b style="color:#2163a0">2025</b><b style="color:#a81c55">2026</b><small id="unit"></small></div>
<div id="chart"></div><p id="caption"></p></section>
<section><div class="row"><h2>经营利润同比变动拆解</h2><small>单位为亿元</small></div>
<div id="bars"></div><p class="hint">费用减少记为正贡献，费用增加记为负贡献。各项独立四舍五入。</p></section>
</div>
<div class="note"><b id="story"></b><p id="focus"></p></div>
<section style="margin-bottom:14px"><h2>剔除股权激励费用后，经营利润如何变化？</h2>
<p id="adjust"></p><p class="hint">按公司调节表，将股权激励费用加回经营利润，得到非 GAAP 经营利润。该指标仅作补充，股权激励仍有经济成本。</p></section>
<section><div class="row"><h2>2026 年分季明细</h2><small>金额为亿元，订单为万单，活跃客户为万人</small></div>
<div class="scroll"><table><thead><tr><th>期间</th><th>订单</th><th>同比增减</th><th>活跃客户</th><th>GMV</th><th>净营收</th><th>毛利率</th><th>经营利润</th><th>归母净利润</th></tr></thead><tbody id="rows"></tbody></table></div>
<p class="hint">前三季度按单季数据加总。活跃客户可能跨季重复，累计人数留空。2026 年第四季度不在数据范围内。</p>
</section>
<footer><details><summary>统计范围与可比性</summary><p>订单仅含线上渠道并扣除退货。GMV 含线上、线下及退货交易。活跃客户仅覆盖自有 App、网站及微信小程序。以上三项范围不同，不能直接相除来估算客单价或人均购买次数。</p><p>财务指标按合并利润表人民币千元栏计算，经营利润采用 Income from operations。经营数据为公开摘要的舍入值，同比为自行复算。图中阴影对应选中期间，不同指标纵轴独立。所有结论均为描述性分析。</p></details>
<div id="sources">官方原文　</div></footer>
</main>
<script>
const data=__DATA__;
const el=id=>document.getElementById(id);
const periods=Object.fromEntries(data.kpi.map(x=>[x.period,x]));
const yoy=Object.fromEntries(data.yoy.map(x=>[x.period,x]));
const fields={orders_k:['订单量',10,'万单','orders_yoy'],customers_k:['活跃客户',10,'万人','customers_yoy'],gmv_m:['GMV',100,'亿元','gmv_yoy'],revenue:['净营收',1e5,'亿元','revenue_yoy'],gross:['毛利润',1e5,'亿元','gross_yoy'],operating:['经营利润',1e5,'亿元','operating_yoy'],attributable:['归母净利润',1e5,'亿元','attributable_yoy']};
const num=(n,d=2)=>n.toLocaleString('zh-CN',{minimumFractionDigits:d,maximumFractionDigits:d});
const sign=n=>n>0?'+':'';
const percent=n=>sign(n)+num(n*100)+'%';
const tone=n=>n>=0?'up':'down';
const stories={
 '9M':['三季度占前三季度订单净减量的 73.74%','一季度多 540 万单，二、三季度分别少 1,060 万和 1,460 万单。只看下降的两个季度，三季度占减少量的 57.94%。'],
 Q1:['GMV 与净营收增幅相差约 7.46 个百分点','当季 GMV 同比增长 8.63%，净营收增长 1.16%。两者覆盖范围和收入确认方式不同，需要分渠道交易、退货及收入确认数据才能解释差距。'],
 Q2:['一次性投资收益拉高了归母净利润','公司披露商业 REIT 上市带来一次性投资收益 57.9 亿元。经营利润同比下降 10.50%，归母净利润的增幅不能直接用于评价主营经营表现。'],
 Q3:['订单降幅扩大，经营利润仍同比增加约 0.47 亿元','毛利润减少约 2.30 亿元，经营费用净节约约 1.01 亿元，其他经营收益增加约 1.76 亿元。三项合计抵消了毛利下降。']
};
let selected='9M';
for(const [key,meta] of Object.entries(fields)) el('metric').add(new Option(meta[0],key));
function chart(){
 const key=el('metric').value,[label,scale,unit,rate]=fields[key];
 el('unit').textContent='单位为'+unit;
 const colors=['#8496a6','#3473a8','#b2205a'];
 const values=data.kpi.filter(x=>x.period.includes('Q')).map(x=>x[key]/scale);
 const step={orders_k:6000,customers_k:1200,gmv_m:180,revenue:90,gross:20,operating:8,attributable:12}[key];
 let svg='<svg viewBox="0 0 620 260" role="img" aria-label="'+label+'季度对比">';
 const center=q=>118+(q-1)*139;
 for(let q=1;q<=4;q++)if(selected==='Q'+q||(selected==='9M'&&q<4))
    svg+='<rect fill="#f7f3f6" x="'+(center(q)-65)+'" y="12" width="130" height="216" rx="5"/>';
 for(let i=0;i<=4;i++){
    const y=222-i*48;
    svg+='<path stroke="#d7e0e6" d="M58 '+y+'H606"/><text fill="#557080" x="50" y="'+(y+5)+'" font-size="14" text-anchor="end">'+num(i*step,0)+'</text>';
 }
 for(let q=1;q<=4;q++){
    svg+='<text x="'+center(q)+'" y="249" text-anchor="middle" font-size="15" fill="#344f60">Q'+q+'</text>';
    for(let j=0;j<3;j++){
      const id=(2024+j)+'Q'+q,x=center(q)+(j-1)*35,r=periods[id];
      if(!r){svg+='<text x="'+x+'" y="212" text-anchor="middle" fill="#718898">—</text>';continue}
      const v=r[key]/scale,h=v/step*48;
      svg+='<rect x="'+(x-14)+'" y="'+(222-h)+'" width="28" height="'+h+'" rx="3" fill="'+colors[j]+'"><title>'+id+' · '+num(v)+unit+'</title></rect>';
      if(j===2)svg+='<text x="'+(x+6)+'" y="'+(215-h)+'" font-weight="bold" text-anchor="middle" font-size="14" fill="#91204b">'+num(v,v>=1000?0:1)+'</text>';
    }
 }
 el('chart').innerHTML=svg+'</svg>';
 el('caption').innerHTML='2026 年'+label+'同比　'+['Q1','Q2','Q3'].map(q=>'<span style="white-space:nowrap">'+q+' '+percent(yoy['2026'+q][rate])+'</span>').join('　');
}
function render(){
 const id='2026'+selected,r=periods[id],y=yoy[id];
 document.querySelectorAll('button').forEach(b=>{
   b.setAttribute('aria-pressed',b.dataset.p===selected);
   if(b.dataset.p===selected)el('title').textContent='2026 年'+b.textContent+'经营概览';
 });
 el('kpis').innerHTML=['orders_k','revenue','operating','attributable'].map(k=>{
    const [label,scale,unit,rate]=fields[k];
    return '<article>'+label+'<b>'+num(r[k]/scale,k==='orders_k'?0:2)+'<em>'+unit+'</em></b><small>同比 <strong class="'+tone(y[rate])+'">'+percent(y[rate])+'</strong></small></article>';
 }).join('');
 const parts=[['毛利变化',y.gross_delta],['履约费用',y.fulfillment_effect],['营销费用',y.marketing_effect],['技术与内容',y.technology_effect],['一般及行政',y.admin_effect],['其他经营收益',y.other_operating_delta],['经营利润变化',y.operating_delta]];
 const max=Math.max(...parts.map(x=>Math.abs(x[1])));
 el('bars').innerHTML=parts.map(([label,v],i)=>{
    const w=48*Math.abs(v)/max;
    return '<div class="bar '+(i===6?'total':'')+'"><span>'+label+'</span><div class="track"><i style="left:'+(v<0?50-w:50)+'%;width:'+w+'%;background:'+(v>=0?'#00836d':'#cf6146')+'"></i></div><strong class="'+tone(v)+'">'+sign(v)+num(v/1e5)+'</strong></div>';
 }).join('');
 el('story').textContent=stories[selected][0];el('focus').textContent=stories[selected][1];
 const adj=data.reconciliation.find(v=>v.period===id),prior=data.reconciliation.find(v=>v.period===y.prior);
 el('adjust').textContent='本期经营利润同比 '+percent(y.operating_yoy)+'。股权激励费用由上年同期的 '+num(prior.sbc/1e5)+' 亿元变为 '+num(adj.sbc/1e5)+' 亿元。调整后经营利润为 '+num(adj.adjusted/1e5)+' 亿元，同比 '+percent(adj.adjusted_yoy)+'。';
 el('rows').innerHTML=['Q1','Q2','Q3','9M'].map(q=>{
   const a=periods['2026'+q],d=yoy[a.period].orders_delta_k/10;
   const cells=[q==='9M'?'前三季度':q,num(a.orders_k/10,0),sign(d)+num(d,0),a.customers_k===null?'—':num(a.customers_k/10,0),num(a.gmv_m/100,1),num(a.revenue/1e5),num(a.gross_margin*100)+'%',num(a.operating/1e5),num(a.attributable/1e5)];
   return '<tr class="'+(selected===q?'active':'')+'">'+cells.map(v=>'<td>'+v+'</td>').join('')+'</tr>';
 }).join('');
 chart();
}
for(const source of data.sources){
 const a=document.createElement('a');a.href=source.url;a.target='_blank';a.rel='noopener noreferrer';a.textContent=source.source;el('sources').append(a);
}
document.querySelectorAll('button').forEach(b=>b.onclick=()=>{selected=b.dataset.p;render()});
el('metric').onchange=chart;
render();
</script></body></html>
