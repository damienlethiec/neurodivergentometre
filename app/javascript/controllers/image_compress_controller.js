import { Controller } from "@hotwired/stimulus"

const MAX_WIDTH = 1200
const MAX_HEIGHT = 1200
const QUALITY = 0.8

export default class extends Controller {
  static targets = ["input", "form", "uploadForm", "loadingScreen"]

  compress() {
    const file = this.inputTarget.files[0]
    if (!file) return

    this.uploadFormTarget.style.display = "none"
    this.loadingScreenTarget.style.display = "block"

    const COMPRESSIBLE = ["image/jpeg", "image/png", "image/webp"]
    if (!COMPRESSIBLE.includes(file.type) || file.size < 500_000) {
      this.formTarget.requestSubmit()
      return
    }

    try {
      const img = new Image()
      const objectUrl = URL.createObjectURL(file)
      img.onload = () => {
        URL.revokeObjectURL(objectUrl)
        const { width, height } = this.dimensions(img.width, img.height)
        const canvas = document.createElement("canvas")
        canvas.width = width
        canvas.height = height
        canvas.getContext("2d").drawImage(img, 0, 0, width, height)

        canvas.toBlob((blob) => {
          if (!blob) {
            this.formTarget.requestSubmit()
            return
          }
          const compressed = new File([blob], file.name, { type: "image/jpeg" })
          const dataTransfer = new DataTransfer()
          dataTransfer.items.add(compressed)
          this.inputTarget.files = dataTransfer.files
          this.formTarget.requestSubmit()
        }, "image/jpeg", QUALITY)
      }
      img.onerror = () => {
        URL.revokeObjectURL(objectUrl)
        this.formTarget.requestSubmit()
      }
      img.src = objectUrl
    } catch {
      this.formTarget.requestSubmit()
    }
  }

  dimensions(w, h) {
    if (w <= MAX_WIDTH && h <= MAX_HEIGHT) return { width: w, height: h }
    const ratio = Math.min(MAX_WIDTH / w, MAX_HEIGHT / h)
    return { width: Math.round(w * ratio), height: Math.round(h * ratio) }
  }
}
