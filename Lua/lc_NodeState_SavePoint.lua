local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")
local lt_CSM_CBN_CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")
local TEXT_TRACE_BACK_ID = 1755100052
local SAVEPOINT_ICON_LOCK = 0
local lc_NodeState_SavePoint = _SP.MakeClass("/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")

function lc_NodeState_SavePoint:OnSavePointPresentationFromLayout(WidgetBP, board, NodeName)
  self:ApplySavePointVisibility(board, NodeName)
end

function lc_NodeState_SavePoint:ApplySavePointVisibility(board, NodeName)
  local WidgetBP = self.WidgetBP
  if not WidgetBP then
    return
  end
  local CaseData = board.CaseSys:GetCaseData(board.CaseID)
  if not CaseData then
    return
  end
  self:_ApplySavePointStyle(board, WidgetBP)
  self:_ApplyMaskSlotHeight(WidgetBP)
  local back = CaseData:GetBackState()
  if not back.Reached then
    WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if WidgetBP.Common_In then
    WidgetBP:PlayAnimation(WidgetBP.Common_In)
  end
  self:_ApplyMaskSubVisuals(WidgetBP, back.Locked == true)
  self:_ApplyTraceBackText(WidgetBP)
end

function lc_NodeState_SavePoint:_ApplySavePointStyle(board, WidgetBP)
  if not board or not board.IconLoader then
    return
  end
  local styleRow = board:GetCaseWidgetStyleRow()
  if not styleRow then
    return
  end
  lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
    styleRow = styleRow,
    boardUmgType = _SP.DataManager.DataEnumTypeConfig.BoardUMGType.SavePoint,
    widgetBP = WidgetBP,
    iconLoader = board.IconLoader,
    owner = board
  })
end

function lc_NodeState_SavePoint:_ApplyMaskSlotHeight(WidgetBP)
  if not WidgetBP.Panel_Normal then
    return
  end
  local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(WidgetBP.Panel_Normal)
  if not slot then
    return
  end
  local size = slot:GetSize()
  slot:SetSize(UE.FVector2D(size.X, self:Height()))
end

function lc_NodeState_SavePoint:_ApplyMaskSubVisuals(WidgetBP, bLocked)
  if WidgetBP.Img_SaveArea_Disable and WidgetBP.Img_SaveArea_Disable.SetVisibility then
    WidgetBP.Img_SaveArea_Disable:SetVisibility(bLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if WidgetBP.Img_SaveArea and WidgetBP.Img_SaveArea.SetVisibility then
    WidgetBP.Img_SaveArea:SetVisibility(bLocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if bLocked and WidgetBP.Switcher_Icon and WidgetBP.Switcher_Icon.SetActiveWidgetIndex then
    WidgetBP.Switcher_Icon:SetActiveWidgetIndex(SAVEPOINT_ICON_LOCK)
  end
end

function lc_NodeState_SavePoint:_ApplyTraceBackText(WidgetBP)
  if WidgetBP.Text_TraceBack and WidgetBP.Text_TraceBack.SetText then
    WidgetBP.Text_TraceBack:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TEXT_TRACE_BACK_ID))
  end
end

return lc_NodeState_SavePoint
