import sharp from 'sharp';
import { bookSpan, fontRuns, renderBook } from './book-pdf.js';

describe('book PDF', () => {
  it('changes the font without breaking a character', () => {
    expect(fontRuns('Party 🎉👩‍👩‍👧 with नमस्ते दोस्त।!')).toEqual([
      { font: 'latin', text: 'Party ' },
      { font: 'emoji', text: '🎉👩‍👩‍👧' },
      { font: 'latin', text: ' with ' },
      { font: 'devanagari', text: 'नमस्ते दोस्त।' },
      { font: 'latin', text: '!' },
    ]);
  });

  it('makes a file with a cover, contents and every chapter', async () => {
    const chapters = Array.from({ length: 20 }, (_, i) => ({
      title: `Chapter ${i} 🎉`,
      content: 'One day.\n\nनमस्ते दोस्त 😀 '.repeat(60),
      period: '2026-05',
    }));
    const file = await renderBook({
      author: 'Aanya',
      title: 'My Life Story',
      language: 'en',
      chapters,
    });
    const text = Buffer.from(file).toString('latin1');
    expect(text.startsWith('%PDF-1.7')).toBe(true);
    const pages = Number(/\/Count (\d+)/.exec(text)![1]);
    // Two covers, two pages of contents, and at least one page per chapter.
    expect(pages).toBeGreaterThanOrEqual(24);
    // Each line of the contents leads to its chapter.
    expect(text.match(/\/Subtype \/Link/g)).toHaveLength(20);
  });

  it('puts the photos into their chapter', async () => {
    const body = await sharp({
      create: { width: 300, height: 200, channels: 3, background: '#FF0000' },
    })
      .jpeg()
      .toBuffer();
    const pictures = async (photos: number) => {
      const file = await renderBook({
        author: 'अन्या 🎉',
        title: 'A title so long that it needs more than one line',
        language: 'en',
        chapters: [
          {
            title: 'May 2026',
            content: 'Friday, May 1, 2026\n\nI sang.',
            period: '2026-05',
            photos: Array.from({ length: photos }, () => ({
              body,
              width: 300,
              height: 200,
            })),
          },
        ],
      });
      const text = Buffer.from(file).toString('latin1');
      return text.match(/\/Subtype \/Image/g)!.length;
    };
    // Each cover is a picture too.
    expect(await pictures(0)).toBe(2);
    expect(await pictures(3)).toBe(5);
  });

  it('puts the character of the author on the cover', async () => {
    const body = await sharp({
      create: { width: 152, height: 276, channels: 4, background: '#FF000080' },
    })
      .png()
      .toBuffer();
    const file = await renderBook({
      author: 'Aanya',
      title: 'My Life Story',
      language: 'en',
      chapters: [],
      character: { body, width: 152, height: 276 },
    });
    const text = Buffer.from(file).toString('latin1');
    // The two covers, the character and the mask of its background.
    expect(text.match(/\/Subtype \/Image/g)).toHaveLength(4);
  });

  it('says which months the book is about', () => {
    const of = (...periods: string[]) =>
      bookSpan(
        periods.map((period) => ({ title: '', content: '', period })),
        'en',
      );
    expect(of('2027-01', '2026-05', '2026-12')).toBe('May 2026 – January 2027');
    expect(of('2026-05', '2026-05')).toBe('May 2026');
    expect(of()).toBe('');
  });

  it('works for a diary without chapters', async () => {
    const file = await renderBook({
      author: 'A',
      title: 'T',
      language: 'en',
      chapters: [],
    });
    expect(file.length).toBeGreaterThan(500);
  });
});
