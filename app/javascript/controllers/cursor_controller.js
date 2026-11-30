import { Controller } from "@hotwired/stimulus"

// A ring that trails the mouse and grows over things you can press, plus
// magnetic pull on [data-magnetic] actions. Mouse only, never with
// reduced motion; touch and keyboard users get the normal page.
export default class extends Controller {
  connect() {
    const fine = window.matchMedia("(hover: hover) and (pointer: fine)").matches
    const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    if (!fine || reduced) return

    this.ring = document.createElement("div")
    this.ring.className = "sf-cursor"
    this.ring.setAttribute("aria-hidden", "true")
    document.body.append(this.ring)

    this.pos = { x: -100, y: -100 }
    this.view = { x: -100, y: -100 }
    this.magnet = null

    this.onMove = this.onMove.bind(this)
    this.onDown = () => this.ring.classList.add("is-down")
    this.onUp = () => this.ring.classList.remove("is-down")
    this.onLeave = () => this.ring.classList.add("is-gone")
    window.addEventListener("pointermove", this.onMove, { passive: true })
    window.addEventListener("pointerdown", this.onDown)
    window.addEventListener("pointerup", this.onUp)
    document.documentElement.addEventListener("pointerleave", this.onLeave)

    const tick = () => {
      // the ring trails a little behind the pointer
      this.view.x += (this.pos.x - this.view.x) * 0.2
      this.view.y += (this.pos.y - this.view.y) * 0.2
      this.ring.style.transform = `translate3d(${this.view.x}px, ${this.view.y}px, 0)`
      this.frame = requestAnimationFrame(tick)
    }
    this.frame = requestAnimationFrame(tick)
  }

  disconnect() {
    if (!this.ring) return
    cancelAnimationFrame(this.frame)
    window.removeEventListener("pointermove", this.onMove)
    window.removeEventListener("pointerdown", this.onDown)
    window.removeEventListener("pointerup", this.onUp)
    document.documentElement.removeEventListener("pointerleave", this.onLeave)
    this.release()
    this.ring.remove()
  }

  onMove(event) {
    if (event.pointerType !== "mouse") return
    this.pos.x = event.clientX
    this.pos.y = event.clientY
    this.ring.classList.remove("is-gone")

    const target = event.target instanceof Element ? event.target : null
    const text = target?.closest("input:not([type=radio]):not([type=checkbox]):not([type=submit]), textarea")
    const press = !text && target?.closest("a, button, summary, label, [role=button], input[type=submit]")
    this.ring.classList.toggle("is-text", !!text)
    this.ring.classList.toggle("is-press", !!press)

    const magnet = target?.closest("[data-magnetic]")
    if (magnet !== this.magnet) this.release()
    if (magnet && !magnet.disabled) {
      this.magnet = magnet
      const r = magnet.getBoundingClientRect()
      const dx = (event.clientX - (r.left + r.width / 2)) * 0.22
      const dy = (event.clientY - (r.top + r.height / 2)) * 0.3
      magnet.style.translate = `${clampPull(dx)}px ${clampPull(dy)}px`
    }
  }

  release() {
    if (!this.magnet) return
    this.magnet.style.translate = ""
    this.magnet = null
  }
}

function clampPull(v) {
  return Math.max(-10, Math.min(10, v)).toFixed(1)
}
