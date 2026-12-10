import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["output"]

  connect() {
    this.expanded = true
    this.original = this.outputTarget.textContent
  }

  toggle() {
    if (!this.hasOutputTarget) return

    if (this.expanded) {
      try {
        const parsed = JSON.parse(this.original)
        this.outputTarget.textContent = this.collapse(parsed)
      } catch (_error) {
        this.outputTarget.textContent = this.original.split("\n").slice(0, 3).join("\n") + "\n…"
      }
    } else {
      this.outputTarget.textContent = this.original
    }

    this.expanded = !this.expanded
  }

  collapse(value, depth = 0) {
    if (Array.isArray(value)) {
      return `[… ${value.length} items]`
    }
    if (value && typeof value === "object") {
      const keys = Object.keys(value)
      if (depth >= 1) return `{… ${keys.length} keys}`

      const preview = keys.slice(0, 6).map((key) => {
        const collapsedValue = this.collapse(value[key], depth + 1)
        return `  "${key}": ${collapsedValue}`
      })
      const more = keys.length > 6 ? `\n  … +${keys.length - 6} more` : ""
      return `{\n${preview.join(",\n")}${more}\n}`
    }
    return JSON.stringify(value)
  }
}
