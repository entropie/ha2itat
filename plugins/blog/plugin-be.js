import "./assets/blog.sass"

const form = document.getElementById("blog-post-form")?.form

if (form) {
  let prefix = false
  let timer

  function reset() {
    clearTimeout(timer)
    prefix = false
  }

  function hasSelection(target) {
    const editor = target.closest(".CodeMirror")?.CodeMirror
    if (editor) return editor.somethingSelected()
    return target.selectionStart !== target.selectionEnd
  }

  // Capture before CodeMirror handles Ctrl-X as a line cut.
  form.addEventListener("keydown", event => {
    if (event.key === "Control") return
    const pending = prefix
    reset()
    if (!event.ctrlKey || event.altKey || event.metaKey || event.shiftKey || event.isComposing) return

    const key = event.key.toLowerCase()
    if (key === "x" && !hasSelection(event.target)) {
      event.preventDefault()
      event.stopPropagation()
      prefix = true
      timer = setTimeout(reset, 2000)
    } else if (pending && key === "s") {
      event.preventDefault()
      event.stopPropagation()
      form.requestSubmit()
    }
  }, true)

  form.addEventListener("focusout", reset)
  window.addEventListener("blur", reset)
}
