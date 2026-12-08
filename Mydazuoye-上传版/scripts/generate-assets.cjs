const fs = require('fs');
const path = require('path');
const out = path.join(__dirname, '../entry/src/main/resources/base/media');
fs.mkdirSync(out, { recursive: true });
const defs = `<defs>
<linearGradient id="sky" x2="0%" y2="100%"><stop stop-color="#142d35"/><stop offset=".62" stop-color="#41696b"/><stop offset="1" stop-color="#97a6a0"/></linearGradient>
<linearGradient id="sea" x2="0%" y2="100%"><stop stop-color="#355b61"/><stop offset="1" stop-color="#142e37"/></linearGradient>
<linearGradient id="stone" x2="100%" y2="0%"><stop stop-color="#657e7b"/><stop offset=".48" stop-color="#c7c5aa"/><stop offset=".7" stop-color="#a0ada0"/><stop offset="1" stop-color="#3e5d60"/></linearGradient>
<linearGradient id="beam"><stop stop-color="#f8d995" stop-opacity="0"/><stop offset="1" stop-color="#ffe6a8" stop-opacity=".55"/></linearGradient>
<linearGradient id="warm" x2="0%" y2="100%"><stop stop-color="#e5b978"/><stop offset="1" stop-color="#966644"/></linearGradient>
<radialGradient id="glow"><stop stop-color="#ffe7ac" stop-opacity=".55"/><stop offset="1" stop-color="#f0c878" stop-opacity="0"/></radialGradient>
<linearGradient id="shade" x2="0%" y2="100%"><stop stop-color="#0c262c" stop-opacity="0"/><stop offset="1" stop-color="#0b242b" stop-opacity=".9"/></linearGradient>
</defs>`;
const stars = Array.from({length: 29}, (_,i) => `<circle cx="${(i*139+47)%900}" cy="${(i*71+37)%310}" r="${i%4===0?1.6:.8}" fill="#d9dfcb" opacity="${.25+(i%4)*.1}"/>`).join('');
const fog = `<path d="M-50 380Q180 320 350 375T960 350V430Q680 400 450 437T-50 450Z" fill="#b8c7bf" opacity=".12"/><path d="M-50 460Q140 400 430 450T960 430V490Q680 460 450 487T-50 500Z" fill="#d2d7c7" opacity=".13"/>`;
function waves(y=450){return Array.from({length:18},(_,i)=>`<path d="M${(i*83)%750-80} ${y+i*13}q${65+i*3} -${5+i%4} ${140+i*7} 0t${120+i*5} 0" fill="none" stroke="${i%3===0?'#b6c2ae':'#6d9390'}" stroke-width="${i%3+1}" opacity="${.12+i%3*.04}"/>`).join('');}
function house(x,y,w,h,lit=true){return `<g><path d="M${x-9} ${y}l${w/2+9} -${w*.35}L${x+w+9} ${y}Z" fill="#172f36"/><rect x="${x}" y="${y}" width="${w}" height="${h}" fill="#29434a"/><rect x="${x+w*.18}" y="${y+14}" width="${w*.22}" height="${h*.3}" fill="${lit?'#dcb375':'#476269'}" opacity=".8"/><rect x="${x+w*.63}" y="${y+14}" width="${w*.18}" height="${h*.3}" fill="#6e8780" opacity=".6"/><path d="M${x+w*.29} ${y+14}v${h*.3}" stroke="#344b4b" stroke-width="3"/></g>`;}
function lighthouse(x=620,y=90,h=390){let w=h*.21;return `<g>
<ellipse cx="${x}" cy="${y+73}" rx="${h*.38}" ry="${h*.35}" fill="url(#glow)"/>
<path d="M-80 ${y+15}L${x} ${y+66}L${x} ${y+82}L-80 ${y+220}Z" fill="url(#beam)"/>
<path d="M${x-w*.65} ${y+h}L${x-w*.39} ${y+96}H${x+w*.39}L${x+w*.65} ${y+h}Z" fill="url(#stone)"/>
<path d="M${x-w*.54} ${y+h*.7}H${x+w*.54}L${x+w*.58} ${y+h*.8}H${x-w*.58}Z" fill="#466668"/>
<path d="M${x-w*.44} ${y+h*.4}H${x+w*.44}L${x+w*.47} ${y+h*.49}H${x-w*.47}Z" fill="#486568"/>
<rect x="${x-9}" y="${y+h-68}" width="18" height="32" rx="9" fill="#1f3b41"/><rect x="${x-6}" y="${y+123}" width="12" height="24" rx="6" fill="#243e41"/>
<path d="M${x-w*.62} ${y+91}h${w*1.24}v10h-${w*1.24}z" fill="#1f3b41"/>
<path d="M${x-w*.48} ${y+80}v-33h${w*.96}v33Z" fill="#f5d18b"/><path d="M${x-w*.48} ${y+80}v-33m${w*.48} 0v33m${w*.48} 0v-33" stroke="#284349" stroke-width="5"/>
<path d="M${x-w*.65} ${y+47}L${x} ${y+13}L${x+w*.65} ${y+47}Z" fill="#283c41"/><path d="M${x} ${y+13}v-18" stroke="#324b50" stroke-width="3"/>
<path d="M${x-w*.65} ${y+80}h${w*1.3}m-${w*1.3} -8v20m${w*.22} -20v20m${w*.22} -20v20m${w*.22} -20v20m${w*.22} -20v20m${w*.22} -20v20" stroke="#253f45" stroke-width="3"/>
</g>`;}
function svg(body,h=600,customDefs=''){return `<svg xmlns="http://www.w3.org/2000/svg" width="900" height="${h}" viewBox="0 0 900 ${h}">${defs}${customDefs}${body}</svg>`;}
const base = `<rect width="900" height="1000" fill="url(#sky)"/>${stars}<circle cx="225" cy="104" r="33" fill="#d4d7bb" opacity=".7"/><circle cx="238" cy="93" r="32" fill="#28484f"/>`;
const rocks=`<path d="M440 510L535 426l43 29 68-34 58 39 80-21 116 87v130H440Z" fill="#172f36"/><path d="M489 514l52-57 29 20 80-24 65 34 57-17 67 50" fill="none" stroke="#4e6b68" stroke-width="5"/>`;
const harbor = `${base}<path d="M0 342q190-95 340-2t560-60v200H0Z" fill="#28484f" opacity=".5"/><rect y="420" width="900" height="580" fill="url(#sea)"/>${lighthouse(657,84,410)}${rocks}${house(470,425,75,62)}${waves(454)}${fog}<path d="M0 620Q190 555 385 650T900 640V1000H0Z" fill="#112b33"/><path d="M0 635Q140 580 310 648" fill="none" stroke="#728b7f" stroke-width="3"/><path d="M30 585v105m118-118v75m121-62v105M0 592q140-50 290 28" stroke="#142b31" stroke-width="10"/>`;
const envelope=`<g transform="translate(455 650) scale(.7) rotate(-12)"><path d="M0 0h242v161H0Z" fill="#d3c9a8"/><path d="M0 0l121 88L242 0" fill="#e5dcc0"/><path d="M0 161l87-77m155 77l-88-77" stroke="#b4a888" fill="none" stroke-width="2"/><circle cx="122" cy="84" r="20" fill="#ac5748"/><circle cx="122" cy="84" r="15" fill="none" stroke="#c98468"/><path d="M115 91l7-15 7 15m-11-5h8" stroke="#d79a78" fill="none" stroke-width="2"/><rect x="198" y="12" width="29" height="34" fill="#648b7e" stroke="#b8c2a7" stroke-width="2"/><path d="M203 38l9-18 9 18m-14-7h10" stroke="#b8c2a7" fill="none"/></g>`;
fs.writeFileSync(path.join(out,'scene_cover.svg'),svg(harbor+envelope,900));
fs.writeFileSync(path.join(out,'scene_lighthouse.svg'),svg(harbor));
fs.writeFileSync(path.join(out,'scene_dawn.svg'),svg(`<rect width="900" height="600" fill="#c6c6ad"/><circle cx="230" cy="218" r="82" fill="#f5dca1"/><path d="M0 350q190-95 340-2t560-60v200H0Z" fill="#87a7a1"/><rect y="420" width="900" height="200" fill="#6e9693"/>${lighthouse(657,84,410)}${rocks}${waves(454)}${fog}<path d="M160 250q12-15 25 0q12-15 25 0m-80-40q9-10 18 0q9-10 18 0" fill="none" stroke="#587779" stroke-width="3"/>`));
const station=`${base}<path d="M0 370h900v230H0Z" fill="#2b4146"/><path d="M0 421l900-70v230H0Z" fill="#657572"/><path d="M0 490l900-70m-900 91l900-70m-900 62l900-70" stroke="#263f45" stroke-width="6"/><path d="M0 92L900 20v54L0 187Z" fill="#122e37"/><path d="M0 153l900-90m-650 70v285m487-341v299" stroke="#203c43" stroke-width="20"/><path d="M222 124l155 275m332-320l153 275" stroke="#29464c" stroke-width="8"/><path d="M80 259l745-76v182L80 430Z" fill="#768a83"/><path d="M80 360l745-76v79L80 438Z" fill="#354d51"/><path d="M80 382l745-76" stroke="#d7cbb0" stroke-width="6"/>${Array.from({length:9},(_,i)=>`<path d="M${116+i*79} ${271-i*8}l48-5v54l-48 5Z" fill="#c5b58a" opacity="${i%3===0?.5:.95}"/><path d="M${140+i*79} ${269-i*8}v54" stroke="#48615e" stroke-width="3"/>`).join('')}<circle cx="254" cy="215" r="39" fill="#c9c6a8" stroke="#18343c" stroke-width="9"/><path d="M254 190v25l18 9" stroke="#344d50" stroke-width="4" fill="none"/><path d="M460 444l160-16v12l-160 16zm15 10v35m130-48v35" stroke="#1d363d" stroke-width="7"/><path d="M526 420h45l8 28-59 5Z" fill="#a18e65"/><path d="M538 419q9-21 24-2" fill="none" stroke="#a18e65" stroke-width="5"/><rect x="535" y="125" width="140" height="50" rx="3" fill="#1a3740" stroke="#8d9f90"/><path d="M560 151h89m-89 9h63" stroke="#c2c4aa" stroke-width="4"/>${fog}`;
fs.writeFileSync(path.join(out,'scene_station.svg'),svg(station));
const rain = Array.from({length:35},(_,i)=>`<path d="M${(i*97)%910} ${(i*83)%600}l-13 37" stroke="#b6c7bd" stroke-width="1" opacity=".2"/>`).join('');
const street=`${base}<path d="M370 262l-140 338h520L530 262Z" fill="#6b7a70"/><path d="M405 320L354 600m140-280l98 280" stroke="#a9a78a" opacity=".3" stroke-width="4"/><path d="M0 35l326 120v445H0Z" fill="#213c43"/><path d="M900 15L575 151v449h325Z" fill="#28474b"/><path d="M0 55l345 107-18 21L0 89m900-54L555 165l20 20L900 71" fill="#122e37"/>${house(339,269,75,95)}${house(472,259,85,112)}<rect x="65" y="192" width="142" height="151" rx="3" fill="#162f38" stroke="#71837a" stroke-width="5"/><rect x="82" y="210" width="96" height="109" fill="#c5b998" transform="rotate(-4 82 210)"/><path d="M94 230h66m-66 12h55m-55 12h60m-60 23h67m-67 12h60" stroke="#7b846e" stroke-width="3"/><path d="M650 234h161v195H650Z" fill="#ddac6b"/><path d="M685 234v195m61-195v195m-96-129h161m-161 69h161" stroke="#314b4b" stroke-width="12"/><path d="M601 194l246-54v39l-246 54Z" fill="#8b6750"/><path d="M291 170h280" stroke="#142f35" stroke-width="3"/><ellipse cx="437" cy="204" rx="19" ry="30" fill="#d5a565"/><path d="M424 181v44m26-44v44" stroke="#7b6c4f" stroke-width="3"/><path d="M630 471l135-12 102 141H549Z" fill="#d3b27b" opacity=".17"/>${rain}${fog}`;
fs.writeFileSync(path.join(out,'scene_street.svg'),svg(street));
const teahouse=`<rect width="900" height="600" fill="#233d42"/><rect x="45" y="45" width="810" height="420" fill="#53625a"/><rect x="85" y="76" width="360" height="290" fill="#203b43"/><path d="M85 76h360v290H85Z" fill="none" stroke="#a39a77" stroke-width="14"/><path d="M205 76v290m120-290v290M85 173h360M85 268h360" stroke="#a39a77" stroke-width="9"/>${rain}<path d="M0 465h900v135H0Z" fill="#243d3d"/><path d="M38 390h820l-68 130H122Z" fill="#967d58"/><path d="M122 520v80m668-80v80" stroke="#192e33" stroke-width="20"/><ellipse cx="450" cy="452" rx="126" ry="23" fill="#233d3d" opacity=".5"/>${[320,452,584].map((x,i)=>`<ellipse cx="${x}" cy="441" rx="35" ry="12" fill="#bbb48e"/><path d="M${x-23} 407q0 35 23 35t23-35" fill="#c6bea0"/><ellipse cx="${x}" cy="407" rx="23" ry="8" fill="#5d674e"/><path d="M${x} 391q-16-13 0-26t0-24" fill="none" stroke="#c2c7ae" stroke-width="3" opacity=".3"/>`).join('')}<rect x="590" y="102" width="138" height="172" fill="#21393e" stroke="#918968" stroke-width="9"/><circle cx="659" cy="164" r="24" fill="#a9aa8e"/><path d="M617 244q0-61 42-61t42 61Z" fill="#7b8b7c"/><path d="M450 0v89" stroke="#182f34" stroke-width="6"/><ellipse cx="450" cy="145" rx="173" ry="132" fill="url(#glow)"/><path d="M402 140l17-52h62l17 52Z" fill="#e2ba79"/><ellipse cx="450" cy="140" rx="48" ry="8" fill="#f7d69b"/>`;
fs.writeFileSync(path.join(out,'scene_teahouse.svg'),svg(teahouse));
const archive=`<rect width="900" height="600" fill="#1d353d"/><path d="M0 40h320v480H0m900-480H580v480h320" fill="#2c474b"/><path d="M340 105h220v290H340Z" fill="#64847c"/><path d="M450 105v290m-110-145h220" stroke="#233f43" stroke-width="12"/><path d="M340 280L80 600h700L560 280Z" fill="#b4ba98" opacity=".09"/>${[30,175,600,745].map(x=>`<rect x="${x}" y="68" width="126" height="430" fill="#546b63" stroke="#172f37" stroke-width="7"/>${Array.from({length:6},(_,i)=>`<rect x="${x+7}" y="${80+i*67}" width="112" height="60" fill="${i%2?'#4c625b':'#67786a'}" stroke="#263f42" stroke-width="3"/><rect x="${x+43}" y="${96+i*67}" width="36" height="10" fill="#b9b28f"/><path d="M${x+42} ${123+i*67}h38" stroke="#253d3d" stroke-width="5"/>`).join('')}`).join('')}<path d="M193 463h514l98 137H94Z" fill="#283f40"/><path d="M291 480l145-11 49 65-155 15Z" fill="#c2b897"/><path d="M311 488l116-9m-109 20l118-9m-113 21l119-9m-113 21l119-9" stroke="#7a826c" stroke-width="2"/><path d="M508 470h124l30 69H495Z" fill="#8a8b6e" stroke="#bec0a0" stroke-width="3"/><rect x="525" y="481" width="87" height="27" rx="4" fill="#3a514c"/><path d="M548 482v26m21-26v26m21-26v26" stroke="#a8ac8b" stroke-width="2"/><circle cx="571" cy="526" r="7" fill="#c3b98a"/>`;
fs.writeFileSync(path.join(out,'scene_archive.svg'),svg(archive));
const tunnel=`<rect width="900" height="600" fill="#0f2b34"/><path d="M34 600V291a416 416 0 01832 0v309" fill="#345556"/><path d="M148 600V315a302 302 0 01604 0v285" fill="#183b43"/><path d="M283 600V335a167 167 0 01334 0v265" fill="#345d5c"/><path d="M346 600V346a104 104 0 01208 0v254" fill="#102e36"/><rect x="393" y="314" width="114" height="138" fill="#78988a"/><path d="M406 315v139m20-139v139m20-139v139m20-139v139m20-139v139" stroke="#1d4146" stroke-width="5"/><path d="M0 485l450-85 450 85v115H0Z" fill="url(#sea)"/>${waves(486)}<path d="M50 600l353-153m447 153L497 447" stroke="#8b9b7d" stroke-width="17"/><path d="M48 600l355-153m446 153L498 447" stroke="#293f3c" stroke-width="8"/><path d="M685 251l-23 14 21 11-20 14m-15 8l-31 30 5 26" stroke="#b6c0a1" stroke-width="4" fill="none" opacity=".8"/><path d="M189 133q261-253 522 0m-466 43q205-193 410 0" fill="none" stroke="#6d8980" stroke-width="3" opacity=".35"/><circle cx="450" cy="341" r="80" fill="url(#glow)"/>`;
fs.writeFileSync(path.join(out,'scene_tunnel.svg'),svg(tunnel));

