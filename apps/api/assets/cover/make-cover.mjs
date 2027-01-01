// Draws the pictures on the book's covers and stores them for the PDF and the app.
// Run from apps/api after a change: node assets/cover/make-cover.mjs
// It has no words in it: the title and the name are set as real text later.
import { join } from 'node:path';
import sharp from 'sharp';

const HERE = import.meta.dirname;
const APP = join(HERE, '../../../mobile/assets/art/pdf_cover.jpg');
const [W, H] = [420, 595];

/** The same sky every time. */
let seed = 7;
const random = () => {
  seed = (seed * 16807) % 2147483647;
  return seed / 2147483647;
};
const between = (from, to) => from + random() * (to - from);
const n = (value) => value.toFixed(1);

const stars = Array.from({ length: 190 }, () => {
  const [x, y] = [between(0, W), between(0, 350)];
  const size = random() ** 3 * 1.1 + 0.3;
  // The title stands here.
  const title = Math.abs(x - W / 2) < 105 && y > 58 && y < 222;
  if (title && size > 0.45) return '';
  return `<circle cx="${n(x)}" cy="${n(y)}" r="${size.toFixed(2)}" fill="#FFF6DA" opacity="${between(0.35, 0.95).toFixed(2)}"/>`;
}).join('');

const sparkle = (x, y, r, opacity = 1) =>
  `<path transform="translate(${x} ${y})" opacity="${opacity}" fill="#FFE9AE"
    d="M0 ${-r}Q${r * 0.12} ${-r * 0.12} ${r} 0Q${r * 0.12} ${r * 0.12} 0 ${r}Q${-r * 0.12} ${r * 0.12} ${-r} 0Q${-r * 0.12} ${-r * 0.12} 0 ${-r}Z"/>`;

/** Light that rises from the open book and becomes the stars. */
const dust = Array.from({ length: 60 }, () => {
  const t = random();
  const x = 210 + (random() - 0.5) * (26 + 150 * t) + Math.sin(t * 7) * 16;
  return `<circle cx="${n(x)}" cy="${n(458 - 175 * t)}" r="${(between(0.7, 2.1) * (1.1 - t * 0.5)).toFixed(2)}" fill="#FFE7A3" opacity="${(0.95 - 0.55 * t).toFixed(2)}"/>`;
}).join('');

const pine = (x, y, h, color) => {
  const w = h * 0.38;
  const layer = (top, bottom, half) =>
    `M${n(x)} ${n(y - h * top)}L${n(x + half)} ${n(y - h * bottom)}H${n(x - half)}Z`;
  return `<path fill="${color}" d="${layer(1, 0.58, w * 0.55)}${layer(0.78, 0.32, w * 0.78)}${layer(0.52, 0.06, w)}M${n(x - 1.2)} ${n(y - h * 0.08)}h2.4v${n(h * 0.1)}h-2.4Z"/>`;
};
const forest = (from, to, count, line, [low, high], color) =>
  Array.from({ length: count }, (_, i) => {
    const x = from + ((to - from) * (i + between(0.1, 0.9))) / count;
    return pine(x, line(x), between(low, high), color);
  }).join('');

const flower = (x, y, color) =>
  `<g transform="translate(${n(x)} ${n(y)})"><path d="M0 0V7" stroke="#2C6A55" stroke-width="1"/>
  ${[0, 72, 144, 216, 288].map((a) => `<circle r="1.7" cy="-2.1" transform="rotate(${a})" fill="${color}"/>`).join('')}<circle r="1.3" fill="#FFE08A"/></g>`;
const meadow = Array.from({ length: 34 }, () => {
  const side = random() < 0.5;
  const x = side ? between(8, 128) : between(292, 412);
  return flower(
    x,
    between(540, 586),
    ['#F7A6C4', '#FFF1D6', '#B9A7FF', '#FFC46B'][Math.floor(random() * 4)],
  );
}).join('');

/** Golden lines, drawn inwards at the corners. */
const framed = (inset, cut, thick) => {
  const [right, low] = [W - inset, H - inset];
  const turn = `A${cut} ${cut} 0 0 0`;
  return `<path fill="none" stroke="url(#foil)" stroke-width="${thick}" d="M${inset + cut} ${inset}H${right - cut}${turn} ${right} ${inset + cut}V${low - cut}${turn} ${right - cut} ${low}H${inset + cut}${turn} ${inset} ${low - cut}V${inset + cut}${turn} ${inset + cut} ${inset}Z"/>`;
};
const diamond = (x, y) =>
  `<path fill="url(#foil)" d="M${x} ${y - 3.4}l3.4 3.4l-3.4 3.4l-3.4 -3.4Z"/>`;
