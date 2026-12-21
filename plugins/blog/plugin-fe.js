import "./assets/print.css"
import "./assets/post-actions.js"

document.querySelectorAll(".post-video source[data-poster]").forEach(source => {
  const video = source.parentElement
  const controls = video.closest("figure").querySelector(".video-formats")
  const wide = video.querySelector("source:not([media])")
  const widePoster = video.poster
  const mobile = window.matchMedia(source.media)
  let manual = false

  function setFormat(portrait) {
    video.classList.toggle("portrait", portrait)
    video.poster = portrait ? source.dataset.poster : widePoster
    controls.querySelectorAll("button").forEach(button => {
      button.setAttribute("aria-pressed", (button.dataset.format === "portrait") === portrait)
    })
  }

  setFormat(mobile.matches)
  controls.hidden = false
  controls.addEventListener("click", event => {
    const button = event.target.closest("button")
    if (!button) return
    manual = true
    if (button.getAttribute("aria-pressed") === "true") return

    const portrait = button.dataset.format === "portrait"
    const time = video.currentTime
    const playing = !video.paused
    const rate = video.playbackRate
    setFormat(portrait)
    video.src = portrait ? source.src : wide.src
    video.load()
    video.onloadedmetadata = () => {
      video.onloadedmetadata = null
      video.playbackRate = rate
      if (time > 0) video.currentTime = Math.min(time, video.duration)
    }
    if (time > 0) {
      video.preload = "metadata"
    }
    if (playing) video.play().catch(() => { /* Keep native controls available. */ })
    controls.scrollIntoView({block: "nearest"})
  })

  mobile.addEventListener("change", () => {
    if (manual || !video.paused || video.currentTime > 0) return
    setFormat(mobile.matches)
    video.load()
  })
})
