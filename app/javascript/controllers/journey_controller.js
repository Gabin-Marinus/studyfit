import { Controller } from "@hotwired/stimulus"
import "gsap"
import "gsap-scrolltrigger"
import Lenis from "lenis"
import { ParticleField, shapes, webglAvailable } from "lib/particle_field"
import { splitWords } from "lib/split_words"

// The home page. One fixed WebGL field tells the story as you scroll:
// galaxy of answers → ten clusters (Ask) → a ring (Check) → the blocks of
// the example week (Plan) → a quiet star field → a ring round the action.
export default class extends Controller {
  static targets = ["canvas", "hero", "journey", "stage", "step", "railItem", "ask", "summary", "block", "close"]

  connect() {
    this.gsap = window.gsap
    this.reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    this.live = !this.reduced && webglAvailable()
    this.stage = 0
    this.target = 0
    this.energy = 0
    this.active = -1
    this.last = performance.now()

    this.element.classList.toggle("is-live", this.live)
    this.splitHeadings()

    if (this.reduced) {
      this.element.classList.add("is-still")
      return
    }

    this.gsap.registerPlugin(window.ScrollTrigger)
    this.startSmoothScroll()
    this.intro()
    this.scrollReveals()

    if (this.live) this.startField()
  }

  disconnect() {
    cancelAnimationFrame(this.frame)
    window.removeEventListener("resize", this.onResize)
    window.removeEventListener("pointermove", this.onPointer)
    document.documentElement.removeEventListener("pointerleave", this.onLeave)
    this.triggers?.forEach((t) => t.kill())
    this.tweens?.forEach((t) => t.kill())
    this.lenis?.destroy()
    this.field?.destroy()
  }

  // Smooth scroll -----------------------------------------------------------

  startSmoothScroll() {
    this.lenis = new Lenis({ lerp: 0.1, wheelMultiplier: 0.9, anchors: { offset: 0 } })
    this.lenis.on("scroll", window.ScrollTrigger.update)
    if (!this.live) {
      const tick = (time) => {
        this.lenis.raf(time)
        this.frame = requestAnimationFrame(tick)
      }
      this.frame = requestAnimationFrame(tick)
    }
  }

  // Type --------------------------------------------------------------------

  splitHeadings() {
    this.element.querySelectorAll("[data-split]").forEach((el) => splitWords(el))
  }

  intro() {
    const g = this.gsap
    const words = this.heroTarget.querySelectorAll(".sf-w__i")
    const rise = this.heroTarget.querySelectorAll("[data-rise]")
    this.tweens = [
      g.fromTo(words, { yPercent: 115, rotate: 6 }, { yPercent: 0, rotate: 0, duration: 1.2, ease: "expo.out", stagger: 0.07, delay: 0.15 }),
      g.fromTo(rise, { y: 24, opacity: 0, filter: "blur(6px)" }, { y: 0, opacity: 1, filter: "blur(0px)", duration: 1, ease: "expo.out", stagger: 0.1, delay: 0.6, clearProps: "filter" })
    ]
  }

  scrollReveals() {
    const g = this.gsap
    const ST = window.ScrollTrigger
    this.triggers = []

    this.element.querySelectorAll("[data-split]").forEach((el) => {
      if (this.heroTarget.contains(el)) return
      const tween = g.fromTo(el.querySelectorAll(".sf-w__i"), { yPercent: 115, rotate: 5 },
        { yPercent: 0, rotate: 0, duration: 1.1, ease: "expo.out", stagger: 0.06, paused: true })
      this.triggers.push(ST.create({ trigger: el, start: "top 85%", once: true, onEnter: () => tween.play() }))
    })

    // each principle wipes in as it crosses the lower part of the screen
    this.element.querySelectorAll("[data-reveal]").forEach((el) => {
      const tween = g.fromTo(el,
        { clipPath: "inset(0 0 100% 0)", y: 40 },
        { clipPath: "inset(0 0 0% 0)", y: 0, ease: "none" })
      this.triggers.push(ST.create({ trigger: el, start: "top 92%", end: "top 55%", scrub: 0.6, animation: tween }))
    })

    this.element.querySelectorAll(".sf-close [data-rise]").forEach((el) => {
      const tween = g.fromTo(el, { y: 24, opacity: 0 }, { y: 0, opacity: 1, duration: 1, ease: "expo.out", paused: true })
      this.triggers.push(ST.create({ trigger: el, start: "top 90%", once: true, onEnter: () => tween.play() }))
    })
  }

  // The field ---------------------------------------------------------------