const frame = `<defs><linearGradient id="foil" gradientUnits="userSpaceOnUse" x1="0" y1="0" x2="${W}" y2="${H}">
  <stop offset="0" stop-color="#FFF3C4"/><stop offset=".3" stop-color="#F2C94C"/><stop offset=".55" stop-color="#FFF0BD"/><stop offset=".8" stop-color="#E0A93A"/><stop offset="1" stop-color="#FFE39A"/></linearGradient></defs>
${framed(17, 14, 1.7)}${framed(22, 12, 0.7)}${diamond(20, 20)}${diamond(W - 20, 20)}${diamond(20, H - 20)}${diamond(W - 20, H - 20)}`;

const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}">
<defs>
  <linearGradient id="sky" x2="0" y2="1">
    <stop offset="0" stop-color="#0B1037"/><stop offset=".3" stop-color="#1C1F63"/>
    <stop offset=".52" stop-color="#4B3A97"/><stop offset=".67" stop-color="#A55CA6"/>
    <stop offset=".76" stop-color="#F29C82"/><stop offset=".84" stop-color="#FFD08A"/>
  </linearGradient>
  <radialGradient id="moonlight"><stop offset="0" stop-color="#FFF3CF" stop-opacity=".75"/>
    <stop offset=".35" stop-color="#FFD9A0" stop-opacity=".28"/><stop offset="1" stop-color="#FFD9A0" stop-opacity="0"/></radialGradient>
  <radialGradient id="moon" cx=".4" cy=".36"><stop offset="0" stop-color="#FFFDF2"/><stop offset=".7" stop-color="#FFEDBE"/><stop offset="1" stop-color="#F9D792"/></radialGradient>
  <linearGradient id="far" x2="0" y2="1"><stop offset="0" stop-color="#7B5BB4"/><stop offset="1" stop-color="#D583A0"/></linearGradient>
  <linearGradient id="mid" x2="0" y2="1"><stop offset="0" stop-color="#4C3D94"/><stop offset="1" stop-color="#7B55A5"/></linearGradient>
  <linearGradient id="near" x2="0" y2="1"><stop offset="0" stop-color="#2B2A70"/><stop offset="1" stop-color="#1F2158"/></linearGradient>
  <linearGradient id="hill" x2="0" y2="1"><stop offset="0" stop-color="#2F7A63"/><stop offset=".45" stop-color="#1D5350"/><stop offset="1" stop-color="#102B3C"/></linearGradient>
  <radialGradient id="glow"><stop offset="0" stop-color="#FFF4C4" stop-opacity=".95"/><stop offset=".3" stop-color="#FFD873" stop-opacity=".55"/><stop offset="1" stop-color="#FFC24D" stop-opacity="0"/></radialGradient>
  <linearGradient id="beam" x1="0" y1="1" x2="0" y2="0"><stop offset="0" stop-color="#FFEDB0" stop-opacity=".6"/><stop offset="1" stop-color="#FFEDB0" stop-opacity="0"/></linearGradient>
  <linearGradient id="road" x2="0" y2="1"><stop offset="0" stop-color="#FFE2A6"/><stop offset="1" stop-color="#E9A95F"/></linearGradient>
  <linearGradient id="sweater" x2="0" y2="1"><stop offset="0" stop-color="#FFC24A"/><stop offset="1" stop-color="#E28A1E"/></linearGradient>
  <linearGradient id="hair" x2="0" y2="1"><stop offset="0" stop-color="#6B3F26"/><stop offset="1" stop-color="#3D2116"/></linearGradient>
  <linearGradient id="cover" x2="1" y2="1"><stop offset="0" stop-color="#B8412F"/><stop offset="1" stop-color="#7C2320"/></linearGradient>
  <linearGradient id="shade" x2="0" y2="1"><stop offset="0" stop-color="#060A26" stop-opacity=".0"/><stop offset="1" stop-color="#060A26" stop-opacity=".72"/></linearGradient>
  <filter id="soft" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="7"/></filter>
  <filter id="blur" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="1.6"/></filter>
