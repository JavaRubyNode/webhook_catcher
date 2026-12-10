import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "feedback"]

  async copy() {
    const value = this.sourceTarget.value || this.sourceTarget.textContent
    try {
      await navigator.clipboard.writeText(value.trim())
      this.showFeedback("Copied")
    } catch (_error) {
      this.sourceTarget.select?.()
      document.execCommand("copy")
      this.showFeedback("Copied")
    }
  }

  showFeedback(message) {
    if (!this.hasFeedbackTarget) return
    this.feedbackTarget.textContent = message
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.feedbackTarget.textContent = ""
    }, 1600)
  }
}
