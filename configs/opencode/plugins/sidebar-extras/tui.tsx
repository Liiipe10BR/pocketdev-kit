import { Plugin, usePlugin } from "@opencode/plugin/tui"
import { Show, For, createEffect, createMemo, createSignal, onCleanup } from "solid-js"

function truncate(value: string, max: number) {
  const line = value.replace(/\s+/g, " ").trim()
  return line.length > max ? `${line.slice(0, max - 1)}…` : line
}

// Não mostra segredo em screenshot: mascara token/key/senha em comandos.
function redact(value: string) {
  return value
    .replace(/(token|api[-_]?key|secret|password|passwd|auth)(=|\s+)\S+/gi, "$1$2•••")
    .replace(/Bearer\s+\S+/gi, "Bearer •••")
}

function GitSection(props: { sessionID: string }) {
  const ctx = usePlugin()
  const theme = () => ctx.theme
  const [state, setState] = createSignal<{ branch: string; files: any[]; unavailable?: boolean } | null>(null)
  const directory = createMemo(
    () =>
      (ctx.data.session.get(props.sessionID)?.location ?? ctx.location ?? ctx.data.location.default())
        ?.directory,
  )

  createEffect(() => {
    const dir = directory()
    const sid = props.sessionID
    setState(null)
    if (!dir) return
    const loc = { directory: dir }
    let alive = true
    let timer: ReturnType<typeof setTimeout> | undefined
    let seq = 0

    const refresh = async () => {
      if (!alive) return
      const mine = ++seq
      let branch = "unknown"
      let files: any[] = []
      let branchOk = false
      let filesOk = false
      // Branch via client API
      try {
        const { data } = await ctx.client.vcs.get({ location: loc })
        const b = data?.branch?.current
        if (b) branch = b
        branchOk = true
      } catch {}
      // Lista de arquivos alterados via client API
      try {
        const { data } = await ctx.client.vcs.status({ location: loc })
        files = Array.isArray(data) ? data : []
        filesOk = true
      } catch {}
      // Ignora resposta velha se um refresh mais novo já começou.
      if (alive && mine === seq) {
        setState({ branch, files, unavailable: !branchOk && !filesOk })
      }
    }
    const schedule = () => {
      if (timer) clearTimeout(timer)
      timer = setTimeout(() => {
        timer = undefined
        void refresh()
      }, 250)
    }
    const off = ctx.data.listen(({ details }: any) => {
      const type = details?.type
      if (type === "filesystem.changed" || type === "vcs.branch.updated") {
        if (details.location?.directory === loc.directory) schedule()
        return
      }
      if (
        type === "session.execution.succeeded" ||
        type === "session.execution.failed" ||
        type === "session.execution.interrupted" ||
        type === "session.revert.committed" ||
        type === "session.revert.cleared"
      ) {
        if (details.data?.sessionID === sid) schedule()
      }
    })

    void refresh()
    onCleanup(() => {
      alive = false
      seq++
      if (timer) clearTimeout(timer)
      off()
    })
  })

  return (
    <Show
      when={state()}
      fallback={
        <box flexDirection="row" gap={1}>
          <text fg={theme().text.muted}>
            <b>Git</b>
          </text>
          <text fg={theme().text.muted}>carregando…</text>
        </box>
      }
    >
      {(git) => {
        if (git().unavailable) {
          return (
            <box flexDirection="row" gap={1}>
              <text fg={theme().text.muted}>
                <b>Git</b>
              </text>
              <text fg={theme().text.muted}>fora do git</text>
            </box>
          )
        }
        const files = () => git().files
        const additions = () => files().reduce((sum, file) => sum + (file.additions ?? 0), 0)
        const deletions = () => files().reduce((sum, file) => sum + (file.deletions ?? 0), 0)
        return (
          <box>
            <box flexDirection="row" gap={1}>
              <text>
                <b>Git</b>
              </text>
              <text fg={theme().text.muted}>{git().branch}</text>
            </box>
            <Show when={files().length > 0} fallback={<text fg={theme().text.muted}>limpo</text>}>
              <box flexDirection="row" gap={1}>
                <text fg={theme().text.muted}>
                  {`${files().length} ${files().length === 1 ? "arquivo" : "arquivos"}`}
                </text>
                <Show when={additions() > 0}>
                  <text fg={theme().diff.text.added}>{`+${additions()}`}</text>
                </Show>
                <Show when={deletions() > 0}>
                  <text fg={theme().diff.text.removed}>{`-${deletions()}`}</text>
                </Show>
              </box>
              <For each={files().slice(0, 3)}>
                {(file) => (
                  <box flexDirection="row" gap={1}>
                    <text
                      fg={
                        file.status === "deleted"
                          ? ((theme().diff.text as any).deleted ?? theme().text.feedback.error.base)
                          : file.status === "added"
                            ? theme().diff.text.added
                            : ((theme().diff.text as any).modified ?? theme().text.muted)
                      }
                    >
                      {file.status === "added" ? "+" : file.status === "deleted" ? "-" : "M"}
                    </text>
                    <text fg={theme().text.muted}>{truncate(file.file, 20)}</text>
                    <text fg={theme().diff.text.added}>+{file.additions ?? 0}</text>
                    <text fg={theme().diff.text.removed}>-{file.deletions ?? 0}</text>
                  </box>
                )}
              </For>
              <Show when={files().length > 3}>
                <text fg={theme().text.muted}>{`+${files().length - 3} mais`}</text>
              </Show>
            </Show>
          </box>
        )
      }}
    </Show>
  )
}

