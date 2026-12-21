import "./post-actions.css"

const date = document.querySelector("#post .post-head time.timeago")?.parentElement
const path = window.location.pathname.replace(/\/$/, "")

if (date && /^\/post\/[^/]+$/.test(path)) {
  const actions = document.createElement("span")
  actions.className = "post-actions"
  actions.setAttribute("role", "group")
  actions.setAttribute("aria-label", "Beitrag herunterladen oder drucken")

  for (const format of ["txt", "pdf"]) {
    const link = document.createElement("a")
    link.href = path + "." + format
    link.download = ""
    link.title = "Als " + format.toUpperCase() + " herunterladen"
    link.setAttribute("aria-label", link.title)
    link.innerHTML = `<svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M5 10V2h10l5 5v3M15 2v5h5M5 20v2h15v-2"/>
      <text x="12" y="18">${format.toUpperCase()}</text>
    </svg>`
    actions.append(link)
  }

  const print = document.createElement("button")
  print.type = "button"
  print.title = "Beitrag drucken"
  print.setAttribute("aria-label", print.title)
  print.innerHTML = `<svg viewBox="0 0 24 24" aria-hidden="true">
    <path d="M6 9V3h12v6M6 18H2v-7a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v7h-4M6 14h12v8H6zM18 11.5h1"/>
  </svg>`
  print.addEventListener("click", () => window.print())
  actions.append(print)
  date.after(actions)
}
