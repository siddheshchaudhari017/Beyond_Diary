import { fontRuns, renderBook } from './book-pdf.js';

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
    // Cover, two pages of contents, and at least one page per chapter.
    expect(pages).toBeGreaterThanOrEqual(23);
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
