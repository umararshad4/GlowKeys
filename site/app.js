const $ = (selector) => document.querySelector(selector);
const player = $("video");
const play = $("#play");
const reduced = matchMedia("(prefers-reduced-motion: reduce)");
let animate = !reduced.matches;
let themes = [],
  selected = 0,
  category = "All",
  expanded = false;

for (const key of [
  "~",
  "1",
  "2",
  "3",
  "4",
  "5",
  "6",
  "7",
  "8",
  "9",
  "0",
  "–",
  "=",
  "delete",
]) {
  const cap = document.createElement("span");
  cap.textContent = key;
  $(".keys").append(cap);
}
function playback() {
  if (animate) player.play().catch(() => updateIcon());
  else player.pause();
  updateIcon();
}
function updateIcon() {
  play.textContent = player.paused ? "▶" : "Ⅱ";
  play.setAttribute(
    "aria-label",
    player.paused ? "Play animation" : "Pause animation",
  );
}
player.onplay = player.onpause = updateIcon;
play.onclick = () => {
  animate = player.paused;
  playback();
};
reduced.onchange = () => {
  animate = !reduced.matches;
  playback();
};
playback();
function select(index) {
  if (!themes.length) return;
  selected = (index + themes.length) % themes.length;
  const name = themes[selected].name;
  $("#current").textContent = name;
  player.setAttribute("aria-label", name + " animation preview");
  player.poster = "previews/" + selected + ".png";
  player.src = "previews/" + selected + ".mp4";
  playback();
  document
    .querySelectorAll(".card")
    .forEach((b) =>
      b.setAttribute("aria-pressed", Number(b.dataset.index) === selected),
    );
}
$("#prev").onclick = () => select(selected - 1);
$("#next").onclick = () => select(selected + 1);
function render() {
  const query = $("input").value.trim().toLowerCase();
  const matches = themes.filter(
    (t) =>
      (category === "All" || category === t.category) &&
      [t.name, t.scene, t.category].join(" ").toLowerCase().includes(query),
  );
  $(".grid").replaceChildren();
  for (const theme of matches.slice(0, expanded ? undefined : 6)) {
    const i = themes.indexOf(theme);
    const button = document.createElement("button");
    button.className = "card";
    button.dataset.index = i;
    button.setAttribute("aria-pressed", i === selected);
    button.setAttribute("aria-label", "Preview " + theme.name);
    const img = new Image();
    img.src = "previews/" + i + ".png";
    img.alt = "";
    img.loading = "lazy";
    const text = document.createElement("strong");
    text.textContent = theme.name;
    const kind = document.createElement("small");
    kind.textContent = theme.scene;
    button.append(img, text, kind);
    button.onclick = () => {
      select(i);
      play.focus({ preventScroll: true });
      $(".deck").scrollIntoView({
        block: "center",
        behavior: reduced.matches ? "instant" : "smooth",
      });
    };
    $(".grid").append(button);
  }
  $(".empty").hidden = matches.length > 0;
  $("#more").hidden = matches.length <= 6;
  $("#more").textContent = expanded
    ? "Show fewer"
    : "Show all " + matches.length + " themes";
  document
    .querySelectorAll("#cats button")
    .forEach((b) => b.setAttribute("aria-pressed", b.textContent === category));
}
$("input").oninput = () => {
  expanded = false;
  render();
};
$("#more").onclick = () => {
  expanded = !expanded;
  render();
  if (!expanded) $("#themes").scrollIntoView();
};
$("#reset").onclick = () => {
  category = "All";
  $("input").value = "";
  render();
  $("input").focus();
};
fetch("themes.json")
  .then((r) => r.json())
  .then((data) => {
    themes = data;
    for (const name of ["All", ...new Set(themes.map((t) => t.category))]) {
      const b = document.createElement("button");
      b.textContent = name;
      b.onclick = () => {
        category = name;
        expanded = false;
        render();
      };
      $("#cats").append(b);
    }
    render();
  })
  .catch(() => {
    $(".grid").textContent = "Unable to load themes. Refresh to try again.";
  });
