local Block_Pipeline = {}

function Block_Pipeline.Apply(host, snap)
  local P = host:GetFlowChartDataSystem():GetHuntNotebookPageState()
  if snap.pageState ~= P.Claimed then
    return
  end
  local Gen = host.NotebookRefreshGeneration or 0
  local Ctx = host:BuildNotebookRefreshContext(Gen)
  host:ApplyNotebookMainLayout(Ctx)
  local Plan = host:BuildNotebookProgressAreaPlan(Ctx)
  host:ApplyProgressAreaPlan(Plan)
  host:RefreshStaticText()
end

return Block_Pipeline
