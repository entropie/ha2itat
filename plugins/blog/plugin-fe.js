import "./assets/print.css"

document.querySelectorAll(".post-video source[data-poster]").forEach(source => {
  const video = source.parentElement
  const widePoster = video.poster
  const mobile = window.matchMedia(source.media)

  function setFormat() {
    video.classList.toggle("portrait", mobile.matches)
    video.poster = mobile.matches ? source.dataset.poster : widePoster
  }

  setFormat()
  mobile.addEventListener("change", () => {
    // Keep playback and the current position when rotating the device.
    if (!video.paused || video.currentTime > 0) return
    setFormat()
    video.load()
  })
})
