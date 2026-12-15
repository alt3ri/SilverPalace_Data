local Block_BossIntel = {}

function Block_BossIntel.Apply(host, snap)
  local P = host:GetFlowChartDataSystem():GetHuntNotebookPageState()
  if snap.pageState ~= P.Claimed then
    return
  end
  local Gen = host.NotebookRefreshGeneration or 0
  local Ctx = host:BuildNotebookRefreshContext(Gen)
  local BossPlan = host:BuildNotebookBossCardPlan(Ctx)
  host:ApplyBossCardPlan(BossPlan)
  if host.RefreshBossAvatarIcon then
    host:RefreshBossAvatarIcon()
  end
  if host.RefreshBossBuffIconList then
    host:RefreshBossBuffIconList()
  end
end

return Block_BossIntel
