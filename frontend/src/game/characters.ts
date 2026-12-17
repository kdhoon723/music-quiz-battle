//20241476-김도훈-(2026-12-17)
import boombox from "../assets/characters/boombox.webp";
import cassette from "../assets/characters/cassette.webp";
import drum from "../assets/characters/drum.webp";
import headphones from "../assets/characters/headphones.webp";
import keys from "../assets/characters/keys.webp";
import lp from "../assets/characters/lp.webp";
import mallang from "../assets/characters/mallang.webp";
import note from "../assets/characters/note.webp";
import speaker from "../assets/characters/speaker.webp";
import tambourine from "../assets/characters/tambourine.webp";

/** 서버의 CharacterCode 와 같은 값, 같은 순서. */
export const CHARACTERS = [
  { code: "cassette", name: "카셋", image: cassette },
  { code: "lp", name: "판판", image: lp },
  { code: "keys", name: "도레미", image: keys },
  { code: "headphones", name: "폰폰", image: headphones },
  { code: "speaker", name: "쿵쿵", image: speaker },
  { code: "note", name: "팔분이", image: note },
  { code: "tambourine", name: "찰랑", image: tambourine },
  { code: "drum", name: "둥둥", image: drum },
  { code: "boombox", name: "킹붐", image: boombox },
  { code: "mallang", name: "말랑", image: mallang },
] as const;

export type Character = (typeof CHARACTERS)[number];
export type CharacterCode = Character["code"];

export const characterOf = (code: CharacterCode): Character => CHARACTERS.find((character) => character.code === code) ?? CHARACTERS[0];

/** 이미 쓰는 캐릭터를 빼고 하나 고른다. */
export function randomCharacter(taken: readonly CharacterCode[] = []): CharacterCode {
  const free = CHARACTERS.filter((character) => !taken.includes(character.code));
  const pool = free.length > 0 ? free : CHARACTERS;
  return (pool[Math.floor(Math.random() * pool.length)] ?? CHARACTERS[0]).code;
}
