import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { seconds: Number }
  static targets = ["display"]

  connect() {
    this.startedAt = performance.now()
    this.tick()
    this.timer = setInterval(() => this.tick(), 1000)
  }

  disconnect() {
    clearInterval(this.timer)
  }

  tick() {
    const elapsedSinceConnect = Math.floor((performance.now() - this.startedAt) / 1000)
    this.displayTarget.textContent = this.format(this.secondsValue + elapsedSinceConnect)
  }

  format(totalSeconds) {
    const hours = Math.floor(totalSeconds / 3600)
    const minutes = Math.floor((totalSeconds % 3600) / 60)
    const seconds = totalSeconds % 60
    const pad = (value) => value.toString().padStart(2, "0")

    return hours > 0 ? `${hours}:${pad(minutes)}:${pad(seconds)}` : `${minutes}:${pad(seconds)}`
  }
}
