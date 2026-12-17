//20241476-김도훈-(2026-12-17)
import { useState } from "react";
import { APP_ROOT } from "../../api/client";
import { BotSheet } from "../../components/BotSheet";
import { CharacterSheet } from "../../components/CharacterSheet";
import { Avatar, Dialog, Icon, Mosaic, Sheet } from "../../components/parts";
import { SetSheet } from "../../components/SetSheet";
import { SettingsForm } from "../../components/SettingsForm";
import type { CharacterCode } from "../../game/characters";
import type { Player, RoomSettings, RoomState } from "../../game/messages";
import { sound } from "../../game/sound";
import type { RoomControls } from "../../game/useRoom";

const LEVELS = { EASY: "쉬움", NORMAL: "보통", HARD: "어려움" } as const;

/** 03 대기실 */
export function LobbyScreen({ room, onLeave }: { room: RoomControls; onLeave: () => void }) {
  const { view, send } = room;
  const [sheet, setSheet] = useState<"set" | "bot" | "settings" | "character" | null>(null);
  const [copied, setCopied] = useState(false);
  const [asking, setAsking] = useState(false);
  const state = view.room as RoomState;
  const { settings, players } = state;
  const me = players.find((player) => player.id === view.myId);
  const isHost = state.hostId === view.myId;
  const bots = players.filter((player) => player.playerType === "BOT");
  const unready = players.filter((player) => player.connected && !player.ready && player.id !== state.hostId);
  const songCount = Math.min(settings.songCount, state.set.songCount);
  const close = () => setSheet(null);

  const share = async () => {
    const url = `${location.origin}${APP_ROOT}/r/${state.code}`;
    if (navigator.share) {
      await navigator.share({ title: "음잘알", text: `1초 듣고 노래 맞히기! 방 코드 ${state.code}`, url }).catch(() => undefined);
      return;
    }
    await navigator.clipboard.writeText(url).then(() => setCopied(true), () => window.prompt("이 주소를 복사해 보내 주세요", url));
    window.setTimeout(() => setCopied(false), 2_000);
  };
  const changeSettings = (next: RoomSettings) => send({ type: "SETTINGS", settings: next });
  const start = () => (unready.length > 0 ? setAsking(true) : send({ type: "START", force: false }));

  return (
    <main className="scr">
      <div className="topbar">
        <button type="button" className="back" aria-label="방 나가기" onClick={onLeave}><Icon name="back" /></button>
        <b>대기실</b>
        <span className="code">{state.code}</span>
        <button type="button" className="share" onClick={share}>{copied ? "복사했어요" : "링크 보내기"}</button>
      </div>
      <div className="setcard">
        <Mosaic covers={state.set.covers} />
        <div>
          <b className="st">{state.set.title}</b>
          <span className="sm">{songCount}곡 · {settings.stageMode === "FULL" ? "1초 → 2초 → 4초" : "1초만"}</span>
          {isHost && <button type="button" className="chg" onClick={() => setSheet("set")}>세트 바꾸기</button>}
        </div>
      </div>
      <div className="sec"><b>참가자</b><span>{players.length} / 8</span></div>
      {players.map((player) => (
        <PlayerRow key={player.id} player={player} isMe={player.id === view.myId} isHost={player.id === state.hostId} words={view.lastWords[player.id]} onChange={() => setSheet("character")} />
      ))}
      {isHost && (
        <button type="button" className="addbot" onClick={() => setSheet("bot")}>
          <span className="stack"><Avatar code="lp" size="t" /><Avatar code="speaker" size="t" /></span>
          {bots.length > 0 ? "봇 바꾸기" : "봇 넣기"}
        </button>
      )}
      <button type="button" className="rules" disabled={!isHost} onClick={() => setSheet("settings")}>
        <span>{settings.answerMode === "TEXT" ? "정답: 제목만" : "4개 중 고르기"}</span>
        <span>한 판 {songCount}곡</span>
        {bots.length > 0 && <span>봇 실력 {LEVELS[settings.botLevel]}</span>}
        <span className="e">{isHost ? "눌러서 바꾸기" : "방장만 바꿀 수 있어요"}</span>
      </button>
      <div className="bottom">
        <button
          type="button"
          className="btn ghost sq"
          aria-label="소리 확인"
          onClick={() => {
            sound.unlock();
            sound.chime();
          }}
        >
          <Icon name="speaker" />
        </button>
        {isHost ? (
          <button type="button" className="btn blue grow" onClick={start}>시작하기</button>
        ) : (
          <button
            type="button"
            className={`btn grow ${me?.ready ? "ghost" : "blue"}`}
            onClick={() => {
              sound.unlock();
              send({ type: "READY", ready: !me?.ready });
            }}
          >
            {me?.ready ? "준비 취소" : "준비"}
          </button>
        )}
      </div>

      {sheet === "set" && <SetSheet onClose={close} onPick={(set) => { send({ type: "SET", setCode: set.code }); close(); }} />}
      {sheet === "bot" && (
        <BotSheet
          botIds={bots.flatMap((bot) => bot.botId ?? [])}
          level={settings.botLevel}
          full={players.length >= 8}
          onClose={close}
          onLevel={(botLevel) => changeSettings({ ...settings, botLevel })}
          onToggle={(botId, add) => send({ type: add ? "BOT_ADD" : "BOT_REMOVE", botId })}
        />
      )}
      {sheet === "settings" && (
        <Sheet title="방 설정" onClose={close}>
          <SettingsForm settings={settings} setSize={state.set.songCount} onChange={changeSettings} />
          <button type="button" className="btn yellow wide" onClick={close}>다 골랐어</button>
        </Sheet>
      )}
      {sheet === "character" && me && (
        <CharacterSheet
          value={me.characterCode}
          taken={Object.fromEntries(players.filter((player) => player.id !== me.id).map((player) => [player.characterCode, player.nickname])) as Partial<Record<CharacterCode, string>>}
          onClose={close}
          onPick={(characterCode) => {
            send({ type: "PROFILE", characterCode });
            close();
          }}
        />
      )}
      {asking && (
        <Dialog title="그냥 시작할까요?">
          <p><b>{unready.map((player) => player.nickname).join(", ")}</b>님이 아직 준비하지 않았어요.</p>
          <div className="row2 wide">
            <button type="button" className="btn ghost" onClick={() => setAsking(false)}>기다리기</button>
            <button type="button" className="btn yellow" onClick={() => { setAsking(false); send({ type: "START", force: true }); }}>시작하기</button>
          </div>
        </Dialog>
      )}
    </main>
  );
}

function PlayerRow({ player, isMe, isHost, words, onChange }: { player: Player; isMe: boolean; isHost: boolean; words: string | undefined; onChange: () => void }) {
  const status = !player.connected ? "자리 비움" : isHost ? "방장" : player.ready ? "준비 완료" : "준비 중";
  return (
    <div className={`pl ${isMe ? "me-row" : ""}`}>
      {isMe ? (
        <button type="button" className="bare" aria-label="캐릭터 바꾸기" onClick={onChange}><Avatar code={player.characterCode} /></button>
      ) : (
        <Avatar code={player.characterCode} />
      )}
      <span className="nm">
        <span className="name">{player.nickname}</span>
        {isMe && <em>나</em>}
        {player.playerType === "BOT" && <em className="bt">봇</em>}
        {words && <q>{words}</q>}
      </span>
      {player.playerType !== "BOT" && <span className={`rd ${player.connected && (player.ready || isHost) ? "ok" : ""}`}>{status}</span>}
    </div>
  );
}
