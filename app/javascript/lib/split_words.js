// Wrap each word of a heading in a mask so it can rise into view.
// Screen readers get the sentence once, from a visually hidden copy.
export function splitWords(el) {
  if (el.dataset.splitDone) return
  const text = el.textContent.trim().replace(/\s+/g, " ")
  const visual = document.createElement("span")
  visual.setAttribute("aria-hidden", "true")
  visual.className = "sf-split"
  text.split(" ").forEach((word, i, all) => {
    const mask = document.createElement("span")
    mask.className = "sf-w"
    const inner = document.createElement("span")
    inner.className = "sf-w__i"
    inner.textContent = word
    mask.append(inner)
    visual.append(mask)
    if (i < all.length - 1) visual.append(" ")
  })
  const spoken = document.createElement("span")
  spoken.className = "sf-visually-hidden"
  spoken.textContent = text
  el.replaceChildren(spoken, visual)
  el.dataset.splitDone = "true"
}
