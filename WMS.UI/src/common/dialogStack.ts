const stack: symbol[] = []

/**
 * Registers an open dialog/modal on the module-level stack and locks body scrolling.
 * Returns helpers to check whether this dialog is currently topmost and to unregister it.
 */
export function pushDialog(id: symbol): () => void {
  stack.push(id)
  if (stack.length === 1) {
    document.body.style.overflow = 'hidden'
  }
  return () => {
    const idx = stack.lastIndexOf(id)
    if (idx !== -1) {
      stack.splice(idx, 1)
    }
    if (stack.length === 0) {
      document.body.style.overflow = ''
    }
  }
}

export function isTopDialog(id: symbol): boolean {
  return stack.length > 0 && stack[stack.length - 1] === id
}