</defs>
<rect width="${W}" height="${H}" fill="url(#sky)"/>
<path d="M-80 280C90 190 200 210 300 110S440 -20 520 -60V60C420 130 380 190 300 230S100 260 -80 380Z" fill="#8E7BE8" opacity=".17" filter="url(#soft)"/>
${stars}
${sparkle(62, 92, 7)}${sparkle(352, 210, 6)}${sparkle(95, 262, 5, 0.9)}${sparkle(372, 66, 5, 0.8)}${sparkle(36, 196, 4, 0.8)}${sparkle(318, 268, 4, 0.8)}
<circle cx="210" cy="345" r="150" fill="url(#moonlight)"/>
<circle cx="210" cy="345" r="62" fill="url(#moon)"/>
<g fill="#EFC983" opacity=".38"><circle cx="186" cy="330" r="9"/><circle cx="232" cy="318" r="6"/><circle cx="226" cy="352" r="11"/><circle cx="196" cy="362" r="5"/><circle cx="208" cy="306" r="4"/></g>
<g fill="#FFE3C4" opacity=".34" filter="url(#blur)"><ellipse cx="96" cy="352" rx="62" ry="5"/><ellipse cx="132" cy="360" rx="52" ry="4.5"/><ellipse cx="322" cy="338" rx="66" ry="5"/><ellipse cx="290" cy="346" rx="44" ry="4"/><ellipse cx="372" cy="372" rx="52" ry="5"/></g>
<path fill="url(#far)" d="M0 408L38 372L66 394L112 344L150 392L176 378L214 410L262 372L296 396L338 346L376 390L398 374L420 392V595H0Z"/>
<path fill="#FFE9DC" opacity=".6" d="M112 344L97 361L108 358L114 364L121 357L127 363ZM338 346L323 363L333 360L340 366L347 359L352 363Z"/>
<path fill="url(#mid)" d="M0 430C40 404 80 410 118 424S190 440 232 424S320 396 420 428V595H0Z"/>
${forest(0, 130, 15, (x) => 424 - Math.sin((x / 130) * 3) * 9, [16, 30], '#3A3486')}
${forest(296, 420, 14, (x) => 426 - Math.sin(((x - 296) / 124) * 3) * 8, [16, 32], '#3A3486')}
<path fill="url(#near)" d="M0 458C60 432 120 442 176 462S300 470 420 440V595H0Z"/>
<path fill="url(#road)" d="M262 421C300 426 322 432 300 440S246 456 268 482L322 492C292 466 306 454 332 444S330 424 264 420Z" opacity=".95"/>
${forest(0, 92, 9, (x) => 462 - x * 0.1, [34, 62], '#1A1D55')}
${forest(330, 420, 9, (x) => 462 - (x - 330) * 0.1, [34, 66], '#1A1D55')}
<path fill="url(#hill)" d="M0 530C70 486 140 474 210 474S350 486 420 530V595H0Z"/>
<path d="M0 530C70 486 140 474 210 474S350 486 420 530" fill="none" stroke="#9BE0B4" stroke-width="1.2" opacity=".45"/>
<ellipse cx="210" cy="512" rx="150" ry="28" fill="#FFDB80" opacity=".28" filter="url(#soft)"/>
${meadow}
<path d="M196 452L138 268H282L224 452Z" fill="url(#beam)" filter="url(#soft)"/>
<circle cx="210" cy="462" r="86" fill="url(#glow)"/>
${dust}
<ellipse cx="210" cy="518" rx="58" ry="7" fill="#08132A" opacity=".45" filter="url(#blur)"/>
<g id="reader" stroke-linejoin="round" stroke-linecap="round">
  <path fill="#23264F" stroke="#121433" stroke-width="1.3" d="M166 508C154 494 172 484 190 487L230 487C248 484 266 494 254 508C244 518 226 515 210 511C194 515 176 518 166 508Z"/>
  <path fill="#7A4326" stroke="#3B1D10" stroke-width="1.2" d="M186 509C176 508 170 513 174 518C180 522 196 520 199 515ZM234 509C244 508 250 513 246 518C240 522 224 520 221 515Z"/>
  <path fill="url(#sweater)" stroke="#8A4B0E" stroke-width="1.3" d="M192 441C178 445 169 462 168 482C172 490 184 492 192 490H228C236 492 248 490 252 482C251 462 242 445 228 441C218 446 202 446 192 441Z"/>
  <path d="M181 462C179 470 180 478 184 484M239 462C241 470 240 478 236 484" stroke="#B3670F" stroke-width="1.2" fill="none"/>
  <path fill="#F3B98E" d="M203 434h14v9q-7 5-14 0Z"/>
  <ellipse cx="181" cy="415" rx="5.5" ry="7" fill="#F3B98E" stroke="#8C4A2C" stroke-width="1.1"/>
  <ellipse cx="239" cy="415" rx="5.5" ry="7" fill="#F3B98E" stroke="#8C4A2C" stroke-width="1.1"/>
  <path fill="#FFD2A8" stroke="#8C4A2C" stroke-width="1.2" d="M183 404C182 424 192 440 210 440S238 424 237 404C236 388 184 388 183 404Z"/>
  <path fill="url(#hair)" stroke="#27120A" stroke-width="1.2" d="M180 412C172 396 176 378 190 374C196 364 214 362 222 368C236 368 248 384 241 411C238 406 237 402 236 397C230 400 226 398 223 394C218 400 210 401 205 396C200 402 192 402 188 399C185 403 183 407 180 412Z"/>
  <path d="M192 381C198 374 208 371 216 374" stroke="#A56A43" stroke-width="2" fill="none" opacity=".8"/>
  <path d="M192 407Q198 404 203 407M217 407Q222 404 228 407" stroke="#3D2116" stroke-width="1.9" fill="none"/>
  <path d="M193 416Q198 420.500 203 416M217 416Q222 420.500 227 416" stroke="#2A150C" stroke-width="1.9" fill="none"/>
  <path d="M208 421Q210 423 212 421" stroke="#C97F57" stroke-width="1.2" fill="none"/>
  <path d="M203 428Q210 434 217 428" stroke="#8C3B28" stroke-width="1.6" fill="none"/>
  <ellipse cx="192" cy="424" rx="5" ry="3" fill="#FF9B7D" opacity=".55"/><ellipse cx="228" cy="424" rx="5" ry="3" fill="#FF9B7D" opacity=".55"/>
  <path fill="url(#cover)" stroke="#4D1210" stroke-width="1.3" d="M210 466C196 455 178 455 165 459L170 493C183 490 198 491 210 500C222 491 237 490 250 493L255 459C242 455 224 455 210 466Z"/>
  <path fill="#FFF7DF" d="M210 464C197 452 181 452 169 455L170 459C182 457 198 458 210 468C222 458 238 457 250 459L251 455C239 452 223 452 210 464Z"/>
  <path d="M210 468V499" stroke="#4D1210" stroke-width="1.4"/>
  <path d="M176 465L179 485Q190 484 201 489L200 468Q188 463 176 465ZM244 465L241 485Q230 484 219 489L220 468Q232 463 244 465Z" stroke="#F6C76B" stroke-width="1" fill="none" opacity=".85"/>
  <path fill="#FFD2A8" stroke="#8C4A2C" stroke-width="1.1" d="M165 472C160 474 160 483 166 486C172 487 175 483 173 478C172 473 169 471 165 472ZM255 472C260 474 260 483 254 486C248 487 245 483 247 478C248 473 251 471 255 472Z"/>
