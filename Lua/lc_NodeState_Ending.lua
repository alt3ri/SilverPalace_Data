local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")
local lt_CSM_CBN_CaseEndingUI = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseEndingUI")
local lt_CSM_CBN_CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")
local BoardUMGTypeEnum = _SP.DataManager.DataEnumTypeConfig.BoardUMGType
local lc_NodeState_Ending = _SP.MakeClass("/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")

function lc_NodeState_Ending:OnEndingPresentationFromLayout(WidgetBP, board, ConclusionID, logicalNodeId)
  self:ApplyEndingBoardPresentation(board, ConclusionID, logicalNodeId)
end

function lc_NodeState_Ending:ApplyEndingBoardPresentation(board, ConclusionID, logicalNodeId)
  self._BoardForBoardInteraction = board
  local WidgetBP = self.WidgetBP
  if not WidgetBP then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ShowEndingNode - \230\156\170\230\137\190\229\136\176WidgetBP, ConclusionID: %d", ConclusionID)
    return
  end
  self:UnbindBoardCppClickIfAny()
  if WidgetBP.Btn_ClickArea and WidgetBP.Btn_ClickArea.OnClicked then
    self._BoardCppClickBindId = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnClicked, self, self.OnBoardEndingClicked, ConclusionID)
  end
  self:UnbindBoardGamepadBindsIfAny()
  local T = _SP.DataManager.DBConfig.TableType
  local ConclusionCfg = _SP.DataManager:GetTableRowByID(T.C_CaseConclusionUITable, ConclusionID)
  if ConclusionCfg and WidgetBP.Text_EndingName then
    WidgetBP.Text_EndingName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ConclusionCfg.CardNameID))
  end
  if ConclusionCfg and board.IconLoader and WidgetBP.Img_EndingIcon then
    local path = ConclusionCfg.FinalConclusionIcon
    if not path or "" == path then
      local smc = board.ParentSubModule.SubModuleConfig
      path = string.format(smc.ConclusionBoardImagePath, ConclusionID, ConclusionID)
    end
    board.IconLoader:LoadIcon(path, board, board.OnLoadBoardImage, WidgetBP, "Img_EndingIcon", "EndingBoard")
  end
  local styleRow = board:GetCaseWidgetStyleRow()
  if styleRow then
    lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
      styleRow = styleRow,
      boardUmgType = BoardUMGTypeEnum.Ending,
      widgetBP = WidgetBP,
      iconLoader = board.IconLoader,
      owner = board
    })
  end
  local bSkipReplay = self._BoardPresentationLastConclusionID == ConclusionID and WidgetBP.Common_In and WidgetBP:GetVisibility() ~= UE.ESlateVisibility.Collapsed
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if WidgetBP.Common_In and not bSkipReplay then
    self._BoardPresentationLastConclusionID = ConclusionID
    WidgetBP:PlayAnimation(WidgetBP.Common_In)
  end
  self:_ApplyEndingTagVisibility(board, WidgetBP)
  self:_ApplyEndingTagText(WidgetBP)
end

function lc_NodeState_Ending:_ApplyEndingTagVisibility(board, WidgetBP)
  local panelTag = WidgetBP and WidgetBP.Panel_Tag
  if not panelTag then
    return
  end
  local sm = board and board.ParentSubModule
  local caseID = sm and sm.GetCurrentCaseID and sm:GetCurrentCaseID() or nil
  local caseModule = sm and sm.GetOtherSubModule and sm:GetOtherSubModule("CaseModule")
  local caseObj = caseModule and caseID and caseModule.GetCaseData and caseModule:GetCaseData(caseID) or nil
  local published = caseObj and caseID and lt_CSM_CBN_CaseEndingUI.HasPublishedAnyEndingForCase(caseObj, caseID)
  local vis = published and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  panelTag:SetVisibility(vis)
end

function lc_NodeState_Ending:_ApplyEndingTagText(WidgetBP)
  if WidgetBP.Txt_Tag and WidgetBP.Txt_Tag.SetText then
    WidgetBP.Txt_Tag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1755100062))
  end
end

function lc_NodeState_Ending:OnBoardEndingClicked(DelegateID, ConclusionID)
  local board = self._BoardForBoardInteraction
  if not board then
    return
  end
  if board.bInUIAnimState then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] EndingOnClick - ConclusionID: %d", ConclusionID)
  board.ParentSubModule.Delegate_OpenBoardSidebar:Broadcast(ConclusionID, board.ParentSubModule.SubModuleConfig.DetailsType.Ending)
end

function lc_NodeState_Ending:UnbindBoardNodePresentationBinds()
  Base.UnbindBoardNodePresentationBinds(self)
  self._BoardForBoardInteraction = nil
end

function lc_NodeState_Ending:OnHidden(WidgetIndex)
  local bp = self.WidgetBP
  if bp and WidgetIndex == self.WidgetIndex then
    local img = bp.Img_Select
    if img and img.SetOpacity then
      img:SetOpacity(0)
    end
  end
  Base.OnHidden(self, WidgetIndex)
end

return lc_NodeState_Ending