const icons={
 journey:'<path d="M3 5q5-2 9 1q4-3 9-1v15q-5-2-9 1q-4-3-9-1Zm9 1v15"/>',
 clue:'<circle cx="10" cy="10" r="6.5"/><path d="m15 15 6 6M7 10h6m-3-3v6"/>',
 people:'<circle cx="9" cy="8" r="3"/><path d="M3 20v-2a6 6 0 0112 0v2m1-15a3 3 0 010 6m2 3a5 5 0 013 5"/>',
 archive:'<rect x="4" y="3" width="16" height="18" rx="2"/><path d="M8 3v6h8V3M8 21v-7h8v7"/>',
 arrow:'<path d="M4 12h15m-6-6 6 6-6 6"/>',
 back:'<path d="m15 5-7 7 7 7"/>',
 clock:'<circle cx="12" cy="12" r="9"/><path d="M12 6v6l4 2"/>',
 check:'<path d="m5 12 5 5L20 7"/>',
 lock:'<rect x="5" y="10" width="14" height="11" rx="2"/><path d="M8 10V7a4 4 0 018 0v3m-4 5v2"/>',
 letter:'<rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 6 9 7 9-7M3 19l7-7m11 7-7-7"/>',
 ticket:'<path d="M3 5h18v5a2 2 0 000 4v5H3v-5a2 2 0 000-4Zm12 0v3m0 2v4m0 2v3"/>',
 photo:'<rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="8" cy="9" r="1.5"/><path d="m3 17 5-4 4 3 4-6 5 7"/>',
 news:'<path d="M3 4h18v16H3Zm4 4h3v4H7Zm7 0h4m-4 4h4M7 16h11"/>',
 voice:'<rect x="9" y="3" width="6" height="12" rx="3"/><path d="M6 10v2a6 6 0 0012 0v-2m-6 8v3m-4 0h8"/>',
 key:'<circle cx="8" cy="8" r="5"/><path d="m12 12 9 9m-3-3 3-3m-6 0 3-3"/>',
 book:'<path d="M5 3h15v18H5a2 2 0 010-4h15M5 3a2 2 0 00-2 2v14M8 7h8m-8 4h6"/>',
 tape:'<rect x="2" y="5" width="20" height="15" rx="2"/><circle cx="7" cy="11" r="2"/><circle cx="17" cy="11" r="2"/><path d="M7 11h10m-11 9 2-4h8l2 4"/>',
 map:'<path d="m3 5 6-2 6 2 6-2v16l-6 2-6-2-6 2Zm6-2v16m6-14v16"/>',
 pin:'<path d="M19 10c0 5-7 11-7 11S5 15 5 10a7 7 0 1114 0Z"/><circle cx="12" cy="10" r="2"/>',
 star:'<path d="m12 3 3 6 7 1-5 5 1 7-6-3-6 3 1-7-5-5 7-1Z"/>',
 settings:'<path d="M4 6h16M4 12h16M4 18h16"/><circle cx="9" cy="6" r="2" fill="#f7f4eb"/><circle cx="15" cy="12" r="2" fill="#f7f4eb"/><circle cx="9" cy="18" r="2" fill="#f7f4eb"/>',
 close:'<path d="m6 6 12 12M6 18 18 6"/>',
 replay:'<path d="M4 10a8 8 0 111 8M4 4v6h6"/>',
 light:'<path d="m8 21 1-11h6l1 11M7 10h10M9 7V4h6v3M7 4l5-3 5 3M1 5l4 1m14 0 4-1M10 14h4m-4 4h4"/>'
};
for (const [name,body] of Object.entries(icons)) fs.writeFileSync(path.join(out,`icon_${name}.svg`),`<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#35584f" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">${body}</svg>`);
fs.writeFileSync(path.join(out,'fog_app_icon.svg'),`<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256"><rect width="256" height="256" rx="60" fill="#173e45"/><path d="M7 30 154 80 7 145Z" fill="#e9d5a1" opacity=".35"/><path d="m111 202 13-112h33l15 112Z" fill="#ded9b8"/><path d="M112 157h55v18h-55Z" fill="#658c83"/><path d="M117 89h48V58h-48Z" fill="#e7b665"/><path d="m110 58 32-24 31 24Z" fill="#e1dac0"/><path d="M107 91h67M34 214q42-20 84 0t104 0" stroke="#a3b8a3" stroke-width="7" fill="none"/><circle cx="142" cy="187" r="7" fill="#315850"/></svg>`);
console.log('Generated 8 scenes, '+Object.keys(icons).length+' icons, and app icon.');
