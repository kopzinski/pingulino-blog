import { Controller } from "@hotwired/stimulus"

// Saves the post automatically while the author types.
export default class extends Controller {
  static targets = ["status"]
  static values = { url: String, delay: { type: Number, default: 1500 } }

  schedule(event) {
    if (event?.target?.type === "file") return
    this.setStatus("Alterações não salvas…")
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.save(), this.delayValue)
  }

  saveNow() {
    clearTimeout(this.timer)
    this.save()
  }

  disconnect() {
    if (this.timer) { clearTimeout(this.timer); this.save() }
  }

  async save() {
    this.timer = null
    const data = new FormData(this.element)
    data.delete("transition")
    const cover = data.get("post[cover]")
    const uploadingCover = cover instanceof File && cover.size > 0
    if (!uploadingCover) data.delete("post[cover]")

    this.setStatus("Salvando…")
    try {
      const response = await fetch(this.urlValue, {
        method: "PATCH",
        body: data,
        headers: { Accept: "application/json", "X-CSRF-Token": document.querySelector("meta[name=csrf-token]")?.content }
      })
      const json = await response.json()
      if (response.ok) {
        this.setStatus(`Salvo às ${json.saved_at}`)
        if (uploadingCover) window.Turbo?.visit(window.location.href, { action: "replace" })
      } else {
        this.setStatus(`Não salvou: ${(json.errors || []).join(", ")}`)
      }
    } catch {
      this.setStatus("Sem conexão. Tentando de novo em instantes…")
      this.timer = setTimeout(() => this.save(), 5000)
    }
  }

  setStatus(text) {
    if (this.hasStatusTarget) this.statusTarget.textContent = text
  }
}
