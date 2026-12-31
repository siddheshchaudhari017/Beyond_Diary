import { join } from 'node:path';
import PDFDocument from 'pdfkit';

const FONTS = join(import.meta.dirname, '../../../assets/fonts');
const FONT = {
  latin: join(FONTS, 'Figtree-Regular.ttf'),
  heading: join(FONTS, 'Figtree-SemiBold.ttf'),
  devanagari: join(FONTS, 'NotoSansDevanagari-Regular.ttf'),
  emoji: join(FONTS, 'NotoEmoji-Regular.ttf'),
};
type FontName = Exclude<keyof typeof FONT, 'heading'>;

const INK = '#231B45';
const BRAND = '#5B45B5';
const GOLD = '#F2C94C';
const MARGIN = 64;

export type Book = {
  author: string;
  title: string;
  language: string;
  chapters: { title: string; content: string; period: string }[];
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

/** Cover, contents and one section per chapter, on A5 pages for printing. */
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

  const width = pdf.page.width - 2 * MARGIN;
  const fontOf = (font: FontName, heading: boolean) =>
    heading && font === 'latin' ? 'heading' : font;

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

  /** Centred lines. The library cannot centre a line with several fonts. */
  const heading = (text: string, size: number, color: string) => {
    pdf.fontSize(size).fillColor(color);
    const lines: { font: string; text: string; width: number }[][] = [[]];
    let used = 0;
    for (const run of fontRuns(text)) {
      const font = fontOf(run.font, true);
      pdf.font(font);
      for (const word of run.text.match(/\S+\s*|\s+/gu) ?? []) {
        const wide = pdf.widthOfString(word);
        if (used + wide > width && used > 0) {
          lines.push([]);
          used = 0;
        }
        lines.at(-1)!.push({ font, text: word, width: wide });
        used += wide;
      }
    }
    let y = pdf.y;
    for (const line of lines) {
      const total = line.reduce((sum, word) => sum + word.width, 0);
      let x = MARGIN + (width - total) / 2;
      for (const word of line) {
        pdf.font(word.font).text(word.text, x, y, { lineBreak: false });
        x += word.width;
      }
      y += size * 1.35;
    }
    pdf.x = MARGIN;
    pdf.y = y;
  };

  pdf.rect(0, 0, pdf.page.width, pdf.page.height).fill(BRAND);
  pdf
    .roundedRect(24, 24, pdf.page.width - 48, pdf.page.height - 48, 12)
    .lineWidth(1.5)
    .stroke(GOLD);
  pdf.y = pdf.page.height * 0.36;
  heading(book.title, 32, '#FFFFFF');
  pdf.moveDown(0.5);
  heading(book.author, 15, GOLD);

  const starts: number[] = [];
  pdf.addPage();
  const contents = pdf.bufferedPageRange().count - 1;
  // Room for the contents, which need page numbers not known yet.
  const perPage = 18;
  for (let i = perPage; i < book.chapters.length; i += perPage) pdf.addPage();

  for (const [index, chapter] of book.chapters.entries()) {
    pdf.addPage();
    starts.push(pdf.bufferedPageRange().count);
    pdf.outline.addItem(chapter.title);
    heading(`${index + 1}`, 13, BRAND);
    heading(chapter.title, 20, INK);
    pdf.moveDown();
    for (const part of chapter.content.split(/\n\s*\n/)) {
      if (!part.trim()) continue;
      paragraph(part.trim());
      pdf.moveDown(0.6);
    }
  }

  for (const [index, chapter] of book.chapters.entries()) {
    pdf.switchToPage(contents + Math.floor(index / perPage));
    const y = MARGIN + (index % perPage) * 24;
    const title = shorten(`${index + 1}.  ${chapter.title}`);
    let x = MARGIN;
    pdf.fontSize(11).fillColor(INK);
    for (const run of fontRuns(title)) {
      pdf.font(run.font).text(run.text, x, y, { lineBreak: false });
      x += pdf.widthOfString(run.text);
    }
    pdf
      .font('latin')
      .text(`${starts[index]}`, MARGIN, y, { width, align: 'right' });
  }

  const { count } = pdf.bufferedPageRange();
  for (let page = 1; page < count; page++) {
    pdf.switchToPage(page);
    // Writing below the margin would otherwise start a new page.
    pdf.page.margins.bottom = 0;
    pdf
      .font('latin')
      .fontSize(9)
      .fillColor(BRAND)
      .text(`${page + 1}`, MARGIN, pdf.page.height - 40, {
        width: pdf.page.width - 2 * MARGIN,
        align: 'center',
        lineBreak: false,
      });
  }
  pdf.end();
  await done;
  return new Uint8Array(Buffer.concat(chunks));
}

const shorten = (title: string) =>
  title.length > 42 ? `${title.slice(0, 41).trimEnd()}…` : title;
