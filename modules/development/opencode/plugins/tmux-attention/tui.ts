import { spawn } from "node:child_process"
import { Plugin } from "@opencode/plugin/tui"

const notifyTmux = () => {
  const pane = process.env.TMUX_PANE
  if (!pane) return
  try {
    spawn("tmux-notify", [pane], { detached: true, stdio: "ignore" }).unref()
  } catch {}
}

export default Plugin.define({
  id: "tmux-attention",
  setup(ctx) {
    const getRootSessionID = (sessionID: string) => {
      try {
        return ctx.data.session.root(sessionID)
      } catch {
        return sessionID
      }
    }

    const shownInThisTui = (sessionID: string) => {
      const root = getRootSessionID(sessionID)
      const route = ctx.ui.router.current()
      return route.type === "session" && route.sessionID === root
    }

    const notifyIfShown = (sessionID: string) => {
      if (shownInThisTui(sessionID)) notifyTmux()
    }

    const hasRunningSessionInFamily = (sessionID: string) =>
      ctx.data.session.family(sessionID).some((id) => ctx.data.session.status(id) === "running")

    const onExecutionEnd = (sessionID: string) => {
      if (getRootSessionID(sessionID) !== sessionID) return
      if (hasRunningSessionInFamily(sessionID)) return
      notifyIfShown(sessionID)
    }

    const unsubscribes = [
      ctx.data.on("session.execution.succeeded", (event) => onExecutionEnd(event.data.sessionID)),
      ctx.data.on("session.execution.failed", (event) => onExecutionEnd(event.data.sessionID)),
      ctx.data.on("permission.asked", (event) => notifyIfShown(event.data.sessionID)),
      ctx.data.on("form.created", (event) => notifyIfShown(event.data.form.sessionID)),
    ]

    return () => unsubscribes.forEach((unsubscribe) => unsubscribe())
  },
})