function SubagentsSection(props: { sessionID: string }) {
  const ctx = usePlugin()
  const theme = () => ctx.theme

  createEffect(() => {
    ctx.data.session.sync(props.sessionID, { children: true }).catch(() => {})
  })

  const children = createMemo(() => {
    const id = props.sessionID
    return ctx.data.session
      .family(id)
      .filter((childID) => childID !== id && ctx.data.session.get(childID)?.parentID === id)
      .map((childID) => ({
        id: childID,
        title: ctx.data.session.get(childID)?.title?.trim() || "subagent",
        running: ctx.data.session.status(childID) === "running",
      }))
      .sort((a, b) => Number(b.running) - Number(a.running))
  })

  return (
    <box>
      <box flexDirection="row" gap={1}>
        <text fg={children().length > 0 ? theme().text.base : theme().text.muted}>
          <b>Subagentes</b>
        </text>
        <text fg={theme().text.muted}>{children().length > 0 ? children().length : "nenhum"}</text>
      </box>
      <Show when={children().length > 0}>
        <For each={children().slice(0, 6)}>
          {(child) => (
            <box flexDirection="row" gap={1}>
              <text fg={child.running ? theme().text.feedback.info.base : theme().text.muted}>
                {child.running ? "●" : "○"}
              </text>
              <text fg={child.running ? theme().text.base : theme().text.muted}>
                {truncate(child.title, 28)}
              </text>
            </box>
          )}
        </For>
        <Show when={children().length > 6}>
          <text fg={theme().text.muted}>{`+${children().length - 6} mais`}</text>
        </Show>
      </Show>
    </box>
  )
}

function ShellsSection(props: { sessionID: string }) {
  const ctx = usePlugin()
  const theme = () => ctx.theme
  const shells = createMemo(() =>
    ctx.data.shell.listBySession(props.sessionID).filter((shell) => shell.status === "running"),
  )

  return (
    <box>
      <box flexDirection="row" gap={1}>
        <text fg={shells().length > 0 ? theme().text.base : theme().text.muted}>
          <b>Shells</b>
        </text>
        <text fg={theme().text.muted}>
          {shells().length > 0 ? `${shells().length} rodando` : "nenhum rodando"}
        </text>
      </box>
      <Show when={shells().length > 0}>
        <For each={shells().slice(0, 5)}>
          {(shell) => <text fg={theme().text.muted}>{`› ${truncate(redact(shell.command), 30)}`}</text>}
        </For>
        <Show when={shells().length > 5}>
          <text fg={theme().text.muted}>{`+${shells().length - 5} mais`}</text>
        </Show>
      </Show>
    </box>
  )
}

