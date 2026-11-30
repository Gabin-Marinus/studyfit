// A WebGL particle field that morphs between up to six target shapes.
// Shapes are lists of points in CSS pixels (viewport space). The field
// blends from shape floor(stage) to the next one as `stage` moves, with a
// per-particle delay so the cloud flies apart and re-forms instead of
// sliding as one block. Everything after setup runs on the GPU.

const SHAPES = 6

const VERTEX = `
precision highp float;
attribute vec3 aP0; attribute vec3 aP1; attribute vec3 aP2;
attribute vec3 aP3; attribute vec3 aP4; attribute vec3 aP5;
attribute vec4 aRand; // x: delay, y: size, z: colour, w: phase
uniform float uStage, uTime, uDpr, uEnergy, uSpin, uDim4;
uniform vec2 uRes, uMouse, uCenter0;
varying vec3 vColor;
varying float vAlpha;

vec3 shapeAt(float i) {
  if (i < 0.5) {
    // shape 0 turns slowly around its centre, inner rings faster
    vec2 d = aP0.xy - uCenter0;
    float r = length(d);
    float a = uTime * uSpin * (0.35 + 60.0 / (r + 60.0));
    float c = cos(a), s = sin(a);
    return vec3(uCenter0 + vec2(d.x * c - d.y * s, (d.x * s + d.y * c)), aP0.z);
  }
  if (i < 1.5) return aP1;
  if (i < 2.5) return aP2;
  if (i < 3.5) return aP3;
  if (i < 4.5) return aP4;
  return aP5;
}

void main() {
  float s = clamp(uStage + (aRand.x - 0.5) * 0.45, 0.0, 5.0);
  float i = floor(s);
  float f = s - i;
  f = f * f * (3.0 - 2.0 * f);
  vec3 a = shapeAt(i);
  vec3 b = shapeAt(min(i + 1.0, 5.0));
  vec3 p = mix(a, b, f);

  // fly apart mid-transition, drift a little at rest
  float travel = f * (1.0 - f) * 4.0;
  float t = uTime * 0.6 + aRand.w * 6.2831;
  vec2 wobble = vec2(sin(t * 1.3 + p.y * 0.01), cos(t * 1.1 + p.x * 0.01));
  p.xy += wobble * (2.5 + uEnergy * 9.0 + travel * 70.0 * (0.4 + aRand.y));

  // the pointer pushes particles aside
  vec2 m = p.xy - uMouse;
  float md = length(m);
  p.xy += normalize(m + 0.0001) * smoothstep(140.0, 0.0, md) * 46.0;

  vec2 clip = (p.xy / uRes) * 2.0 - 1.0;
  gl_Position = vec4(clip.x, -clip.y, 0.0, 1.0);

  float depth = 0.6 + p.z * 0.8; // z runs 0..1
  gl_PointSize = (1.8 + aRand.y * 3.6) * depth * uDpr * (1.0 + uEnergy * 0.35);

  float k = aRand.z;
  vec3 violet = vec3(0.482, 0.424, 1.0);
  vec3 cyan = vec3(0.22, 0.91, 1.0);
  vec3 magenta = vec3(1.0, 0.31, 0.85);
  vec3 white = vec3(0.95, 0.94, 1.0);
  vColor = k < 0.45 ? violet : (k < 0.72 ? cyan : (k < 0.9 ? magenta : white));

  float sparkle = 0.75 + 0.25 * sin(uTime * 2.0 + aRand.w * 40.0);
  float dim = 1.0 - uDim4 * smoothstep(3.4, 4.0, s) * (1.0 - smoothstep(4.0, 4.6, s));
  vAlpha = (0.5 + 0.5 * depth) * sparkle * dim * (0.8 + travel * 0.4 + uEnergy * 0.3);
}
`

const FRAGMENT = `
precision mediump float;
varying vec3 vColor;
varying float vAlpha;
void main() {
  float d = length(gl_PointCoord - 0.5);
  float a = smoothstep(0.5, 0.0, d);
  // a bright core with a soft halo
  gl_FragColor = vec4(mix(vColor, vec3(1.0), a * a * 0.5), (a * a * 0.95 + a * 0.2) * vAlpha);
}
`

