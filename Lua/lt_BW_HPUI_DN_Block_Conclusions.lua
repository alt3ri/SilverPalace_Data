local Block_Conclusions = {}

function Block_Conclusions.Apply(host, snap)
  local P = host:GetFlowChartDataSystem():GetHuntNotebookPageState()
  if snap.pageState ~= P.Claimed then
    return
  end
  local Gen = host.NotebookRefreshGeneration or 0
  local Ctx = host:BuildNotebookRefreshContext(Gen)
  local Rows = host:BuildNotebookStageConclusionRows(Ctx)
  host:ApplyStageConclusionRows(Rows)
end

return Block_Conclusions
