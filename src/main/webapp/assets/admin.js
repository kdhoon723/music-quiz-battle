//20241476-김도훈-(2026-12-17)
// 관리자 화면의 작은 동작. 저장과 거르기는 모두 폼이 하므로 이 파일이 없어도 일은 할 수 있다.

// 미리듣기: 하나를 틀면 다른 것은 멈춘다
const audio = new Audio();
let playing = null;

function stopAudio() {
  audio.pause();
  if (playing) {
    playing.textContent = playing.dataset.label;
    playing = null;
  }
}

audio.addEventListener("ended", stopAudio);

document.addEventListener("click", (event) => {
  const play = event.target.closest("[data-play]");
  if (play) {
    const again = play === playing;
    stopAudio();
    if (!again) {
      playing = play;
      play.dataset.label = play.textContent;
      play.textContent = "멈추기";
      audio.src = play.dataset.play;
      audio.play().catch(() => {
        if (playing === play) {
          stopAudio();
          play.textContent = "들을 수 없음";
        }
      });
    }
  }

  const confirming = event.target.closest("[data-confirm]");
  if (confirming && confirming.form.reportValidity() && !window.confirm(confirming.dataset.confirm)) {
    event.preventDefault();
  }

  const suggest = event.target.closest("[data-suggest]");
  if (suggest) {
    const letters = "abcdefghijkmnpqrstuvwxyz23456789";
    const picks = crypto.getRandomValues(new Uint32Array(10));
    document.getElementById(suggest.dataset.suggest).value = Array.from(picks, (n) => letters[n % letters.length]).join("");
  }
});

// 확률 막대 옆의 숫자
document.addEventListener("input", (event) => {
  if (event.target.type === "range") {
    event.target.parentElement.querySelector("output").textContent = event.target.value + "%";
  }
});

// 불러오기: 한글 정답을 쓰면 그 곡을 고른 것으로 보고, 고른 수를 센다
const importing = document.querySelector("[data-import]");
if (importing) {
  const count = () => {
    const picked = importing.querySelectorAll("[name=trackId]:checked").length;
    importing.querySelector("[data-count]").textContent = picked ? picked + "곡 고름" : "고른 곡 없음";
  };
  importing.addEventListener("input", (event) => {
    if (event.target.name.startsWith("title") && event.target.value.trim()) {
      event.target.closest("tr").querySelector("[name=trackId]").checked = true;
    }
    count();
  });
  count();
}