export function webglAvailable() {
  try {
    const c = document.createElement("canvas")
    return !!(c.getContext("webgl") || c.getContext("experimental-webgl"))
  } catch {
    return false
  }
}

export class ParticleField {
  constructor(canvas, { count, spin = 0.06, dim4 = 0.55 } = {}) {
    this.canvas = canvas
    this.count = count
    const gl = canvas.getContext("webgl", { antialias: false, alpha: true, premultipliedAlpha: false, powerPreference: "high-performance" })
    if (!gl) throw new Error("WebGL unavailable")
    this.gl = gl
    this.uniforms = {}
    this.state = { stage: 0, energy: 0, mouse: [-9999, -9999], center0: [0, 0], spin, dim4 }
    this.buffers = []
    this.compile()
    this.seed()
    gl.enable(gl.BLEND)
    gl.blendFunc(gl.SRC_ALPHA, gl.ONE)
    gl.clearColor(0, 0, 0, 0)
  }

  compile() {
    const gl = this.gl
    const shader = (type, src) => {
      const s = gl.createShader(type)
      gl.shaderSource(s, src)
      gl.compileShader(s)
      if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(s))
      return s
    }
    const program = gl.createProgram()
    gl.attachShader(program, shader(gl.VERTEX_SHADER, VERTEX))
    gl.attachShader(program, shader(gl.FRAGMENT_SHADER, FRAGMENT))
    gl.linkProgram(program)
    if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(program))
    gl.useProgram(program)
    this.program = program
    for (const name of ["uStage", "uTime", "uDpr", "uEnergy", "uSpin", "uDim4", "uRes", "uMouse", "uCenter0"]) {
      this.uniforms[name] = gl.getUniformLocation(program, name)
    }
  }

  // per-particle randoms never change, so a particle keeps its identity
  seed() {
    const rand = new Float32Array(this.count * 4)
    for (let i = 0; i < this.count; i++) {
      rand[i * 4] = Math.random()
      rand[i * 4 + 1] = Math.random() ** 2
      rand[i * 4 + 2] = Math.random()
      rand[i * 4 + 3] = Math.random()
    }
    this.attribute("aRand", rand, 4)
  }

  attribute(name, data, size) {
    const gl = this.gl
    const loc = gl.getAttribLocation(this.program, name)
    if (loc < 0) return
    let buffer = this.buffers[name]
    if (!buffer) {
      buffer = gl.createBuffer()
      this.buffers[name] = buffer
    }
    gl.bindBuffer(gl.ARRAY_BUFFER, buffer)
    gl.bufferData(gl.ARRAY_BUFFER, data, gl.STATIC_DRAW)
    gl.enableVertexAttribArray(loc)
    gl.vertexAttribPointer(loc, size, gl.FLOAT, false, 0, 0)
  }

  // shapes: array of up to six Float32Array(count * 3), x/y in px, z 0..1
  setShapes(shapes) {
    for (let i = 0; i < SHAPES; i++) {
      this.attribute(`aP${i}`, shapes[Math.min(i, shapes.length - 1)], 3)
    }
  }

  resize(width, height, dpr) {
    this.width = width
    this.height = height
    this.dpr = dpr
    this.canvas.width = Math.round(width * dpr)
    this.canvas.height = Math.round(height * dpr)
    this.gl.viewport(0, 0, this.canvas.width, this.canvas.height)
  }

  set(values) {
    Object.assign(this.state, values)
  }

  render(time) {
    const { gl, uniforms: u, state } = this
    gl.clear(gl.COLOR_BUFFER_BIT)
    gl.uniform1f(u.uStage, state.stage)
    gl.uniform1f(u.uTime, time)
    gl.uniform1f(u.uDpr, this.dpr)
    gl.uniform1f(u.uEnergy, state.energy)
    gl.uniform1f(u.uSpin, state.spin)
    gl.uniform1f(u.uDim4, state.dim4)
    gl.uniform2f(u.uRes, this.width, this.height)
    gl.uniform2f(u.uMouse, state.mouse[0], state.mouse[1])
    gl.uniform2f(u.uCenter0, state.center0[0], state.center0[1])
    gl.drawArrays(gl.POINTS, 0, this.count)
  }

  destroy() {
    this.gl.getExtension("WEBGL_lose_context")?.loseContext()
  }
}