</g>
<ellipse cx="210" cy="452" rx="40" ry="11" fill="#FFF0B5" opacity=".5" filter="url(#blur)"/>
<path d="M183 428C190 441 230 441 237 428" stroke="#FFF0B5" stroke-width="2.4" fill="none" opacity=".65" filter="url(#blur)"/>
<rect y="520" width="${W}" height="75" fill="url(#shade)"/>
${frame}
</svg>`;

const farStars = Array.from({ length: 130 }, () => {
  const [x, y] = [between(0, W), between(0, H)];
  return `<circle cx="${n(x)}" cy="${n(y)}" r="${(random() ** 3 + 0.3).toFixed(2)}" fill="#FFF6DA" opacity="${between(0.25, 0.85).toFixed(2)}"/>`;
}).join('');
const back = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}">
<defs><linearGradient id="sky" x2="0" y2="1"><stop offset="0" stop-color="#0B1037"/><stop offset=".55" stop-color="#1C1F63"/><stop offset="1" stop-color="#4B3A97"/></linearGradient></defs>
<rect width="${W}" height="${H}" fill="url(#sky)"/>
${farStars}${sparkle(84, 120, 7)}${sparkle(338, 168, 5, 0.9)}${sparkle(70, 430, 5, 0.8)}${sparkle(348, 470, 7)}
${frame}
</svg>`;

const draw = (picture, width) =>
  sharp(Buffer.from(picture), { density: (72 * width) / W }).resize(
    width,
    Math.round((width * H) / W),
    { fit: 'fill' },
  );
// 300 dots per inch on A5 paper.
for (const [name, picture] of Object.entries({ front: svg, back })) {
  await draw(picture, 1748)
    .jpeg({ quality: 88, mozjpeg: true, chromaSubsampling: '4:4:4' })
    .toFile(join(HERE, `${name}.jpg`));
}
await draw(svg, 840).jpeg({ quality: 84, mozjpeg: true }).toFile(APP);
