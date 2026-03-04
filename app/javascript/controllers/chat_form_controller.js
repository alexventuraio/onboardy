import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "button", "buttonText", "spinner"]

  loading() {
    this.buttonTarget.disabled = true
    this.buttonTextTarget.textContent = "Thinking..."
    this.spinnerTarget.classList.remove("hidden")
    this.inputTarget.disabled = true
  }

  complete() {
    this.buttonTarget.disabled = false
    this.buttonTextTarget.textContent = "Send"
    this.spinnerTarget.classList.add("hidden")
    this.inputTarget.disabled = false
    this.inputTarget.value = ""
    this.inputTarget.focus()
  }
}
