local Block_Pipeline = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/DetectiveNotebook/lt_BW_HPUI_DN_Block_Pipeline")
local Block_PhaseRows = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/DetectiveNotebook/lt_BW_HPUI_DN_Block_PhaseRows")
local Block_Conclusions = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/DetectiveNotebook/lt_BW_HPUI_DN_Block_Conclusions")
local Block_BossIntel = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/DetectiveNotebook/lt_BW_HPUI_DN_Block_BossIntel")
local PageSwitcher_ClaimedIndex = 0
local PageSwitcher_UnclaimedIndex = 1

local function applyPageSwitcher(host, snap)
  if not host.WidgetBinding then
    return
  end
  local PageStates = host:GetFlowChartDataSystem():GetHuntNotebookPageState()
  local PageSwitcherIndex = snap.pageState == PageStates.Claimed and PageSwitcher_ClaimedIndex or PageSwitcher_UnclaimedIndex
  host:SetBindingProperty("WidgetSwitcher_State_ActiveWidgetIndex", PageSwitcherIndex)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if PageSwitcherIndex == PageSwitcher_ClaimedIndex then
      _SP.UIManager:SwitchFocus(host.WidgetBP.CanvasPanel_Node)
    else
      _SP.UIManager:SwitchFocus(host.WidgetBP.Btn_Click)
    end
  end
end

local function refreshProgressRibbonTail(host, snap)
  local P = host:GetFlowChartDataSystem():GetHuntNotebookPageState()
  if snap.pageState ~= P.Claimed then
    return
  end
  local List = host.WidgetBP and host.WidgetBP.UniFallView_ProgressNode
  if List and host.RefreshProgressRibbonEntryWidgets then
    host:RefreshProgressRibbonEntryWidgets(List)
  end
end

local M = {}

function M.ApplyFullPage(host, snap)
  applyPageSwitcher(host, snap)
  local P = host:GetFlowChartDataSystem():GetHuntNotebookPageState()
  if snap.pageState == P.Unclaimed then
    return
  end
  Block_Pipeline.Apply(host, snap)
  Block_PhaseRows.Apply(host, snap)
  Block_Conclusions.Apply(host, snap)
  Block_BossIntel.Apply(host, snap)
  refreshProgressRibbonTail(host, snap)
  if snap.pageState == P.Claimed and host.FocusDragOnNotebookOpen then
    host:FocusDragOnNotebookOpen()
  end
end

return M
