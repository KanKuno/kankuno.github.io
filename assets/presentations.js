function refreshPresentations() {
  const section = document.getElementById("presentations");
  const today = new Intl.DateTimeFormat("sv-SE", {
    timeZone: "Asia/Tokyo"
  }).format(new Date());

  for (const row of section.querySelectorAll("[data-end]")) {
    const end = row.dataset.end;
    const [year, month, day] = end.split("-").map(Number);
    // Clamp the anniversary to the last day of the target month.
    const expiry = new Date(Date.UTC(year, month + 6, 0));
    expiry.setUTCDate(Math.min(day, expiry.getUTCDate()));
    row.hidden = today > expiry.toISOString().slice(0, 10);
    row.classList.toggle("past", today > end);
  }
  section.hidden = !section.querySelector("li:not([hidden])");
}

refreshPresentations();
window.addEventListener("pageshow", refreshPresentations);
setInterval(refreshPresentations, 60000);
