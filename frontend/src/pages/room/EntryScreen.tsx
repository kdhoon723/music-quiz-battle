//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { ApiError, getRoom, type RoomPreview } from "../../api/client";
import { CodeForm } from "../../components/CodeForm";
import { Avatar, Logo } from "../../components/parts";
import { ProfileForm, shownNickname } from "../../components/ProfileForm";
import { randomCharacter, type CharacterCode } from "../../game/characters";
import type { JoinRequest } from "../../game/RoomSocket";
import { sound } from "../../game/sound";
import { loadProfile, loadSeat, saveProfile } from "../../game/storage";

const REFRESH_MS = 4_000;

/** 01 링크 입장. 없는 방이면 23번 화면을 보여 준다. */
export function EntryScreen({ code, join }: { code: string; join: (request: JoinRequest) => void }) {
  const [room, setRoom] = useState<RoomPreview | null>(null);
  const [error, setError] = useState<ApiError | null>(null);
  const [profile, setProfile] = useState(loadProfile);
  const [seat] = useState(() => loadSeat(code, "browser"));

  const gone = error?.status === 404;

  useEffect(() => {
    if (gone) return;
    const load = () =>
      getRoom(code).then(
        (found) => {
          setRoom(found);
          setError(null);
        },
        (failure: ApiError) => setError(failure),
      );
    void load();
    const timer = window.setInterval(load, REFRESH_MS);
    return () => window.clearInterval(timer);
  }, [code, gone]);

  // 고른 캐릭터를 그 사이에 다른 사람이 쓰면 남은 것으로 바꿔 준다
  const used = room?.players.map((player) => player.characterCode) ?? [];
  const clash = used.includes(profile.characterCode);
  useEffect(() => {
    if (clash) setProfile((current) => ({ ...current, characterCode: randomCharacter(used) }));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [clash]);

  if (gone) return <NoRoom code={code} />;
  if (!room) return <main className="scr center"><p className="lead">{error?.message ?? "방을 찾는 중…"}</p></main>;

  const people = room.players.filter((player) => !player.bot);
  const bots = room.players.length - people.length;
  const full = room.players.length >= room.maxPlayers;
  const taken: Partial<Record<CharacterCode, string>> = Object.fromEntries(room.players.map((player) => [player.characterCode, player.nickname]));
  const enter = () => {
    sound.unlock();
    saveProfile(profile);
    join({ nickname: shownNickname(profile), characterCode: profile.characterCode });
  };

  return (
    <main className="scr">
      <div className="brandrow"><Logo /><span className="hint">로그인 없이 바로</span></div>
      <div className="fan">
        {room.covers.slice(1, 3).map((cover, index) => <img key={cover} className={`f${index + 1}`} src={cover} alt="" />)}
        {room.covers[0] && <img className="f3" src={room.covers[0]} alt="" />}
        <span className="cnt">{room.songCount}<small>곡</small></span>
      </div>
      <div className="host"><Avatar code={room.hostCharacter} size="s" /><span><b>{room.hostNickname}</b>님이 같이 하재요</span></div>
      <h1 className="ttl">{room.setTitle}</h1>
      <div className="chips"><span>1초부터</span>{room.tags.slice(0, 3).map((tag) => <span key={tag}>{tag}</span>)}</div>
      <div className="waiting">
        <span className="stack">{room.players.slice(0, 5).map((player) => <Avatar key={player.characterCode} code={player.characterCode} size="s" />)}</span>
        <span><b>{people.map((player) => player.nickname).join(", ")}</b>{bots > 0 && `, 봇 ${bots}명`}<br />{room.playing ? "지금 한 판 하는 중이에요" : "대기실에 있어요"}</span>
      </div>
      <ProfileForm profile={profile} taken={taken} onChange={setProfile} />
      <button type="button" className="btn blue" disabled={full} onClick={enter}>{full ? "방이 가득 찼어요" : "입장하기"}</button>
      {seat && (
        <button
          type="button"
          className="btn ghost small again"
          onClick={() => {
            sound.unlock();
            join({ token: seat.token });
          }}
        >
          아까 하던 {seat.nickname} 자리로 돌아가기
        </button>
      )}
      <p className="fine">방 코드 <b>{room.code}</b> · {room.playing ? "다음 곡부터 같이 해요" : "캐릭터는 랜덤으로 골라뒀어요"}</p>
    </main>
  );
}

function NoRoom({ code }: { code: string }) {
  return (
    <main className="scr">
      <div className="brandrow"><Logo /></div>
      <div className="middle">
        <Avatar code="mallang" size="xl" />
        <h1 className="ttl">이 방은 끝났어요</h1>
        <p className="lead"><b>{code}</b> 방을 찾을 수 없어요.<br />코드를 다시 보거나, 친구에게 새 링크를 받아 주세요.</p>
      </div>
      <CodeForm label="방 코드 다시 쓰기" />
      <Link to="/rooms/new" className="btn ghost wide">새 방 만들기</Link>
    </main>
  );
}