// Shape builders ----------------------------------------------------------

const gauss = () => {
  let u = 0, v = 0
  while (!u) u = Math.random()
  while (!v) v = Math.random()
  return Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v)
}

export const shapes = {
  // a spiral galaxy with a bright core
  galaxy(count, cx, cy, radius) {
    const out = new Float32Array(count * 3)
    const arms = 3
    for (let i = 0; i < count; i++) {
      const core = Math.random() < 0.18
      const r = core ? Math.abs(gauss()) * radius * 0.16 : radius * (0.12 + Math.random() ** 0.8 * 0.88)
      const arm = (i % arms) * (Math.PI * 2 / arms)
      const twist = (r / radius) * 3.4
      const spread = (core ? 1 : 0.38 + r / radius * 0.5) * gauss() * 0.32
      const a = arm + twist + spread
      out[i * 3] = cx + Math.cos(a) * r
      out[i * 3 + 1] = cy + Math.sin(a) * r * 0.62
      out[i * 3 + 2] = Math.random()
    }
    return out
  },

  // a soft cluster around each centre
  clusters(count, centres, spread) {
    const out = new Float32Array(count * 3)
    for (let i = 0; i < count; i++) {
      const c = centres[i % centres.length]
      const s = c.spread || spread
      out[i * 3] = c.x + gauss() * s
      out[i * 3 + 1] = c.y + gauss() * s * 0.7
      out[i * 3 + 2] = Math.random()
    }
    return out
  },

  // an elliptical ring with some thickness
  ring(count, cx, cy, rx, ry, thickness = 18) {
    const out = new Float32Array(count * 3)
    for (let i = 0; i < count; i++) {
      const a = Math.random() * Math.PI * 2
      const t = gauss() * thickness
      out[i * 3] = cx + Math.cos(a) * (rx + t)
      out[i * 3 + 1] = cy + Math.sin(a) * (ry + t * 0.7)
      out[i * 3 + 2] = Math.random()
    }
    return out
  },

  // fill rectangles evenly, weighted by area; the rest scatter around them
  rects(count, rects, inset = 4, scatter = 0.08, bounds) {
    const out = new Float32Array(count * 3)
    const total = rects.reduce((sum, r) => sum + r.w * r.h, 0) || 1
    const inside = Math.floor(count * (1 - scatter))
    let i = 0
    for (const r of rects) {
      const n = Math.round(inside * (r.w * r.h) / total)
      const x0 = r.x + inset, y0 = r.y + inset
      const w = Math.max(1, r.w - inset * 2), h = Math.max(1, r.h - inset * 2)
      for (let k = 0; k < n && i < inside; k++, i++) {
        if (Math.random() < 0.7) {
          // most particles trace the edge, so the label inside stays readable
          let d = Math.random() * (w + h) * 2
          let x, y
          if (d < w) { x = x0 + d; y = y0 }
          else if ((d -= w) < h) { x = x0 + w; y = y0 + d }
          else if ((d -= h) < w) { x = x0 + w - d; y = y0 + h }
          else { x = x0; y = y0 + h - (d - w) }
          out[i * 3] = x + gauss() * 1.4
          out[i * 3 + 1] = y + gauss() * 1.4
        } else {
          out[i * 3] = x0 + Math.random() * w
          out[i * 3 + 1] = y0 + Math.random() * h
        }
        out[i * 3 + 2] = 0.55 + Math.random() * 0.45
      }
    }
    for (; i < count; i++) {
      out[i * 3] = bounds.x + Math.random() * bounds.w
      out[i * 3 + 1] = bounds.y + Math.random() * bounds.h
      out[i * 3 + 2] = Math.random() * 0.4
    }
    return out
  },

  // a dim field of stars across the whole viewport
  stars(count, width, height) {
    const out = new Float32Array(count * 3)
    for (let i = 0; i < count; i++) {
      out[i * 3] = Math.random() * width
      out[i * 3 + 1] = Math.random() * height
      out[i * 3 + 2] = Math.random() ** 2.2
    }
    return out
  }
}