  startField() {
    const small = window.innerWidth < 768
    const count = small ? 6500 : 15000
    try {
      this.field = new ParticleField(this.canvasTarget, { count })
    } catch {
      this.element.classList.remove("is-live")
      this.live = false
      return
    }
    this.count = count

    this.onResize = debounce(() => this.layout(), 160)
    this.onPointer = (e) => { if (e.pointerType === "mouse") this.field.set({ mouse: [e.clientX, e.clientY] }) }
    this.onLeave = () => this.field.set({ mouse: [-9999, -9999] })
    window.addEventListener("resize", this.onResize)
    window.addEventListener("pointermove", this.onPointer, { passive: true })
    document.documentElement.addEventListener("pointerleave", this.onLeave)

    this.layout()
    document.fonts?.ready.then(() => this.layout())

    const tick = (now) => {
      this.lenis?.raf(now)
      this.update(now)
      this.frame = requestAnimationFrame(tick)
    }
    this.frame = requestAnimationFrame(tick)
  }

  // shapes are measured from the real DOM, so particles land on what you read
  layout() {
    const w = window.innerWidth
    const h = window.innerHeight
    const n = this.count
    const small = w < 768
    this.field.resize(w, h, Math.min(window.devicePixelRatio || 1, 1.75))

    const stageBox = this.stageTarget.getBoundingClientRect()
    const local = (el) => {
      const r = el.getBoundingClientRect()
      return { x: r.left - stageBox.left, y: r.top - stageBox.top, w: r.width, h: r.height }
    }

    const cx = small ? w * 0.5 : w * 0.7
    const cy = small ? h * 0.3 : h * 0.47
    const radius = small ? w * 0.62 : Math.min(w * 0.34, h * 0.66)
    const galaxy = shapes.galaxy(n, cx, cy, radius)

    const asks = this.askTargets.map((el) => {
      const r = local(el)
      return { x: r.x + r.w / 2, y: r.y + r.h / 2, spread: Math.max(14, r.w * 0.22) }
    })
    const clusters = shapes.clusters(n, asks, 24)

    const q = local(this.summaryTarget)
    const ring = shapes.ring(n, q.x + q.w / 2, q.y + q.h / 2, q.w * 0.62 + 30, q.h * 0.62 + 60, small ? 12 : 22)

    const visual = local(this.blockTargets[0].closest(".sf-mini-week__grid"))
    const week = shapes.rects(n, this.blockTargets.map(local), 1, 0.22, visual)

    const stars = shapes.stars(n, w, h)
    // at the very bottom the close section sits a footer's height above centre
    const footer = this.element.querySelector(".sf-footer")?.offsetHeight || 0
    const halo = shapes.ring(n, w / 2, h / 2 - footer, Math.min(w * 0.44, 680), Math.min(h * 0.34, 300), small ? 16 : 34)

    this.field.setShapes([galaxy, clusters, ring, week, stars, halo])
    this.field.set({ center0: [cx, cy] })
    window.ScrollTrigger?.refresh()
  }

  // where the story is, from where the sections sit on screen
  scrollStage() {
    const vh = window.innerHeight
    const j = this.journeyTarget.getBoundingClientRect()
    const c = this.closeTarget.getBoundingClientRect()

    if (c.top < vh) return 4 + clamp((vh - c.top) / vh, 0, 1)
    if (j.bottom < vh) return 3 + clamp((vh - j.bottom) / (vh * 0.7), 0, 1)
    if (j.top > 0) return clamp(1 - j.top / vh, 0, 1)

    const p = clamp(-j.top / (j.height - vh), 0, 1)
    this.journeyProgress = p
    // hold each step a while, move between them
    if (p < 0.18) return 1
    if (p < 0.4) return 1 + (p - 0.18) / 0.22
    if (p < 0.56) return 2
    if (p < 0.78) return 2 + (p - 0.56) / 0.22
    return 3
  }

  update(now) {
    const dt = Math.min((now - this.last) / 1000, 0.05)
    this.last = now

    this.target = this.scrollStage()
    this.stage += (this.target - this.stage) * (1 - Math.exp(-dt * 7))

    const velocity = Math.abs(this.lenis?.velocity || 0)
    this.energy += (Math.min(velocity / 60, 1) * 0.6 - this.energy) * (1 - Math.exp(-dt * 4))

    this.field.set({ stage: this.stage, energy: this.energy })
    this.field.render(now / 1000)
    this.syncSteps()
  }

  syncSteps() {
    const s = this.target
    const active = s < 0.6 ? -1 : s < 1.5 ? 0 : s < 2.5 ? 1 : s < 3.35 ? 2 : -1
    this.stageTarget.style.setProperty("--p", (this.journeyProgress || 0).toFixed(3))
    if (active === this.active) return
    this.active = active
    this.stepTargets.forEach((el, i) => el.classList.toggle("is-active", i === active))
    this.railItemTargets.forEach((el, i) => el.classList.toggle("is-active", i === active))
  }
}

function clamp(v, min, max) {
  return Math.min(max, Math.max(min, v))
}

function debounce(fn, wait) {
  let t
  return () => {
    clearTimeout(t)
    t = setTimeout(fn, wait)
  }
}