function PendingSection(props: { sessionID: string }) {
  const ctx = usePlugin()
  const theme = () => ctx.theme

  createEffect(() => {
    const id = props.sessionID
    ctx.data.session.permission.sync(id).catch(() => {})
    ctx.data.session.form.sync(id).catch(() => {})
  })

  const permissions = createMemo(() => ctx.data.session.permission.list(props.sessionID) ?? [])
  const forms = createMemo(() => ctx.data.session.form.list(props.sessionID) ?? [])
  const active = () => permissions().length > 0 || forms().length > 0

  return (
    <box>
      <box flexDirection="row" gap={1}>
        <text fg={active() ? theme().text.base : theme().text.muted}>
          <b>Pendências</b>
        </text>
        <Show when={!active()}>
          <text fg={theme().text.muted}>nada pendente</text>
        </Show>
      </box>
      <Show when={permissions().length > 0}>
        <text fg={theme().text.feedback.warning.base}>
          {`! ${permissions().length} ${permissions().length === 1 ? "permissão aguardando" : "permissões aguardando"}`}
        </text>
      </Show>
      <Show when={forms().length > 0}>
        <text fg={theme().text.feedback.warning.base}>
          {`! ${forms().length} ${forms().length === 1 ? "pergunta aguardando" : "perguntas aguardando"}`}
        </text>
      </Show>
    </box>
  )
}

function SidebarExtras(props: { sessionID: string }) {
  const ctx = usePlugin()

  const directory = createMemo(
    () =>
      (ctx.data.session.get(props.sessionID)?.location ?? ctx.location ?? ctx.data.location.default())
        ?.directory,
  )

  createEffect(() => {
    const dir = directory()
    if (!dir) return
    const loc = { directory: dir }
    ctx.data.location.vcs.sync(loc).catch(() => {})
    ctx.data.shell.sync(loc).catch(() => {})
  })

  return (
    <box>
      <GitSection sessionID={props.sessionID} />
      <SubagentsSection sessionID={props.sessionID} />
      <ShellsSection sessionID={props.sessionID} />
      <PendingSection sessionID={props.sessionID} />
    </box>
  )
}

export default Plugin.define({
  id: "sidebar.extras",
  setup(context) {
    context.ui.slot({
      append: "sidebar.content",
      render: (props: { sessionID: string }) => <SidebarExtras sessionID={props.sessionID} />,
    })

    try {
      context.keymap.layer({
        commands: [{
          id: "sidebar.extras.git.show-changed",
          title: "Git: arquivos alterados",
          group: "Sidebar",
          run: async () => {
            const session = context.route.data
            if (session.type !== "session") return

            const loc = context.data.session.get(session.sessionID)?.location ?? context.location ?? context.data.location.default()
            if (!loc?.directory) return

            try {
              const { data } = await context.client.vcs.status({ location: loc })
              const files = Array.isArray(data) ? data : []
              const { data: branchData } = await context.client.vcs.get({ location: loc })
              const branch = branchData?.branch?.current || "?"

              const shown = files.slice(0, 50)
              const message = shown.map(f => `${(f.status?.[0] ?? "?").toUpperCase()} ${truncate(f.file, 30)} +${f.additions || 0} -${f.deletions || 0}`).join("\n") + (files.length > shown.length ? `\n… e mais ${files.length - shown.length}` : "")
              
              context.ui.dialog?.alert({
                title: `Git — ${branch} (${files.length} arquivo${files.length !== 1 ? 's' : ''})`,
                message: message || "Nenhuma alteração"
              })
            } catch (err) {
              context.ui.dialog?.alert({
                title: "Git — erro",
                message: `Falha ao obter status: ${err}`
              })
            }
          }
        }]
      })
    } catch (err) {
      // fail silently
    }
  },
})
