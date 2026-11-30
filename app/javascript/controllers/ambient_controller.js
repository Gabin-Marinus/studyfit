import { Controller } from "@hotwired/stimulus"
import { ParticleField, shapes, webglAvailable } from "lib/particle_field"

// The quiet field behind the app screens: a huge, slowly turning galaxy
// whose core sits off the top corner. It brightens and stirs while the
// coach is writing (the chat dispatches "sf:energy").
export default class extends Controller {
  connect() {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches || !webglAvailable()) return
    const small = window.innerWidth < 768
    try {
      this.field = new ParticleField(this.element, { count: small ? 900 : 2200, spin: 0.018, dim4: 0 })
    } catch {
      return
    }
    this.energy = 0
    this.goal = 0
    this.onEnergy = (e) => { this.goal = Number(e.detail) || 0 }
    this.onResize = () => {
      clearTimeout(this.resizeTimer)
      this.resizeTimer = setTimeout(() => this.layout(), 160)
    }
    window.addEventListener("sf:energy", this.onEnergy)
    window.addEventListener("resize", this.onResize)
    this.layout()
    this.element.classList.add("is-on")

    let last = performance.now()
    const tick = (now) => {
      const dt = Math.min((now - last) / 1000, 0.05)
      last = now
      this.energy += (this.goal - this.energy) * (1 - Math.exp(-dt * 3))
      this.field.set({ energy: this.energy })
      this.field.render(now / 1000)
      this.frame = requestAnimationFrame(tick)
    }
    this.frame = requestAnimationFrame(tick)
  }

  disconnect() {
    cancelAnimationFrame(this.frame)
    window.removeEventListener("sf:energy", this.onEnergy)
    window.removeEventListener("resize", this.onResize)
    this.field?.destroy()
  }

  layout() {
    const w = window.innerWidth
    const h = window.innerHeight
    const n = this.field.count
    const cx = w * 0.92
    const cy = -h * 0.08
    this.field.resize(w, h, Math.min(window.devicePixelRatio || 1, 1.5))
    const galaxy = shapes.galaxy(n, cx, cy, Math.max(w, h) * 1.05)
    this.field.setShapes([galaxy])
    this.field.set({ center0: [cx, cy], stage: 0 })
  }
}
