import { join } from 'node:path';
import PDFDocument from 'pdfkit';

const ASSETS = join(import.meta.dirname, '../../../assets');
const FONTS = join(ASSETS, 'fonts');
/** Pictures made by make-cover.mjs beside them. */
const COVER = {
  front: join(ASSETS, 'cover/front.jpg'),
  back: join(ASSETS, 'cover/back.jpg'),
};
const FONT = {
  latin: join(FONTS, 'Figtree-Regular.ttf'),
  heading: join(FONTS, 'Figtree-SemiBold.ttf'),
  display: join(FONTS, 'StorybookDisplay-Bold.ttf'),
  devanagari: join(FONTS, 'NotoSansDevanagari-Regular.ttf'),
  emoji: join(FONTS, 'NotoEmoji-Regular.ttf'),
};
type FontName = Exclude<keyof typeof FONT, 'heading' | 'display'>;
type LatinFont = 'latin' | 'heading' | 'display';

const INK = '#231B45';
const BRAND = '#5B45B5';
const SOFT = '#6F6893';
const GOLD = '#F2C94C';
const FOIL = '#FFDF8A';
const DEEP_GOLD = '#B98A2B';
const LINE = '#DDD6F0';
const MARGIN = 58;
const SMALL_GAP = 12;
/** Where the author sits on the cover. The app draws it at the same place. */
const CHARACTER = { width: 112, ground: 525 };

export type BookPhoto = { body: Buffer; width: number; height: number };
export type BookChapter = {
  title: string;
  content: string;
  /** Year and month, as in 2026-05. */
  period: string;
  photos?: BookPhoto[];
};
export type Book = {
  author: string;
  title: string;
  language: string;
  chapters: BookChapter[];
  /** The author's own character, sitting, as a PNG without a background. */
  character?: BookPhoto;
};

const SEGMENTS = new Intl.Segmenter(undefined, { granularity: 'grapheme' });
// Parts of an emoji that the one-colour font has no picture for.
const INVISIBLE = /[\u{FE0E}\u{FE0F}]|\p{Emoji_Modifier}/gu;

/** Splits text where the font has to change, never inside one character. */
export function fontRuns(text: string): { font: FontName; text: string }[] {
  const runs: { font: FontName; text: string }[] = [];
  for (const { segment } of SEGMENTS.segment(text)) {
    const font: FontName =
      /\p{Extended_Pictographic}|\p{Regional_Indicator}/u.test(segment)
        ? 'emoji'
        : /\p{Script_Extensions=Devanagari}/u.test(segment)
          ? 'devanagari'
          : 'latin';
    const part = font === 'emoji' ? segment.replace(INVISIBLE, '') : segment;
    const last = runs.at(-1);
    // The emoji font's own space is too wide.
    const space = /^\s$/.test(segment) && last?.font !== 'emoji';
    if (last && (last.font === font || space)) last.text += part;
    else runs.push({ font, text: part });
  }
  return runs;
}

const monthName = (period: string, language: string) =>
  new Intl.DateTimeFormat(language, {
    month: 'long',
    year: 'numeric',
    timeZone: 'UTC',
  }).format(new Date(`${period}-01T00:00:00Z`));

/** "May 2026 – January 2027", or one month when there is only one. */
export function bookSpan(chapters: BookChapter[], language: string): string {
  const periods = chapters.map((chapter) => chapter.period).sort();
  const names = [periods[0], periods.at(-1)]
    .filter((period) => period !== undefined)
    .map((period) => monthName(period, language));
  return [...new Set(names)].join(' – ');
}

/** How the chapters write the days of a month, to set those lines apart. */
function dayNames(period: string, language: string): Set<string> {
  const format = new Intl.DateTimeFormat(language, {
    dateStyle: 'full',
    timeZone: 'UTC',
  });
  const [year, month] = period.split('-').map(Number);
  const names = new Set<string>();
  for (let day = 1; day <= 31; day++) {
    names.add(format.format(Date.UTC(year!, month! - 1, day)));
  }
  return names;
}

