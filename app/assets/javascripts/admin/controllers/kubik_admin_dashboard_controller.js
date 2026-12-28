import { Controller } from "@hotwired/stimulus"

// Active Admin sets data-turbo="false" on the page; pagination still uses turbo-frame
// navigation via link attributes. This handler ensures frame visits run when Drive is off.
export default class extends Controller {
  connect() {
    this.boundNavigate = this.navigate.bind(this)
    this.element.addEventListener("click", this.boundNavigate, true)
  }

  disconnect() {
    this.element.removeEventListener("click", this.boundNavigate, true)
  }

  navigate(event) {
    const link = event.target.closest("a.kubik-admin-dashboard__pagination-link")
    if (!link || !this.element.contains(link)) return

    const frameId = link.getAttribute("data-turbo-frame")
    if (!frameId) return

    const frame = document.getElementById(frameId)
    if (!(frame instanceof Element)) return

    event.preventDefault()
    event.stopPropagation()

    void this.visitFrame(link, frame, frameId)
  }

  async visitFrame(link, frame, frameId) {
    try {
      await this.swapFrameFromLink(link, frame, frameId)
    } catch (error) {
      console.error("[kubik-admin-dashboard] Frame pagination failed", error)
    }
  }

  async swapFrameFromLink(link, frame, frameId) {
    const response = await fetch(link.href, {
      headers: {
        Accept: "text/html, application/xhtml+xml",
        "Turbo-Frame": frameId,
      },
      credentials: "same-origin",
    })

    if (!response.ok) return

    const html = await response.text()
    const doc = new DOMParser().parseFromString(html, "text/html")
    const nextFrame =
      doc.getElementById(frameId) || doc.querySelector(`turbo-frame[id="${frameId}"]`)

    if (!nextFrame) return

    frame.innerHTML = nextFrame.innerHTML
    frame.setAttribute("complete", "")

    if (link.getAttribute("data-turbo-action") === "advance") {
      window.history.pushState({}, "", link.href)
    }

    frame.dispatchEvent(
      new CustomEvent("turbo:frame-load", { bubbles: true, detail: { fetchResponse: response } })
    )

    frame.scrollIntoView({ block: "nearest", behavior: "smooth" })
  }
}