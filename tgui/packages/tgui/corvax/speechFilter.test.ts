import { describe, expect, it } from 'bun:test';

import {
  applySpeechFilter,
  compileSpeechFilterView,
  parseSpeechFilterConfig,
  type SpeechFilterLists,
} from './speechFilter';

const CONFIG = {
  always: { roots: ['зорб', 'flarn'], exceptions: ['зорбит'] },
  streamer: { roots: ['кракоз', 'quib'], exceptions: ['кракозяб'] },
  mat: { roots: ['бряк', 'snek'], exceptions: ['бряканье'] },
  symbols: ['◆', '※※', 'б◆'],
};

const lists = parseSpeechFilterConfig(JSON.stringify(CONFIG))!;
const F = 'цветочек';
const hidden = (text: string) => '█'.repeat(Array.from(text).length);

function run(text: string, names: (keyof SpeechFilterLists)[]) {
  const picked: SpeechFilterLists = {};
  for (const name of names) {
    (picked as Record<string, unknown>)[name] = lists[name];
  }
  return applySpeechFilter(text, picked);
}

describe('parseSpeechFilterConfig', () => {
  it('rejects broken JSON and anything but an object', () => {
    for (const json of ['{not json', '[1, 2]', '["always"]', '"text"']) {
      expect(parseSpeechFilterConfig(json)).toBeNull();
    }
  });

  it('compiles empty roots to null', () => {
    const parsed = parseSpeechFilterConfig(
      '{"always": {"roots": [], "exceptions": []}}',
    );
    expect(parsed).toEqual({
      always: null,
      streamer: null,
      mat: null,
      symbols: [],
    });
  });

  it('merges the always list into the streamer list', () => {
    expect(lists.streamer).toEqual({
      roots: ['кракоз', 'quib', 'зорб', 'flarn'],
      exceptions: ['кракозяб', 'зорбит'],
    });
  });

  it('collapses roots, keeps exceptions as written, drops junk', () => {
    const parsed = parseSpeechFilterConfig(
      ' {"mat": {"roots": ["Бряк!", 5, "бряк", "ББРЯЯК"], "exceptions": "x"}, "symbols": ["", "◆", "◆", 3]}',
    );
    expect(parsed?.mat).toEqual({ roots: ['бряк'], exceptions: [] });
    expect(parsed?.symbols).toEqual(['◆']);
  });
});

describe('applySpeechFilter', () => {
  const cases: [string, (keyof SpeechFilterLists)[], string, string[]][] = [
    ['зорб', ['always'], F, ['always']],
    ['зорбит', ['always'], 'зорбит', []],
    ['зорб', ['streamer'], hidden('зорб'), ['streamer']],
    ['зорбит', ['streamer'], 'зорбит', []],
    ['зорб', ['mat'], 'зорб', []],
    ['кракоз', ['always'], 'кракоз', []],
    ['кракоз', ['streamer'], hidden('кракоз'), ['streamer']],
    ['кракозяб', ['streamer'], 'кракозяб', []],
    ['КРАКОООЗ', ['streamer'], hidden('КРАКОООЗ'), ['streamer']],
    ['бряк', ['streamer', 'mat'], hidden('бряк'), ['mat']],
    ['бряканье', ['mat'], 'бряканье', []],
    [
      'зорб бряк',
      ['always', 'streamer', 'mat'],
      `${F} ${hidden('бряк')}`,
      ['always', 'mat'],
    ],
    ['з о р б', ['streamer'], hidden('з о р б'), ['streamer']],
    ['з.о.р.б.', ['always'], `${F}.`, ['always']],
    ['зoрб', ['always'], F, ['always']],
    ['pjh,', ['always'], F, ['always']],
    ['PJH<', ['always'], F, ['always']],
    ['pjh,', ['streamer'], hidden('pjh,'), ['streamer']],
    ['pjh,bn', ['always'], 'pjh,bn', []],
    ['rhfrjp', ['streamer'], hidden('rhfrjp'), ['streamer']],
    ['адфкт', ['always'], F, ['always']],
    ['ЫТУЛ!', ['mat'], `${hidden('ЫТУЛ')}!`, ['mat']],
    ['hello,pjh,', ['streamer'], hidden('hello,pjh,'), ['streamer']],
    ['pj', ['always'], 'pj', []],
    ['зорбpjh,', ['always'], F, ['always']],
    ['◆ ok ◆', ['symbols'], '█ ok █', ['symbols']],
    ['※※※', ['symbols'], '██※', ['symbols']],
    ['зорб◆', ['always', 'symbols'], F, ['always', 'symbols']],
    [
      'зорб◆',
      ['streamer', 'symbols'],
      hidden('зорб◆'),
      ['streamer', 'symbols'],
    ],
    [
      'просто текст',
      ['always', 'streamer', 'mat', 'symbols'],
      'просто текст',
      [],
    ],
    ['', ['always', 'streamer', 'mat', 'symbols'], '', []],
  ];

  for (const [text, names, expected, hitNames] of cases) {
    it(`${JSON.stringify(text)} with ${names.join(', ')}`, () => {
      const result = run(text, names);
      expect(result.text).toBe(expected);
      expect(result.hits).toEqual({
        always: hitNames.includes('always'),
        streamer: hitNames.includes('streamer'),
        mat: hitNames.includes('mat'),
        symbols: hitNames.includes('symbols'),
      });
    });
  }

  it('counts characters, not UTF-16 units, when blacking out', () => {
    const astral = parseSpeechFilterConfig('{"symbols": ["𝔷𝔷"]}')!;
    expect(applySpeechFilter('a 𝔷𝔷 b', astral).text).toBe('a ██ b');
  });
});

describe('compileSpeechFilterView', () => {
  it('is null when there is nothing to hide', () => {
    expect(compileSpeechFilterView(null)).toBeNull();
    expect(compileSpeechFilterView({ symbols: [] })).toBeNull();
  });

  it('takes the lists as the server sends them', () => {
    const view = compileSpeechFilterView({
      streamer: lists.streamer,
      symbols: lists.symbols,
    })!;
    expect(applySpeechFilter('зорб ◆ бряк', view).text).toBe(
      `${hidden('зорб')} █ бряк`,
    );
  });
});