/** Cover, contents, one section per chapter and a back, on A5 for printing. */
export async function renderBook(book: Book): Promise<Uint8Array> {
  const pdf = new PDFDocument({
    size: 'A5',
    margin: MARGIN,
    bufferPages: true,
    info: { Title: book.title, Author: book.author, Creator: 'Beyond Diary' },
    lang: book.language,
    pdfVersion: '1.7',
  });
  const chunks: Buffer[] = [];
  const done = new Promise<void>((resolve, reject) => {
    pdf.on('data', (chunk: Buffer) => chunks.push(chunk));
    pdf.on('end', resolve);
    pdf.on('error', reject);
  });
  for (const [name, path] of Object.entries(FONT)) pdf.registerFont(name, path);

  const { width: pageWidth, height: pageHeight } = pdf.page;
  const width = pageWidth - 2 * MARGIN;
  const middle = pageWidth / 2;
  const bottom = pageHeight - MARGIN;
  const span = bookSpan(book.chapters, book.language);

  /** One line in several fonts. Returns where it ends. */
  const line = (
    text: string,
    x: number,
    y: number,
    latin: LatinFont = 'latin',
  ) => {
    for (const run of fontRuns(text)) {
      pdf
        .font(run.font === 'latin' ? latin : run.font)
        .text(run.text, x, y, { lineBreak: false, features: ['lnum'] });
      x += pdf.widthOfString(run.text, { features: ['lnum'] });
    }
    return x;
  };

  /** Centred lines. The library cannot centre a line with several fonts. */
  const centred = (
    text: string,
    size: number,
    color: string,
    latin: LatinFont = 'display',
    room = width,
  ) => {
    pdf.fontSize(size).fillColor(color);
    const lines: { font: string; text: string; width: number }[][] = [[]];
    let used = 0;
    for (const run of fontRuns(text)) {
      const font = run.font === 'latin' ? latin : run.font;
      pdf.font(font);
      for (const word of run.text.match(/\S+\s*|\s+/gu) ?? []) {
        const wide = pdf.widthOfString(word, { features: ['lnum'] });
        const seen = pdf.widthOfString(word.trimEnd(), { features: ['lnum'] });
        if (used + seen > room && used > 0) {
          lines.push([]);
          used = 0;
        }
        lines.at(-1)!.push({ font, text: word, width: wide });
        used += wide;
      }
    }
    let y = pdf.y;
    for (const words of lines) {
      const last = words.at(-1);
      if (last) {
        const text = last.text.trimEnd();
        pdf.font(last.font);
        last.width = pdf.widthOfString(text, { features: ['lnum'] });
        last.text = text;
      }
      const total = words.reduce((sum, word) => sum + word.width, 0);
      let x = middle - total / 2;
      for (const word of words) {
        pdf
          .font(word.font)
          .text(word.text, x, y, { lineBreak: false, features: ['lnum'] });
        x += word.width;
      }
      y += size * 1.25;
    }
    pdf.x = MARGIN;
    pdf.y = y;
  };

  /** A thin line with a diamond, between two parts of a page. */
  const ornament = (y: number, color: string, half = 46) => {
    pdf.lineWidth(0.8).strokeColor(color);
    for (const side of [-1, 1]) {
      pdf
        .moveTo(middle + side * 9, y)
        .lineTo(middle + side * half, y)
        .stroke();
    }
    pdf.fillColor(color);
    diamond(middle, y, 4);
  };
  const diamond = (x: number, y: number, size: number) =>
    pdf
      .polygon([x, y - size], [x + size, y], [x, y + size], [x - size, y])
      .fill();

  const frontCover = () => {
    pdf.image(COVER.front, 0, 0, { width: pageWidth, height: pageHeight });
    if (book.character) {
      const { body, width: wide, height: high } = book.character;
      const size = {
        width: CHARACTER.width,
        height: (CHARACTER.width * high) / wide,
      };
      pdf.image(
        body,
        middle - size.width / 2,
        CHARACTER.ground - size.height,
        size,
      );
    }
    pdf.y = 62;
    // A long title takes more lines, so it is set smaller.
    const size = book.title.length > 24 ? 30 : 46;
    centred(book.title, size, FOIL, 'display', width - 30);
    ornament(pdf.y + 12, GOLD, 60);
    pdf.y += 24;
    if (span) centred(span, 11.5, '#FFFFFF', 'heading');
    pdf.y = pageHeight - 62;
    centred(shorten(book.author, 34), book.author.length > 22 ? 15 : 19, FOIL);
  };

  const backCover = () => {
    pdf.addPage();
    pdf.image(COVER.back, 0, 0, { width: pageWidth, height: pageHeight });
    pdf.y = pageHeight * 0.4;
    centred(book.title, 24, FOIL);
    ornament(pdf.y + 10, GOLD);
    pdf.y += 24;
    centred(shorten(book.author, 34), 12, '#FFFFFF', 'heading');
    if (span) centred(span, 10, '#D9D2F5', 'latin');
    pdf.y = pageHeight - 64;
    centred('Beyond Diary', 10, GOLD, 'heading');
  };

  const paragraph = (text: string) => {
    pdf.fontSize(11).fillColor(INK);
    const runs = fontRuns(text);
    runs.forEach((run, index) =>
      pdf.font(run.font).text(run.text, {
        lineGap: 5,
        continued: index < runs.length - 1,
      }),
    );
  };

  /** A day keeps at least two lines of its text on the same page. */
  const dayLine = (text: string) => {
    if (pdf.y > bottom - 70) pdf.addPage();
    else pdf.y += 8;
    const { y } = pdf;
    pdf.fillColor(DEEP_GOLD);
    diamond(MARGIN + 3, y + 6.5, 3);
    pdf.fontSize(10.5).fillColor(BRAND);
    line(text, MARGIN + 13, y, 'heading');
    pdf.x = MARGIN;
    pdf.y = y + 20;
  };

  const photo = ({ body, width: wide, height: high }: BookPhoto) => {
    const scale = Math.min(width / wide, 230 / high);
    const [w, h] = [wide * scale, high * scale];
    if (pdf.y + h + SMALL_GAP > bottom) pdf.addPage();
    const [x, y] = [middle - w / 2, pdf.y + 4];
    pdf.save().roundedRect(x, y, w, h, 7).clip();
    pdf.image(body, x, y, { width: w, height: h });
    pdf.restore();
    pdf.roundedRect(x, y, w, h, 7).lineWidth(0.8).stroke(LINE);
    pdf.x = MARGIN;
    pdf.y = y + h + SMALL_GAP;
  };

  frontCover();

  const starts: number[] = [];
  pdf.addPage();
  const contents = pdf.bufferedPageRange().count - 1;
  // Room for the contents, which need page numbers not known yet.
  const perPage = 15;
  for (let i = perPage; i < book.chapters.length; i += perPage) pdf.addPage();

  for (const [index, chapter] of book.chapters.entries()) {
    pdf.addPage();
    starts.push(pdf.bufferedPageRange().count);
    pdf.outline.addItem(chapter.title);
    pdf.y = 66;
    pdf
      .lineWidth(1)
      .circle(middle, pdf.y + 12, 17)
      .stroke(DEEP_GOLD);
    pdf.y += 3;
    centred(`${index + 1}`, 14, BRAND);
    pdf.y += 17;
    centred(chapter.title, 25, INK);
    const month = monthName(chapter.period, book.language);
    if (month !== chapter.title) {
      pdf.y += 2;
      centred(month, 10.5, SOFT, 'latin');
    }
    ornament(pdf.y + 9, DEEP_GOLD);
    pdf.y += 30;
    for (const item of chapter.photos ?? []) photo(item);
    const days = dayNames(chapter.period, book.language);
    for (const part of chapter.content.split(/\n\s*\n/)) {
      const text = part.trim();
      if (!text) continue;
      if (days.has(text)) {
        dayLine(text);
        continue;
      }
      paragraph(text);
      pdf.moveDown(0.6);
    }
  }

  for (
    let page = 0;
    page * perPage < Math.max(book.chapters.length, 1);
    page++
  ) {
    pdf.switchToPage(contents + page);
    pdf.y = 66;
    centred('Contents', 25, INK);
    ornament(pdf.y + 9, DEEP_GOLD);
  }
  for (const [index, chapter] of book.chapters.entries()) {
    const page = contents + Math.floor(index / perPage);
    pdf.switchToPage(page);
    const y = 142 + (index % perPage) * 25;
    const number = `${starts[index]}`;
    pdf.fontSize(11).fillColor(BRAND);
    line(`${index + 1}`, MARGIN, y, 'heading');
    pdf.fillColor(INK);
    const end = line(shorten(chapter.title, 38), MARGIN + 24, y);
    pdf.font('heading').fillColor(BRAND);
    const start = MARGIN + width - pdf.widthOfString(number);
    pdf.text(number, start, y, { lineBreak: false });
    if (start - end > 20) {
      pdf
        .moveTo(end + 7, y + 9)
        .lineTo(start - 7, y + 9)
        .lineWidth(0.9)
        .lineCap('round')
        .dash(0.1, { space: 4 })
        .stroke('#B9B0DA')
        .undash();
    }
    pdf.link(MARGIN, y - 4, width, 22, `chapter-${index}`);
  }
  for (const [index, start] of starts.entries()) {
    pdf.switchToPage(start - 1);
    pdf.addNamedDestination(`chapter-${index}`);
  }

  const { count } = pdf.bufferedPageRange();
  for (let page = 1; page < count; page++) {
    pdf.switchToPage(page);
    // Writing below the margin would otherwise start a new page.
    pdf.page.margins.bottom = 0;
    pdf.y = pageHeight - 40;
    centred(`${page + 1}`, 9, BRAND, 'heading');
    pdf.fillColor(DEEP_GOLD);
    for (const side of [-1, 1]) diamond(middle + side * 15, pdf.y - 5.5, 1.6);
  }
  pdf.switchToPage(count - 1);
  backCover();
  pdf.end();
  await done;
  return new Uint8Array(Buffer.concat(chunks));
}

const shorten = (text: string, most: number) =>
  text.length > most ? `${text.slice(0, most - 1).trimEnd()}…` : text;
